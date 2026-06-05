using System;
using System.Collections.Concurrent;
using System.Collections.Generic;
using System.Linq;
using System.Threading;

namespace Sahtecilik.Services
{
    // ???????????????????????????????????????????????????????
    //  AUDIT MODELS
    // ???????????????????????????????????????????????????????

    public enum AuditEventType
    {
        PdfLoaded,
        PageRendered,
        PageAnalyzed,
        RegionSelected,
        AnnotationAdded,
        AnnotationDeleted,
        LayerToggled,
        ComparisonModeChanged,
        ZoomChanged,
        ExportRequested,
        ForensicsRun
    }

    public class AuditEvent
    {
        public string        Id        { get; set; } = Guid.NewGuid().ToString("N").Substring(0, 8);
        public DateTime      Timestamp { get; set; } = DateTime.UtcNow;
        public AuditEventType EventType { get; set; }
        public string        SessionId { get; set; }
        public string        User      { get; set; }
        public string        DocumentRef { get; set; }
        public string        Details   { get; set; }
        public double?       RiskBefore { get; set; }
        public double?       RiskAfter  { get; set; }
        public object        Payload    { get; set; }
    }

    public class AnnotationRecord
    {
        public string   Id          { get; set; } = Guid.NewGuid().ToString("N");
        public string   SessionId   { get; set; }
        public string   LayerId     { get; set; }   // vis / uv / ir / watermark / micro
        public string   Type        { get; set; }   // rectangle / arrow / text / freehand
        public string   Label       { get; set; }
        public string   RiskLevel   { get; set; }   // low / medium / high
        public string   Note        { get; set; }
        public string   User        { get; set; }
        public DateTime CreatedAt   { get; set; } = DateTime.UtcNow;
        // Koordinatlar (0-1 normalize, görsel boyutundan baðýmsýz)
        public double   NX          { get; set; }
        public double   NY          { get; set; }
        public double   NW          { get; set; }
        public double   NH          { get; set; }
    }

    // ???????????????????????????????????????????????????????
    //  SERVICE
    // ???????????????????????????????????????????????????????

    /// <summary>
    /// Thread-safe, immutable audit log ve annotation yönetimi.
    /// In-process (web sunucusu restart'ta sýfýrlanýr); 
    /// kalýcýlýk için DB'ye taþýnabilir.
    /// </summary>
    public class ForensicAuditService
    {
        private static readonly ConcurrentQueue<AuditEvent>               _events
            = new ConcurrentQueue<AuditEvent>();

        private static readonly ConcurrentDictionary<string, List<AnnotationRecord>> _annotations
            = new ConcurrentDictionary<string, List<AnnotationRecord>>();

        private static readonly ReaderWriterLockSlim _annLock
            = new ReaderWriterLockSlim();

        private const int MaxEvents = 2000;

        // ?? Audit Log ????????????????????????????????????????????????????

        public void Log(AuditEventType type, string sessionId, string user,
                        string docRef = null, string details = null,
                        double? riskBefore = null, double? riskAfter = null,
                        object payload = null)
        {
            var ev = new AuditEvent
            {
                EventType   = type,
                SessionId   = sessionId,
                User        = user ?? "anonymous",
                DocumentRef = docRef,
                Details     = details,
                RiskBefore  = riskBefore,
                RiskAfter   = riskAfter,
                Payload     = payload
            };

            _events.Enqueue(ev);

            // Trim - oldest first
            while (_events.Count > MaxEvents)
                _events.TryDequeue(out _);
        }

        public IReadOnlyList<AuditEvent> GetTimeline(string sessionId = null, int limit = 100)
        {
            var list = _events.AsEnumerable();
            if (!string.IsNullOrEmpty(sessionId))
                list = list.Where(e => e.SessionId == sessionId);
            return list.OrderByDescending(e => e.Timestamp).Take(limit).ToList();
        }

        // ?? Annotations ??????????????????????????????????????????????????

        public AnnotationRecord AddAnnotation(AnnotationRecord ann)
        {
            _annLock.EnterWriteLock();
            try
            {
                var list = _annotations.GetOrAdd(ann.SessionId, _ => new List<AnnotationRecord>());
                list.Add(ann);
                return ann;
            }
            finally { _annLock.ExitWriteLock(); }
        }

        public bool DeleteAnnotation(string sessionId, string annotationId)
        {
            _annLock.EnterWriteLock();
            try
            {
                if (!_annotations.TryGetValue(sessionId, out var list)) return false;
                var idx = list.FindIndex(a => a.Id == annotationId);
                if (idx < 0) return false;
                list.RemoveAt(idx);
                return true;
            }
            finally { _annLock.ExitWriteLock(); }
        }

        public IReadOnlyList<AnnotationRecord> GetAnnotations(string sessionId)
        {
            _annLock.EnterReadLock();
            try
            {
                if (!_annotations.TryGetValue(sessionId, out var list))
                    return Array.Empty<AnnotationRecord>();
                return list.ToList();
            }
            finally { _annLock.ExitReadLock(); }
        }
    }
}
