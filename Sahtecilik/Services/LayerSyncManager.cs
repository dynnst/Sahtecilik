using System;
using System.Collections.Concurrent;
using System.Collections.Generic;
using System.Linq;
using System.Threading;

namespace Sahtecilik.Services
{
    /// <summary>
    /// Central manager for per-session shared viewer state and advanced annotations.
    /// Thread-safe; all mutations return the new immutable state snapshot.
    /// Sessions expire automatically after 30 minutes of inactivity.
    /// </summary>
    public sealed class LayerSyncManager : IDisposable
    {
        public static readonly LayerSyncManager Instance = new LayerSyncManager();

        private const int SessionTtlMinutes = 30;
        private const int MaxAnnotationsPerSession = 500;

        private readonly ConcurrentDictionary<string, SessionBag> _sessions = new ConcurrentDictionary<string, SessionBag>(StringComparer.Ordinal);
        private readonly Timer _cleanupTimer;
        private bool _disposed;

        private LayerSyncManager()
        {
            _cleanupTimer = new Timer(_ => PruneStaleSessions(), null, TimeSpan.FromMinutes(5), TimeSpan.FromMinutes(5));
        }

        private sealed class SessionBag
        {
            public readonly ReaderWriterLockSlim Lock = new ReaderWriterLockSlim();
            public SharedViewState State = new SharedViewState();
            public readonly List<AdvancedAnnotation> Annotations = new List<AdvancedAnnotation>();
            public readonly Stack<List<AdvancedAnnotation>> UndoStack = new Stack<List<AdvancedAnnotation>>();
            public readonly Stack<List<AdvancedAnnotation>> RedoStack = new Stack<List<AdvancedAnnotation>>();
            public DateTime LastAccess = DateTime.UtcNow;
            public void Touch() => LastAccess = DateTime.UtcNow;

            public List<AdvancedAnnotation> CloneAnnotations() => Annotations.Select(DeepClone).ToList();

            public static AdvancedAnnotation DeepClone(AdvancedAnnotation src)
            {
                return new AdvancedAnnotation
                {
                    Id = src.Id,
                    SessionId = src.SessionId,
                    LayerId = src.LayerId,
                    MirroredToAll = src.MirroredToAll,
                    Bounds = src.Bounds == null ? null : new NormRect(src.Bounds.NX, src.Bounds.NY, src.Bounds.NW, src.Bounds.NH),
                    Points = src.Points.Select(p => new NormPoint(p.X, p.Y)).ToList(),
                    Type = src.Type,
                    Risk = src.Risk,
                    Category = src.Category,
                    Label = src.Label,
                    Description = src.Description,
                    CreatedBy = src.CreatedBy,
                    CreatedAt = src.CreatedAt,
                    IsLocked = src.IsLocked,
                    ZOrder = src.ZOrder
                };
            }
        }

        private SessionBag GetOrCreate(string sessionId)
        {
            if (string.IsNullOrEmpty(sessionId)) throw new ArgumentNullException(nameof(sessionId));
            var bag = _sessions.GetOrAdd(sessionId, _ => new SessionBag());
            bag.Touch();
            return bag;
        }

        private void PruneStaleSessions()
        {
            var cutoff = DateTime.UtcNow.AddMinutes(-SessionTtlMinutes);
            foreach (var kv in _sessions)
                if (kv.Value.LastAccess < cutoff && _sessions.TryRemove(kv.Key, out var removed))
                    removed.Lock.Dispose();
        }

        // State Operations
        public SharedViewState GetState(string sessionId)
        {
            var bag = GetOrCreate(sessionId);
            bag.Lock.EnterReadLock();
            try { return bag.State; }
            finally { bag.Lock.ExitReadLock(); }
        }

        public SharedViewState ApplyZoom(string sessionId, double factor, double cx, double cy)
        {
            var bag = GetOrCreate(sessionId);
            bag.Lock.EnterWriteLock();
            try
            {
                var newT = bag.State.Transform.Zoom(factor, cx, cy);
                bag.State = bag.State.WithTransform(newT);
                return bag.State;
            }
            finally { bag.Lock.ExitWriteLock(); }
        }

        public SharedViewState ApplyPan(string sessionId, double dx, double dy)
        {
            var bag = GetOrCreate(sessionId);
            bag.Lock.EnterWriteLock();
            try
            {
                var newT = bag.State.Transform.Pan(dx, dy);
                bag.State = bag.State.WithTransform(newT);
                return bag.State;
            }
            finally { bag.Lock.ExitWriteLock(); }
        }

        public SharedViewState FitToView(string sessionId, double imageW, double imageH, double vpW, double vpH)
        {
            var bag = GetOrCreate(sessionId);
            bag.Lock.EnterWriteLock();
            try
            {
                var t = AffineTransform2D.FitToView(imageW, imageH, vpW, vpH);
                bag.State = bag.State.WithTransform(t);
                return bag.State;
            }
            finally { bag.Lock.ExitWriteLock(); }
        }

        public SharedViewState SwitchLayer(string sessionId, ViewerLayerId layer)
        {
            var bag = GetOrCreate(sessionId);
            bag.Lock.EnterWriteLock();
            try
            {
                bag.State = bag.State.WithActiveLayer(layer);
                return bag.State;
            }
            finally { bag.Lock.ExitWriteLock(); }
        }

        public SharedViewState SetMode(string sessionId, CompareMode mode)
        {
            var bag = GetOrCreate(sessionId);
            bag.Lock.EnterWriteLock();
            try
            {
                bag.State = bag.State.WithMode(mode);
                return bag.State;
            }
            finally { bag.Lock.ExitWriteLock(); }
        }

        public SharedViewState SetSelectedRegion(string sessionId, NormRect region)
        {
            var bag = GetOrCreate(sessionId);
            bag.Lock.EnterWriteLock();
            try
            {
                bag.State = bag.State.WithSelectedRegion(region);
                return bag.State;
            }
            finally { bag.Lock.ExitWriteLock(); }
        }

        public SharedViewState SetSyncLock(string sessionId, bool locked)
        {
            var bag = GetOrCreate(sessionId);
            bag.Lock.EnterWriteLock();
            try
            {
                bag.State = bag.State.WithSyncLocked(locked);
                return bag.State;
            }
            finally { bag.Lock.ExitWriteLock(); }
        }

        // Annotation Operations
        public AdvancedAnnotation AddAnnotation(string sessionId, AdvancedAnnotation ann)
        {
            if (ann == null) throw new ArgumentNullException(nameof(ann));
            var bag = GetOrCreate(sessionId);
            bag.Lock.EnterWriteLock();
            try
            {
                if (bag.Annotations.Count >= MaxAnnotationsPerSession)
                    throw new InvalidOperationException($"Oturum ba��na maksimum {MaxAnnotationsPerSession} annotation.");

                ann.SessionId = sessionId;
                ann.ZOrder = bag.Annotations.Count;
                PushUndo(bag);
                bag.Annotations.Add(ann);

                if (ann.MirroredToAll)
                {
                    foreach (var layer in Enum.GetNames(typeof(ViewerLayerId)))
                    {
                        var layerKey = layer.ToLowerInvariant();
                        if (layerKey == ann.LayerId) continue;
                        var mirror = bag.CloneAnnotations().Last();
                        mirror.Id = Guid.NewGuid().ToString("N");
                        mirror.LayerId = layerKey;
                        mirror.ZOrder = bag.Annotations.Count;
                        bag.Annotations.Add(mirror);
                    }
                }
                return ann;
            }
            finally { bag.Lock.ExitWriteLock(); }
        }

        public bool UpdateAnnotation(string sessionId, string annotationId, string label, string description, RiskLevel risk, AnnotationCategory category)
        {
            var bag = GetOrCreate(sessionId);
            bag.Lock.EnterWriteLock();
            try
            {
                var ann = bag.Annotations.FirstOrDefault(a => a.Id == annotationId);
                if (ann == null || ann.IsLocked) return false;
                PushUndo(bag);
                ann.Label = label;
                ann.Description = description;
                ann.Risk = risk;
                ann.Category = category;
                return true;
            }
            finally { bag.Lock.ExitWriteLock(); }
        }

        public bool MoveAnnotation(string sessionId, string annotationId, double dNX, double dNY)
        {
            var bag = GetOrCreate(sessionId);
            bag.Lock.EnterWriteLock();
            try
            {
                var ann = bag.Annotations.FirstOrDefault(a => a.Id == annotationId);
                if (ann == null || ann.IsLocked) return false;
                PushUndo(bag);
                if (ann.Bounds != null)
                {
                    ann.Bounds.NX = Math.Max(0, Math.Min(1 - ann.Bounds.NW, ann.Bounds.NX + dNX));
                    ann.Bounds.NY = Math.Max(0, Math.Min(1 - ann.Bounds.NH, ann.Bounds.NY + dNY));
                }
                foreach (var p in ann.Points)
                {
                    p.X = Math.Max(0, Math.Min(1, p.X + dNX));
                    p.Y = Math.Max(0, Math.Min(1, p.Y + dNY));
                }
                return true;
            }
            finally { bag.Lock.ExitWriteLock(); }
        }

        public bool ResizeAnnotation(string sessionId, string annotationId, double nX, double nY, double nW, double nH)
        {
            var bag = GetOrCreate(sessionId);
            bag.Lock.EnterWriteLock();
            try
            {
                var ann = bag.Annotations.FirstOrDefault(a => a.Id == annotationId);
                if (ann == null || ann.IsLocked || ann.Bounds == null) return false;
                PushUndo(bag);
                ann.Bounds.NX = Math.Max(0, nX);
                ann.Bounds.NY = Math.Max(0, nY);
                ann.Bounds.NW = Math.Min(1 - ann.Bounds.NX, nW);
                ann.Bounds.NH = Math.Min(1 - ann.Bounds.NY, nH);
                return true;
            }
            finally { bag.Lock.ExitWriteLock(); }
        }

        public bool ToggleLock(string sessionId, string annotationId)
        {
            var bag = GetOrCreate(sessionId);
            bag.Lock.EnterWriteLock();
            try
            {
                var ann = bag.Annotations.FirstOrDefault(a => a.Id == annotationId);
                if (ann == null) return false;
                ann.IsLocked = !ann.IsLocked;
                return true;
            }
            finally { bag.Lock.ExitWriteLock(); }
        }

        public bool DeleteAnnotation(string sessionId, string annotationId)
        {
            var bag = GetOrCreate(sessionId);
            bag.Lock.EnterWriteLock();
            try
            {
                var ann = bag.Annotations.FirstOrDefault(a => a.Id == annotationId);
                if (ann == null || ann.IsLocked) return false;
                PushUndo(bag);
                bag.Annotations.Remove(ann);
                return true;
            }
            finally { bag.Lock.ExitWriteLock(); }
        }

        public IReadOnlyList<AdvancedAnnotation> GetAnnotations(string sessionId, string layerId = null)
        {
            var bag = GetOrCreate(sessionId);
            bag.Lock.EnterReadLock();
            try
            {
                IEnumerable<AdvancedAnnotation> q = bag.Annotations;
                if (!string.IsNullOrEmpty(layerId))
                    q = q.Where(a => string.Equals(a.LayerId, layerId, StringComparison.OrdinalIgnoreCase));
                return q.OrderBy(a => a.ZOrder).ToList();
            }
            finally { bag.Lock.ExitReadLock(); }
        }

        public void ReplaceAnnotations(string sessionId, IEnumerable<AdvancedAnnotation> annotations)
        {
            var bag = GetOrCreate(sessionId);
            bag.Lock.EnterWriteLock();
            try
            {
                bag.Annotations.Clear();
                foreach (var annotation in annotations ?? Enumerable.Empty<AdvancedAnnotation>())
                {
                    if (annotation == null) continue;
                    var clone = SessionBag.DeepClone(annotation);
                    clone.SessionId = sessionId;
                    clone.ZOrder = bag.Annotations.Count;
                    bag.Annotations.Add(clone);
                }
                bag.UndoStack.Clear();
                bag.RedoStack.Clear();
            }
            finally { bag.Lock.ExitWriteLock(); }
        }
        // Undo / Redo
        private const int MaxUndoDepth = 50;

        private static void PushUndo(SessionBag bag)
        {
            bag.UndoStack.Push(bag.CloneAnnotations());
            if (bag.UndoStack.Count > MaxUndoDepth)
            {
                var tmp = new Stack<List<AdvancedAnnotation>>(bag.UndoStack.Reverse().Take(MaxUndoDepth).Reverse());
                bag.UndoStack.Clear();
                foreach (var s in tmp) bag.UndoStack.Push(s);
            }
            bag.RedoStack.Clear();
        }

        public bool Undo(string sessionId)
        {
            var bag = GetOrCreate(sessionId);
            bag.Lock.EnterWriteLock();
            try
            {
                if (!bag.UndoStack.Any()) return false;
                bag.RedoStack.Push(bag.CloneAnnotations());
                var prev = bag.UndoStack.Pop();
                bag.Annotations.Clear();
                bag.Annotations.AddRange(prev);
                return true;
            }
            finally { bag.Lock.ExitWriteLock(); }
        }

        public bool Redo(string sessionId)
        {
            var bag = GetOrCreate(sessionId);
            bag.Lock.EnterWriteLock();
            try
            {
                if (!bag.RedoStack.Any()) return false;
                bag.UndoStack.Push(bag.CloneAnnotations());
                var next = bag.RedoStack.Pop();
                bag.Annotations.Clear();
                bag.Annotations.AddRange(next);
                return true;
            }
            finally { bag.Lock.ExitWriteLock(); }
        }

        public void Dispose()
        {
            if (_disposed) return;
            _disposed = true;
            _cleanupTimer.Dispose();
            foreach (var kv in _sessions.Values)
                kv.Lock.Dispose();
            _sessions.Clear();
        }
    }
}