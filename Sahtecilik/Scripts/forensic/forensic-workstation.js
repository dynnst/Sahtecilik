/* =======================================================================
   FORENSIC WORKSTATION — Multi-Layer Synchronized Viewer v3.2 (DÜZELTİLMİŞ)
   ======================================================================= */
(function () {
    'use strict';

    var config = window.__forensicConfig;
    if (!config) throw new Error('Forensic config missing: window.__forensicConfig tanımlı değil.');

    var U = config.urls;
    var INSP_ID = config.inspectionId;

    /* ====================================================================
       SHARED VIEWPORT
       ==================================================================== */
    var VP = {
        scale: 1, tx: 0, ty: 0,

        zoom: function (f, cx, cy) {
            var ns = Math.max(0.05, Math.min(40, VP.scale * f));
            var r = ns / VP.scale;
            VP.tx = cx - (cx - VP.tx) * r;
            VP.ty = cy - (cy - VP.ty) * r;
            VP.scale = ns;
        },
        pan: function (dx, dy) { VP.tx += dx; VP.ty += dy; },
        fit: function () {
            VP.scale = 1;
            VP.tx = 0;
            VP.ty = 0;
        },
        base: function (img, wrap) {
            var iw = img && img.naturalWidth ? img.naturalWidth : 0;
            var ih = img && img.naturalHeight ? img.naturalHeight : 0;
            var vw = wrap ? wrap.clientWidth : 0;
            var vh = wrap ? wrap.clientHeight : 0;
            if (!iw || !ih || !vw || !vh) return { scale: 1, tx: 0, ty: 0 };
            var s = Math.min(vw / iw, vh / ih) * VP.scale;
            return {
                scale: s,
                tx: (vw - iw * s) / 2 + VP.tx,
                ty: (vh - ih * s) / 2 + VP.ty
            };
        },
        css: function (img, wrap) {
            var b = VP.base(img, wrap);
            return 'translate(' + b.tx.toFixed(2) + 'px,' + b.ty.toFixed(2) + 'px) scale(' + b.scale.toFixed(5) + ')';
        },
        i2sFor: function (img, wrap, x, y) {
            var b = VP.base(img, wrap);
            return { x: x * b.scale + b.tx, y: y * b.scale + b.ty };
        },
        s2iFor: function (img, wrap, x, y) {
            var b = VP.base(img, wrap);
            return { x: (x - b.tx) / b.scale, y: (y - b.ty) / b.scale };
        },
        norm2sFor: function (img, wrap, nx, ny, nw, nh, iw, ih) {
            var tl = VP.i2sFor(img, wrap, nx * iw, ny * ih);
            var br = VP.i2sFor(img, wrap, (nx + nw) * iw, (ny + nh) * ih);
            return { x: tl.x, y: tl.y, w: br.x - tl.x, h: br.y - tl.y };
        },
        s2normFor: function (img, wrap, sx, sy, sw, sh, iw, ih) {
            if (!iw || !ih) return { nx: 0, ny: 0, nw: 0, nh: 0 };
            var tl = VP.s2iFor(img, wrap, sx, sy), br = VP.s2iFor(img, wrap, sx + sw, sy + sh);
            var nx1 = Math.max(0, Math.min(1, tl.x / iw));
            var ny1 = Math.max(0, Math.min(1, tl.y / ih));
            var nx2 = Math.max(0, Math.min(1, br.x / iw));
            var ny2 = Math.max(0, Math.min(1, br.y / ih));
            return {
                nx: nx1, ny: ny1,
                nw: Math.max(0, nx2 - nx1), nh: Math.max(0, ny2 - ny1)
            };
        },
        i2s: function (x, y) { return VP.i2sFor(imgA, wrapA, x, y); },
        s2i: function (x, y) { return VP.s2iFor(imgA, wrapA, x, y); },
        norm2s: function (nx, ny, nw, nh, iw, ih) { return VP.norm2sFor(imgA, wrapA, nx, ny, nw, nh, iw, ih); },
        s2norm: function (sx, sy, sw, sh, iw, ih) { return VP.s2normFor(imgA, wrapA, sx, sy, sw, sh, iw, ih); }
    };

    /* ====================================================================
       APP STATE
       ==================================================================== */
    var S = {
        sessionId: null,
        wsData: null,
        activeLayer: 'vis',
        layerCache: { ref: {}, sub: {} },
        lastAnalysis: null,
        annCache: [],
        selectedAnnId: null,
        pendingRect: null,
        tool: 'rectangle',
        mode: 'normal',
        polyPts: [],
        freePts: [],
        arrowSt: null,
        drawing: false,
        rafPending: false,
        panDrag: { on: false, lx: 0, ly: 0 },
        drawDrag: { on: false, sx: 0, sy: 0, ex: 0, ey: 0 },
        annDrag: null,
        syncLocked: true,
        heatmapData: null,
        interactionMode: 'draw',
        lastMoveTime: 0,
        activeCanvas: null,
        rafMousePending: false,
        currentAbort: null
    };

    /* ====================================================================
       DOM Elements
       ==================================================================== */
    var $ = function (id) { return document.getElementById(id); };
    var wrapA = $('vwrap-a'), imgA = $('vimg-a');
    var heatA = $('heat-a'), overA = $('over-a'), annA = $('ann-a');
    var cmpA = $('cmp-a'), cmpImgA = $('cmp-img-a'), sliderA = $('slider-a');
    var wrapB = $('vwrap-b'), imgB = $('vimg-b');
    var heatB = $('heat-b'), overB = $('over-b'), annB = $('ann-b');
    var mmImg = $('minimap-img'), mmVp = $('minimap-vp');

    /* ====================================================================
       CANVAS INITIALIZATION
       ==================================================================== */
    function resizeCanvasOnce(wrap, canvases) {
        var w = wrap.clientWidth, h = wrap.clientHeight;
        canvases.forEach(function (c) {
            if (!c) return;
            c.style.width = w + 'px';
            c.style.height = h + 'px';
            if (c.width !== w || c.height !== h) {
                c.width = w;
                c.height = h;
            }
        });

    var fullscreenButton = $('btn-fullscreen');
    if (fullscreenButton) {
        fullscreenButton.addEventListener('click', function () {
            var root = $('ws-layout');
            if (!root) return;
            if (!document.fullscreenElement) {
                var request = root.requestFullscreen || root.webkitRequestFullscreen || root.msRequestFullscreen;
                if (request) request.call(root);
            } else {
                var exit = document.exitFullscreen || document.webkitExitFullscreen || document.msExitFullscreen;
                if (exit) exit.call(document);
            }
        });

        document.addEventListener('fullscreenchange', function () {
            var active = !!document.fullscreenElement;
            fullscreenButton.innerHTML = active
                ? '<i class="bi bi-fullscreen-exit me-1"></i> Tam Ekrandan Çık'
                : '<i class="bi bi-fullscreen me-1"></i> Tam Ekran';
            setTimeout(function () { fitAll(); redraw(); }, 120);
        });
    }
    }

    function initCanvases() {
        resizeCanvasOnce(wrapA, [heatA, overA, annA]);
        resizeCanvasOnce(wrapB, [heatB, overB, annB]);
        if (annA) annA.setAttribute('data-tool', S.tool);
        if (annB) annB.setAttribute('data-tool', S.tool);
    }

    if (document.readyState === 'loading') {
        document.addEventListener('DOMContentLoaded', initCanvases);
    } else {
        initCanvases();
    }

    var resizeTimeout;
    window.addEventListener('resize', function () {
        clearTimeout(resizeTimeout);
        resizeTimeout = setTimeout(function () {
            resizeCanvasOnce(wrapA, [heatA, overA, annA]);
            resizeCanvasOnce(wrapB, [heatB, overB, annB]);
            redraw();
        }, 150);
    });

    /* ====================================================================
       COORDINATE TRANSFORMATION
       ==================================================================== */
    function getCanvasPoint(canvas, e) {
        var rect = canvas.getBoundingClientRect();
        var scaleX = canvas.width / rect.width;
        var scaleY = canvas.height / rect.height;
        var canvasX = (e.clientX - rect.left) * scaleX;
        var canvasY = (e.clientY - rect.top) * scaleY;
        return { x: canvasX, y: canvasY };
    }

    /* ====================================================================
       DRAW HELPERS
       ==================================================================== */
    function drawOver(canvas, imgEl, wrap) {
        if (!$('chk-ann').checked) { var ctx = canvas.getContext('2d'); ctx.clearRect(0, 0, canvas.width, canvas.height); return; }
        var ctx = canvas.getContext('2d');
        ctx.clearRect(0, 0, canvas.width, canvas.height);
        if (!imgEl.naturalWidth) return;
        var iw = imgEl.naturalWidth, ih = imgEl.naturalHeight;

        if (S.selectedAnnId) {
            var a = S.annCache.find(function (x) { return x.id === S.selectedAnnId; });
            if (a && a.bounds) {
                var rc2 = VP.norm2sFor(imgEl, wrap, a.bounds.nX, a.bounds.nY, a.bounds.nW, a.bounds.nH, iw, ih);
                ctx.strokeStyle = '#3b82f6'; ctx.lineWidth = 3; ctx.setLineDash([8, 4]);
                ctx.strokeRect(rc2.x, rc2.y, rc2.w, rc2.h);
                ctx.setLineDash([]);
            }
        }
    }

    function drawHeat(canvas, imgEl, wrap) {
        if (!$('chk-heatmap').checked) { var ctx = canvas.getContext('2d'); ctx.clearRect(0, 0, canvas.width, canvas.height); return; }
        var ctx = canvas.getContext('2d');
        ctx.clearRect(0, 0, canvas.width, canvas.height);
        if (!S.heatmapData || !imgEl.naturalWidth) return;
        var opacity = parseInt($('sl-heat-opacity').value, 10) / 100;
        var iw = imgEl.naturalWidth, ih = imgEl.naturalHeight;
        for (var i = 0; i < S.heatmapData.length; i++) {
            var p = S.heatmapData[i];
            if (!p) continue;
            var sx = VP.i2sFor(imgEl, wrap, p.x * iw, p.y * ih);
            var rad = Math.max(2, 12 * p.v);
            ctx.beginPath(); ctx.arc(sx.x, sx.y, rad, 0, 2 * Math.PI);
            var grad = ctx.createRadialGradient(sx.x, sx.y, 1, sx.x, sx.y, rad);
            grad.addColorStop(0, 'rgba(239,68,68,' + (0.8 * opacity) + ')');
            grad.addColorStop(1, 'rgba(239,68,68,0)');
            ctx.fillStyle = grad;
            ctx.fill();
        }
    }

    function drawAnns(canvas, imgEl, wrap, side) {
        if (!$('chk-ann').checked) { var ctx = canvas.getContext('2d'); ctx.clearRect(0, 0, canvas.width, canvas.height); return; }
        var ctx = canvas.getContext('2d');
        ctx.clearRect(0, 0, canvas.width, canvas.height);
        if (!imgEl.naturalWidth) return;
        var iw = imgEl.naturalWidth, ih = imgEl.naturalHeight;
        S.annCache.forEach(function (a) {
            var visible = (a.layerId === S.activeLayer) || (a.mirroredToAll);
            if (!visible) return;
            var col = { high: '#ef4444', medium: '#f59e0b', low: '#22c55e' }[(a.risk || 'medium').toLowerCase()] || '#f59e0b';
            ctx.strokeStyle = col; ctx.lineWidth = 2; ctx.setLineDash([]);

            if (a.bounds && a.bounds.nW > 0 && a.bounds.nH > 0) {
                var rc = VP.norm2sFor(imgEl, wrap, a.bounds.nX, a.bounds.nY, a.bounds.nW, a.bounds.nH, iw, ih);
                ctx.strokeRect(rc.x, rc.y, rc.w, rc.h);
                if (a.label) {
                    ctx.font = '10px sans-serif'; ctx.fillStyle = col;
                    ctx.fillText(a.label, rc.x + 2, rc.y - 2);
                }
                return;
            }

            if (a.points && a.points.length) {
                drawAnnotationPoints(ctx, a, imgEl, wrap, iw, ih, col);
            }
        });
    }

    function drawAnnotationPoints(ctx, ann, imgEl, wrap, iw, ih, color) {
        var pts = ann.points.map(function (p) {
            return VP.i2sFor(imgEl, wrap, (p.x || 0) * iw, (p.y || 0) * ih);
        });
        if (!pts.length) return;

        ctx.beginPath();
        ctx.moveTo(pts[0].x, pts[0].y);
        for (var i = 1; i < pts.length; i++) ctx.lineTo(pts[i].x, pts[i].y);

        var type = String(ann.type || '').toLowerCase();
        if (type === 'polygon' && pts.length > 2) ctx.closePath();
        ctx.stroke();

        if (type === 'arrow' && pts.length >= 2) {
            drawArrow(ctx, pts[0].x, pts[0].y, pts[1].x, pts[1].y, color);
        }

        if (ann.label) {
            ctx.font = '10px sans-serif';
            ctx.fillStyle = color;
            ctx.fillText(ann.label, pts[0].x + 2, pts[0].y - 2);
        }
    }

    function drawInProg(canvas) {
        redraw();
        var ctx = canvas.getContext('2d');

        if (S.drawDrag.on && S.tool === 'rectangle' && S.drawDrag.ex !== undefined) {
            var sx = S.drawDrag.sx, sy = S.drawDrag.sy;
            var ex = S.drawDrag.ex, ey = S.drawDrag.ey;
            var x = Math.min(sx, ex), y = Math.min(sy, ey);
            var w = Math.abs(ex - sx), h = Math.abs(ey - sy);
            ctx.strokeStyle = '#f59e0b';
            ctx.fillStyle = 'rgba(245,158,11,0.15)';
            ctx.lineWidth = 2;
            ctx.setLineDash([5, 3]);
            ctx.fillRect(x, y, w, h);
            ctx.strokeRect(x, y, w, h);
            ctx.setLineDash([]);

            if (S.syncLocked) {
                var srcImg = (canvas === annA) ? imgA : imgB;
                var srcWrap = (canvas === annA) ? wrapA : wrapB;
                var dstCanvas = (canvas === annA) ? annB : annA;
                var dstImg = (canvas === annA) ? imgB : imgA;
                var dstWrap = (canvas === annA) ? wrapB : wrapA;
                if (srcImg.naturalWidth && srcImg.naturalHeight && dstImg.naturalWidth && dstImg.naturalHeight) {
                    var norm = VP.s2normFor(srcImg, srcWrap, x, y, w, h, srcImg.naturalWidth, srcImg.naturalHeight);
                    if (norm.nw > 0 && norm.nh > 0) {
                        drawSyncRect(dstCanvas, dstImg, dstWrap, norm.nx, norm.ny, norm.nw, norm.nh);
                    }
                }
            }
        }

        if (!S.drawing) return;
        ctx.strokeStyle = '#f59e0b'; ctx.fillStyle = 'rgba(245,158,11,0.2)'; ctx.lineWidth = 2;

        if (S.tool === 'polygon' && S.polyPts.length > 0) {
            ctx.beginPath(); ctx.moveTo(S.polyPts[0].x, S.polyPts[0].y);
            for (var i = 1; i < S.polyPts.length; i++) ctx.lineTo(S.polyPts[i].x, S.polyPts[i].y);
            if (S.polyPts.length > 2) ctx.closePath();
            ctx.stroke();
        }
        else if (S.tool === 'freehand' && S.freePts.length > 1) {
            ctx.beginPath(); ctx.moveTo(S.freePts[0].x, S.freePts[0].y);
            for (var i = 1; i < S.freePts.length; i++) ctx.lineTo(S.freePts[i].x, S.freePts[i].y);
            ctx.stroke();
        }
    }

    function drawArrow(ctx, x1, y1, x2, y2, color) {
        ctx.beginPath(); ctx.moveTo(x1, y1); ctx.lineTo(x2, y2); ctx.stroke();
        var angle = Math.atan2(y2 - y1, x2 - x1);
        var size = 10;
        ctx.beginPath();
        ctx.moveTo(x2, y2);
        ctx.lineTo(x2 - size * Math.cos(angle - Math.PI / 6), y2 - size * Math.sin(angle - Math.PI / 6));
        ctx.lineTo(x2 - size * Math.cos(angle + Math.PI / 6), y2 - size * Math.sin(angle + Math.PI / 6));
        ctx.fillStyle = color; ctx.fill();
    }

    function updateMinimap() {
        if (!imgA.naturalWidth) return;
        var mapW = mmImg.clientWidth, mapH = mmImg.clientHeight;
        var imgW = imgA.naturalWidth, imgH = imgA.naturalHeight;
        var vpW = wrapA.clientWidth, vpH = wrapA.clientHeight;
        var scaleX = mapW / imgW, scaleY = mapH / imgH;
        var vpLeft = VP.tx / VP.scale * scaleX;
        var vpTop = VP.ty / VP.scale * scaleY;
        var vpWidth = vpW / VP.scale * scaleX;
        var vpHeight = vpH / VP.scale * scaleY;
        mmVp.style.left = vpLeft + 'px';
        mmVp.style.top = vpTop + 'px';
        mmVp.style.width = vpWidth + 'px';
        mmVp.style.height = vpHeight + 'px';
    }

    /* ====================================================================
       RENDER LOOP
       ==================================================================== */
    function redraw() {
        if (S.rafPending) return;
        S.rafPending = true;
        requestAnimationFrame(function () {
            S.rafPending = false;
            var tA = VP.css(imgA, wrapA);
            var tB = VP.css(imgB, wrapB);
            imgA.style.transform = tA;
            imgB.style.transform = tB;
            if (cmpImgA && cmpImgA.src && cmpImgA.src !== window.location.href && cmpImgA.src !== '')
                cmpImgA.style.transform = tA;

            drawOver(overA, imgA, wrapA);
            drawHeat(heatA, imgA, wrapA);
            drawAnns(annA, imgA, wrapA, 'ref');
            drawInProg(annA);

            drawOver(overB, imgB, wrapB);
            drawHeat(heatB, imgB, wrapB);
            drawAnns(annB, imgB, wrapB, 'sub');
            drawInProg(annB);

            updateMinimap();
            $('tb-zoom-val').textContent = Math.round(VP.scale * 100) + '%';
            $('st-zoom').textContent = 'Zoom: ' + Math.round(VP.scale * 100) + '%';
        });
    }

    /* ====================================================================
       ANNOTATIONS & HELPERS
       ==================================================================== */
    var esc = function (s) {
        return String(s == null ? '' : s)
            .replace(/&/g, '&amp;')
            .replace(/</g, '&lt;')
            .replace(/>/g, '&gt;')
            .replace(/"/g, '&quot;')
            .replace(/'/g, '&#39;');
    };

    function normalizeAnnotation(a) {
        a = a || {};
        var b = a.bounds || a.Bounds || null;
        var points = (a.points || a.Points || []).map(function (p) {
            return {
                x: Number(p.x != null ? p.x : p.X) || 0,
                y: Number(p.y != null ? p.y : p.Y) || 0
            };
        });
        var bounds = b ? {
            nX: Number(b.nX != null ? b.nX : b.NX) || 0,
            nY: Number(b.nY != null ? b.nY : b.NY) || 0,
            nW: Number(b.nW != null ? b.nW : b.NW) || 0,
            nH: Number(b.nH != null ? b.nH : b.NH) || 0
        } : null;
        return {
            id: a.id || a.Id || '',
            sessionId: a.sessionId || a.SessionId || '',
            layerId: String(a.layerId || a.LayerId || '').toLowerCase(),
            mirroredToAll: !!(a.mirroredToAll || a.MirroredToAll),
            bounds: bounds,
            points: points,
            type: a.type || a.Type || 'Rectangle',
            risk: String(a.risk || a.Risk || 'medium').toLowerCase(),
            category: String(a.category || a.Category || 'suspicious').toLowerCase(),
            label: a.label || a.Label || '',
            description: a.description || a.Description || '',
            createdBy: a.createdBy || a.CreatedBy || '',
            createdAt: a.createdAt || a.CreatedAt || '',
            isLocked: !!(a.isLocked || a.IsLocked),
            zOrder: Number(a.zOrder != null ? a.zOrder : a.ZOrder) || 0
        };
    }

    function post(url, data) {
        var fd = new FormData(); Object.keys(data).forEach(function (k) { fd.append(k, data[k]); });
        var csrf = document.querySelector('input[name="__RequestVerificationToken"]');
        if (csrf) fd.append('__RequestVerificationToken', csrf.value);
        return fetch(url, { method: 'POST', body: fd }).then(function (r) {
            if (!r.ok) throw new Error('HTTP ' + r.status);
            return r.json();
        });
    }

    function readJsonOrError(r) {
        return r.text().then(function (text) {
            var data = null;
            try { data = text ? JSON.parse(text) : null; } catch (_) { }
            if (!r.ok) {
                throw new Error((data && data.error) || text || ('Sunucu: ' + r.status));
            }
            return data || {};
        });
    }

    function showMsg(m) { var el = $('st-msg'); if (el) el.textContent = m; setTimeout(function () { if (el) el.textContent = ''; }, 4000); }
    function showErr(m) {
        var e = $('error-a');
        if (e) { e.textContent = m; e.classList.remove('d-none'); setTimeout(function () { e.classList.add('d-none'); }, 6000); }
        // Analiz paneline de yaz — kullanıcı her zaman error-a'yı göremeyebilir
        var ap = $('analysis-panel');
        if (ap) ap.innerHTML = '<div class="alert alert-danger py-2 mb-0 small"><i class="bi bi-exclamation-triangle-fill me-1"></i>' + esc(m) + '</div>';
        var rb = $('risk-badge');
        if (rb) { rb.textContent = 'Hata'; rb.className = 'badge bg-danger'; }
    }
    function fmtCrop(c) {
        if (!c) return '';
        return 'x:' + (c.x || 0) + ' y:' + (c.y || 0) + ' ' + (c.w || 0) + '×' + (c.h || 0);
    }

    function openRoiImageModal(src, title) {
        var img = $('roi-image-modal-img');
        var ttl = $('roi-image-modal-title');
        if (!img || !ttl || !src) return;
        img.src = src;
        ttl.textContent = title || 'Seçilen Alan';

        if (window.bootstrap && bootstrap.Modal) {
            bootstrap.Modal.getOrCreateInstance($('roi-image-modal')).show();
        } else {
            window.open(src, '_blank');
        }
    }

    /* ====================================================================
       EVENT LISTENERS (UI)
       ==================================================================== */
    $('tb-layer').addEventListener('change', function () {
        S.activeLayer = this.value;
        if (S.wsData && (!S.layerCache.ref[S.activeLayer] || !S.layerCache.sub[S.activeLayer]))
            loadLayerImages(S.activeLayer);
        else
            redraw();
        $('st-layer').textContent = 'Katman: ' + S.activeLayer.toUpperCase();
    });

    $('btn-sync-lock').addEventListener('click', function () {
        S.syncLocked = !S.syncLocked;
        this.classList.toggle('active', S.syncLocked);
        showMsg('Senkronizasyon ' + (S.syncLocked ? 'kilitlendi.' : 'açıldı.'));
    });

    $('chk-heatmap').addEventListener('change', redraw);
    $('chk-ann').addEventListener('change', redraw);
    // KALDIRILDI: $('chk-ocr') – artık yok
    $('sl-heat-opacity').addEventListener('input', redraw);

    function applyZoom(f, cx, cy) {
        cx = (cx === undefined) ? wrapA.clientWidth / 2 : cx;
        cy = (cy === undefined) ? wrapA.clientHeight / 2 : cy;
        VP.zoom(f, cx, cy); redraw();
        if (S.syncLocked && S.sessionId) post(U.syncZoom, { sessionId: S.sessionId, factor: f, cx: cx, cy: cy });
    }
    function fitAll() {
        if (!imgA.naturalWidth && !imgB.naturalWidth) return;
        VP.fit(); redraw();
        if (S.sessionId) post(U.syncFit, { sessionId: S.sessionId, imageW: 1, imageH: 1, vpW: Math.min(wrapA.clientWidth, wrapB.clientWidth), vpH: Math.min(wrapA.clientHeight, wrapB.clientHeight) });
    }
    $('btn-zoom-in').addEventListener('click', function () { applyZoom(1.25); });
    $('btn-zoom-out').addEventListener('click', function () { applyZoom(0.8); });
    $('btn-zoom-fit').addEventListener('click', fitAll);

    /* Pan Setup */
    function setupPan(wrapper) {
        wrapper.addEventListener('mousedown', function (e) {
            if (e.button === 1 || (e.button === 0 && S.interactionMode === MODES.PAN)) {
                S.panDrag.on = true;
                S.panDrag.lx = e.clientX;
                S.panDrag.ly = e.clientY;
                wrapper.style.cursor = 'grabbing';
                e.preventDefault();
                e.stopPropagation();
            }
        });
    }

    setupPan(wrapA);
    setupPan(wrapB);

    document.addEventListener('mousemove', function (e) {
        if (!S.panDrag.on) return;
        VP.pan(e.clientX - S.panDrag.lx, e.clientY - S.panDrag.ly);
        S.panDrag.lx = e.clientX;
        S.panDrag.ly = e.clientY;
        redraw();
    });

    document.addEventListener('mouseup', function () {
        if (!S.panDrag.on) return;
        S.panDrag.on = false;
        if (wrapA) wrapA.style.cursor = '';
        if (wrapB) wrapB.style.cursor = '';
    });

    [wrapA, wrapB].forEach(function (w) {
        w.addEventListener('wheel', function (e) {
            e.preventDefault();
            var r = w.getBoundingClientRect();
            applyZoom(e.deltaY < 0 ? 1.1 : 0.909, e.clientX - r.left, e.clientY - r.top);
        }, { passive: false });
    });

    /* Compare Mode */
    document.querySelectorAll('[data-mode]').forEach(function (btn) {
        btn.addEventListener('click', function () {
            document.querySelectorAll('[data-mode]').forEach(function (b) { b.classList.remove('active'); });
            this.classList.add('active'); setMode(this.dataset.mode);
        });
    });
    function setMode(m) {
        S.mode = m; $('st-mode').textContent = 'Mod: ' + m;
        if (m === 'diff') { cmpA.style.display = 'block'; renderDiff(); }
        else { cmpA.style.display = 'none'; redraw(); }
    }
    function renderDiff() {
        if (!imgA.naturalWidth || !imgB.naturalWidth) return;
        var w = imgA.naturalWidth, h = imgA.naturalHeight;
        var oc = document.createElement('canvas'); oc.width = w; oc.height = h;
        var ctx = oc.getContext('2d');
        try {
            ctx.drawImage(imgA, 0, 0, w, h);
            var dA = ctx.getImageData(0, 0, w, h);
            ctx.clearRect(0, 0, w, h);
            ctx.drawImage(imgB, 0, 0, w, h);
            var dB = ctx.getImageData(0, 0, w, h);
        } catch (e) {
            showErr('Canvas security restriction');
            return;
        }
        var out = ctx.createImageData(w, h);
        for (var i = 0; i < dA.data.length; i += 16) {
            var dv = Math.abs(dA.data[i] - dB.data[i]) + Math.abs(dA.data[i + 1] - dB.data[i + 1]) + Math.abs(dA.data[i + 2] - dB.data[i + 2]);
            var v = Math.min(255, dv * 3);
            out.data[i] = v; out.data[i + 1] = Math.max(0, 128 - v); out.data[i + 2] = 0; out.data[i + 3] = dv > 15 ? 220 : 0;
        }
        ctx.putImageData(out, 0, 0); cmpImgA.src = oc.toDataURL('image/jpeg', 0.92); redraw();
    }
    var sliderActive = false;
    sliderA.addEventListener('mousedown', function (e) {
        sliderActive = true; e.preventDefault();
    });
    document.addEventListener('mousemove', function (e) {
        if (!sliderActive) return;
        var rect = wrapA.getBoundingClientRect();
        var x = Math.min(rect.width - 3, Math.max(0, e.clientX - rect.left));
        sliderA.style.left = x + 'px';
        cmpImgA.style.clip = 'rect(0px, ' + x + 'px, ' + rect.height + 'px, 0px)';
    });
    document.addEventListener('mouseup', function () { sliderActive = false; });

    /* Drawing Tools – SADECE DESTEKLENEN ARAÇLAR */
    document.querySelectorAll('[data-tool]').forEach(function (btn) {
        btn.addEventListener('click', function () {
            document.querySelectorAll('[data-tool]').forEach(function (b) { b.classList.remove('active'); });
            this.classList.add('active');
            S.tool = this.dataset.tool;
            S.polyPts = []; S.freePts = []; S.arrowSt = null; S.drawing = false;
            $('st-tool').textContent = 'Araç: ' + S.tool;
            if (annA) annA.setAttribute('data-tool', S.tool);
            if (annB) annB.setAttribute('data-tool', S.tool);
        });
    });

    /* Pan Mode Toggle */
    var MODES = { PAN: 'pan', DRAW: 'draw' };
    S.interactionMode = MODES.DRAW;

    document.addEventListener('keydown', function (e) {
        if (e.code === 'Space' && !S.panDrag.on && e.target.tagName !== 'INPUT' && e.target.tagName !== 'TEXTAREA') {
            e.preventDefault();
            S.interactionMode = MODES.PAN;
            if (wrapA) wrapA.classList.add('panning');
            if (wrapB) wrapB.classList.add('panning');
            document.body.style.cursor = 'grab';
        }
    });

    document.addEventListener('keyup', function (e) {
        if (e.code === 'Space') {
            S.interactionMode = MODES.DRAW;
            if (wrapA) wrapA.classList.remove('panning');
            if (wrapB) wrapB.classList.remove('panning');
            document.body.style.cursor = '';
        }
    });

    /* SetupDraw (FIXED) */
    function setupDraw(canvas, img, wrap) {
        canvas.addEventListener('mousedown', function (e) {
            if (S.panDrag.on || S.interactionMode === MODES.PAN) return;
            var p = getCanvasPoint(canvas, e);

            if (!S.drawing) {
                var iw = img.naturalWidth, ih = img.naturalHeight;
                var ip = VP.s2iFor(img, wrap, p.x, p.y);
                for (var i = S.annCache.length - 1; i >= 0; i--) {
                    var a = S.annCache[i];
                    if ((a.layerId !== S.activeLayer && !a.mirroredToAll) || !a.bounds || a.isLocked) continue;
                    var bx = a.bounds.nX * iw, by = a.bounds.nY * ih, bw = a.bounds.nW * iw, bh = a.bounds.nH * ih;
                    if (ip.x >= bx && ip.x <= bx + bw && ip.y >= by && ip.y <= by + bh) {
                        selectAnn(a.id);
                        S.annDrag = { id: a.id, mx: ip.x, my: ip.y };
                        e.stopPropagation();
                        return;
                    }
                }
            }

            if (S.tool === 'polygon') {
                if (e.button === 2) { finalisePolygon(img, wrap); return; }
                S.polyPts.push(p);
                S.drawing = true;
                if (!S.rafMousePending) {
                    S.rafMousePending = true;
                    requestAnimationFrame(function () {
                        redraw();
                        S.rafMousePending = false;
                    });
                }
                return;
            }
            if (S.tool === 'freehand') {
                S.freePts = [p];
                S.drawing = true;
                S.drawDrag.on = true;
                S.activeCanvas = canvas; // EKLENDI
                return;
            }
            if (S.tool === 'arrow') {
                S.arrowSt = p;
                S.drawing = true;
                S.drawDrag.on = true;
                S.activeCanvas = canvas; // EKLENDİ
                return;
            }
            // rectangle
            S.drawDrag.on = true;
            S.drawDrag.sx = p.x;
            S.drawDrag.sy = p.y;
            S.activeCanvas = canvas;
            S.drawDrag.ex = p.x;
            S.drawDrag.ey = p.y;
            S.pendingRect = null;
            $('btn-ann-add').disabled = true;
            $('btn-roi-analyze').disabled = true;
        });

        canvas.addEventListener('mousemove', function (e) {
            var now = Date.now();
            if (now - S.lastMoveTime < 16) return;
            S.lastMoveTime = now;

            var canvasPoint = getCanvasPoint(canvas, e);
            var imagePoint = VP.s2iFor(img, wrap, canvasPoint.x, canvasPoint.y);
            $('st-coords').textContent = 'Img: ' + Math.round(imagePoint.x) + '×' + Math.round(imagePoint.y);

            if (S.annDrag) {
                var iw = img.naturalWidth, ih = img.naturalHeight;
                var dNX = (imagePoint.x - S.annDrag.mx) / iw;
                var dNY = (imagePoint.y - S.annDrag.my) / ih;
                S.annDrag.mx = imagePoint.x;
                S.annDrag.my = imagePoint.y;
                var a = S.annCache.find(function (x) { return x.id === S.annDrag.id; });
                if (a && a.bounds) {
                    a.bounds.nX = Math.max(0, Math.min(1 - a.bounds.nW, a.bounds.nX + dNX));
                    a.bounds.nY = Math.max(0, Math.min(1 - a.bounds.nH, a.bounds.nY + dNY));
                }
                redraw();
                e.stopPropagation();
                return;
            }

            if (!S.drawDrag.on) return;

            if (S.tool === 'rectangle') {
                S.drawDrag.ex = canvasPoint.x;
                S.drawDrag.ey = canvasPoint.y;
                drawInProg(canvas);
                return;
            }

            if (S.tool === 'freehand') {
                S.freePts.push(canvasPoint);
                redraw();
                return;
            }

            if (S.tool === 'arrow' && S.arrowSt) {
                var ctx = canvas.getContext('2d');
                ctx.clearRect(0, 0, canvas.width, canvas.height);
                drawArrow(ctx, S.arrowSt.x, S.arrowSt.y, canvasPoint.x, canvasPoint.y, '#93c5fd');
                return;
            }
        });

        canvas.addEventListener('mouseup', function (e) {
            if (S.annDrag) {
                var ds = S.annDrag;
                S.annDrag = null;
                var a = S.annCache.find(function (x) { return x.id === ds.id; });
                if (a && a.bounds && S.sessionId) {
                    post(U.resizeAnn, {
                        sessionId: S.sessionId,
                        annotationId: ds.id,
                        nx: a.bounds.nX,
                        ny: a.bounds.nY,
                        nw: a.bounds.nW,
                        nh: a.bounds.nH
                    });
                }
                e.stopPropagation();
                return;
            }

            if (!S.drawDrag.on) return;
            S.drawDrag.on = false;

            var canvasPoint = getCanvasPoint(canvas, e);
            var iw = img.naturalWidth, ih = img.naturalHeight;

            if (S.tool === 'freehand') {
                S.freePts.push(canvasPoint);
                finaliseFreehand(img, wrap);
                return;
            }

            if (S.tool === 'arrow' && S.arrowSt) {
                finaliseArrow(img, wrap, S.arrowSt, canvasPoint);
                return;
            }

            // Rectangle finalization
            var x = Math.min(S.drawDrag.sx, canvasPoint.x);
            var y = Math.min(S.drawDrag.sy, canvasPoint.y);
            var w = Math.abs(canvasPoint.x - S.drawDrag.sx);
            var h2 = Math.abs(canvasPoint.y - S.drawDrag.sy);
            S.activeCanvas = null;
            if (w < 8 || h2 < 8 || !iw || !ih) { redraw(); return; }
            var normRect = VP.s2normFor(img, wrap, x, y, w, h2, iw, ih);
            if (normRect.nw <= 0.002 || normRect.nh <= 0.002) {
                S.pendingRect = null;
                $('btn-ann-add').disabled = true;
                $('btn-roi-analyze').disabled = true;
                redraw();
                return;
            }
            S.pendingRect = normRect;
            $('btn-ann-add').disabled = false;
            $('btn-roi-analyze').disabled = false;
            redraw();
        });

        canvas.addEventListener('contextmenu', function (e) { e.preventDefault(); });
    }
    setupDraw(annA, imgA, wrapA);
    setupDraw(annB, imgB, wrapB);

    function finalisePolygon(img, wrap) {
        if (S.polyPts.length < 3) { S.polyPts = []; S.drawing = false; return; }
        var iw = img.naturalWidth, ih = img.naturalHeight;
        var pts = S.polyPts.map(function (p) { var i = VP.s2iFor(img, wrap, p.x, p.y); return { x: Math.max(0, Math.min(1, i.x / iw)), y: Math.max(0, Math.min(1, i.y / ih)) }; });
        S.polyPts = []; S.drawing = false;
        if (!S.sessionId) { alert('Önce PDF yükleyin.'); return; }
        submitAnn({ type: 'polygon', points: pts });
    }
    function finaliseFreehand(img, wrap) {
        if (S.freePts.length < 4) { S.freePts = []; S.drawing = false; return; }
        var iw = img.naturalWidth, ih = img.naturalHeight;
        var step = Math.max(1, Math.floor(S.freePts.length / 100));
        var pts = S.freePts.filter(function (_, i) { return i % step === 0; }).map(function (p) { var i = VP.s2iFor(img, wrap, p.x, p.y); return { x: Math.max(0, Math.min(1, i.x / iw)), y: Math.max(0, Math.min(1, i.y / ih)) }; });
        S.freePts = []; S.drawing = false;
        if (!S.sessionId) { alert('Önce PDF yükleyin.'); return; }
        submitAnn({ type: 'freehand', points: pts });
    }
    function finaliseArrow(img, wrap, st, en) {
        S.arrowSt = null; S.drawing = false;
        var iw = img.naturalWidth, ih = img.naturalHeight;
        function n(p) { var i = VP.s2iFor(img, wrap, p.x, p.y); return { x: Math.max(0, Math.min(1, i.x / iw)), y: Math.max(0, Math.min(1, i.y / ih)) }; }
        if (!S.sessionId) { alert('Önce PDF yükleyin.'); return; }
        submitAnn({ type: 'arrow', points: [n(st), n(en)] });
    }

    /* Annotation CRUD */
    function submitAnn(geom) {
        var fd = new FormData();
        var csrf = document.querySelector('input[name="__RequestVerificationToken"]');
        if (csrf) fd.append('__RequestVerificationToken', csrf.value);
        fd.append('sessionId', S.sessionId); fd.append('layerId', S.activeLayer);
        fd.append('type', geom.type || S.tool); fd.append('label', $('ann-label').value || 'Annotation');
        fd.append('description', $('ann-desc').value); fd.append('risk', $('ann-risk').value);
        fd.append('category', $('ann-cat').value); fd.append('mirroredToAll', $('chk-mirror').checked ? 'true' : 'false');
        fd.append('nx', geom.bounds ? geom.bounds.nx : 0); fd.append('ny', geom.bounds ? geom.bounds.ny : 0);
        fd.append('nw', geom.bounds ? geom.bounds.nw : 0); fd.append('nh', geom.bounds ? geom.bounds.nh : 0);
        if (geom.points && geom.points.length) fd.append('pointsJson', JSON.stringify(geom.points));
        fetch(U.addAnn, { method: 'POST', body: fd }).then(function (r) { if (!r.ok) throw new Error(); return r.json(); })
            .then(function (d) { if (!d.success) throw new Error(d.error); $('ann-label').value = ''; $('ann-desc').value = ''; refreshAnns(); refreshTimeline(); showMsg('Annotation eklendi.'); })
            .catch(function (e) { showErr(e.message); });
    }
    function refreshAnns() {
        if (!S.sessionId) return;
        fetch(U.getAnns + '?sessionId=' + encodeURIComponent(S.sessionId))
            .then(function (r) { return r.json(); })
            .then(function (d) {
                S.annCache = (d.annotations || []).map(normalizeAnnotation);
                $('ann-count').textContent = S.annCache.length;
                renderAnnList();
                redraw();
            }).catch(function () { });
    }
    function renderAnnList() {
        var html = S.annCache.map(function (a) {
            var rc = (a.risk || 'medium').toLowerCase() === 'high' ? 'risk-high' : (a.risk || 'medium').toLowerCase() === 'low' ? 'risk-low' : 'risk-medium';
            var lk = a.isLocked ? '<i class="bi bi-lock-fill text-warning ms-1"></i>' : '';
            return '<div class="ann-item d-flex justify-content-between align-items-center" data-id="' + a.id + '">'
                + '<span class="' + rc + '"><i class="bi bi-record-fill me-1"></i>' + esc(a.label || 'Annotation') + ' <span class="text-muted" style="font-size:9px">[' + esc(a.type || '') + '·' + esc(a.layerId || '') + ']</span>' + lk + '</span>'
                + '<div class="d-flex gap-1"><button class="btn btn-link btn-sm p-0 text-warning lock-ann" data-id="' + a.id + '"><i class="bi bi-lock"></i></button>'
                + '<button class="btn btn-link btn-sm p-0 text-danger del-ann" data-id="' + a.id + '"><i class="bi bi-trash"></i></button></div></div>';
        }).join('');
        $('ann-list').innerHTML = html || '<p class="text-muted small p-2 mb-0">Annotation yok.</p>';
        document.querySelectorAll('.ann-item').forEach(function (el) {
            el.addEventListener('click', function (e) { if (!e.target.closest('.lock-ann') && !e.target.closest('.del-ann')) selectAnn(el.dataset.id); });
        });
        document.querySelectorAll('.lock-ann').forEach(function (btn) {
            btn.addEventListener('click', function (e) { e.stopPropagation(); lkAnn(btn.dataset.id); });
        });
        document.querySelectorAll('.del-ann').forEach(function (btn) {
            btn.addEventListener('click', function (e) { e.stopPropagation(); rmAnn(btn.dataset.id); });
        });
    }
    function selectAnn(id) {
        S.selectedAnnId = id; var a = S.annCache.find(function (x) { return x.id === id; }); if (!a) return;
        $('edit-ann-id').value = id; $('edit-label').value = a.label || ''; $('edit-desc').value = a.description || '';
        $('edit-risk').value = (a.risk || 'medium').toLowerCase(); $('edit-cat').value = (a.category || 'suspicious').toLowerCase();
        $('ann-edit-card').classList.remove('d-none'); redraw();
    }
    function rmAnn(id) {
        if (!S.sessionId) return;
        post(U.deleteAnn, { sessionId: S.sessionId, annotationId: id }).then(function () {
            if (S.selectedAnnId === id) { S.selectedAnnId = null; $('ann-edit-card').classList.add('d-none'); } refreshAnns();
        });
    }
    function lkAnn(id) {
        if (!S.sessionId) return;
        post(U.lockAnn, { sessionId: S.sessionId, annotationId: id }).then(function () { refreshAnns(); });
    }
    $('btn-ann-add').addEventListener('click', function () {
        if (!S.sessionId) { alert('Önce analiz başlatın.'); return; }
        if (!S.pendingRect) return;
        submitAnn({ type: S.tool, bounds: S.pendingRect });
        S.pendingRect = null; $('btn-ann-add').disabled = true; $('btn-roi-analyze').disabled = true;
    });
    $('btn-ann-undo').addEventListener('click', function () { if (!S.sessionId) return; post(U.undoAnn, { sessionId: S.sessionId }).then(function () { refreshAnns(); showMsg('Geri alındı.'); }); });
    $('btn-ann-redo').addEventListener('click', function () { if (!S.sessionId) return; post(U.redoAnn, { sessionId: S.sessionId }).then(function () { refreshAnns(); showMsg('İleri alındı.'); }); });
    $('btn-ann-update').addEventListener('click', function () {
        var id = $('edit-ann-id').value; if (!id || !S.sessionId) return;
        post(U.updateAnn, { sessionId: S.sessionId, annotationId: id, label: $('edit-label').value, description: $('edit-desc').value, risk: $('edit-risk').value, category: $('edit-cat').value })
            .then(function () { refreshAnns(); showMsg('Güncellendi.'); });
    });
    $('btn-ann-lock').addEventListener('click', function () { var id = $('edit-ann-id').value; if (id && S.sessionId) lkAnn(id); });
    $('btn-ann-del').addEventListener('click', function () { var id = $('edit-ann-id').value; if (id && S.sessionId) rmAnn(id); });
    $('btn-ann-export').addEventListener('click', function () {
        if (!S.sessionId) { alert('Oturum yok.'); return; }
        window.location = U.exportAnns + '?sessionId=' + encodeURIComponent(S.sessionId);
    });

    /* Analysis Buttons */
    $('btn-analyze').addEventListener('click', function () {
        if (!S.wsData) { alert('Önce bir inceleme yükleyin.'); return; }
        if (!INSP_ID) { alert('İnceleme ID yok.'); return; }
        if (!U.reanalyzeRegion) { alert('ReanalyzeRegion URL tanımlı değil.'); return; }
        showMsg('Tam sayfa analizi çalışıyor…');
        var iw = imgB.naturalWidth || imgA.naturalWidth || 2000, ih = imgB.naturalHeight || imgA.naturalHeight || 2000;
        var csrf = document.querySelector('input[name="__RequestVerificationToken"]');
        var bodyData = 'inspectionId=' + INSP_ID + '&regionId=0&subX=0&subY=0&subW=' + iw + '&subH=' + ih + '&channel=' + encodeURIComponent(S.activeLayer)
            + '&__RequestVerificationToken=' + encodeURIComponent(csrf ? csrf.value : '');
        fetch(U.reanalyzeRegion, {
            method: 'POST',
            headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
            body: bodyData
        }).then(readJsonOrError)
            .then(function (d) { if (!d.success) throw new Error(d.error); renderSimpleAnalysis(d); refreshTimeline(); showMsg('Analiz tamamlandı.'); })
            .catch(function (e) { showErr(e.message); });
    });

    $('btn-roi-analyze').addEventListener('click', function () {
        if (!INSP_ID) { alert('İnceleme ID yok.'); return; }
        if (!S.pendingRect) { alert('Önce canvas üzerinde bir alan çizin.'); return; }
        if (!U.reanalyzeRegion) { alert('ReanalyzeRegion URL tanımlı değil.'); return; }

        var iw = imgB.naturalWidth || imgA.naturalWidth, ih = imgB.naturalHeight || imgA.naturalHeight;
        if (!iw || !ih) { alert('Görsel yüklenmemiş.'); return; }

        var subX = Math.round(S.pendingRect.nx * iw), subY = Math.round(S.pendingRect.ny * ih);
        var subW = Math.round(S.pendingRect.nw * iw), subH = Math.round(S.pendingRect.nh * ih);
        if (subW < 2 || subH < 2) { alert('Lütfen belge görseli üzerinde daha büyük bir alan seçin.'); return; }

        showMsg('Alan analizi çalışıyor… (Ref: auto-align, Sub: ' + subX + ',' + subY + ' ' + subW + 'x' + subH + ')');
        $('roi-result-card').classList.remove('d-none');
        $('roi-panel').innerHTML = '<div class="text-center py-2"><div class="spinner-border spinner-border-sm text-info"></div><p class="text-muted small mt-2">Seçilen Alan Analizi</p><p class="text-info small"><strong>Referans:</strong> Otomatik hizalama<br/><strong>İncelenen:</strong> ' + subX + ', ' + subY + ' (' + subW + '×' + subH + ')</p></div>';

        var csrf = document.querySelector('input[name="__RequestVerificationToken"]');
        var bodyData = 'inspectionId=' + INSP_ID + '&regionId=0&subX=' + subX + '&subY=' + subY + '&subW=' + subW + '&subH=' + subH + '&channel=' + encodeURIComponent(S.activeLayer)
            + '&__RequestVerificationToken=' + encodeURIComponent(csrf ? csrf.value : '');
        fetch(U.reanalyzeRegion, {
            method: 'POST',
            headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
            body: bodyData
        }).then(readJsonOrError)
            .then(function (d) { if (!d.success) throw new Error(d.error); renderRoiResult(d); refreshTimeline(); showMsg('Alan analizi tamamlandı.'); })
            .catch(function (e) { $('roi-panel').innerHTML = '<div class="text-danger small">' + esc(e.message) + '</div>'; showErr(e.message); });
    });

    function renderSimpleAnalysis(d) {
        var sim = d.similarityPercent || 0;
        var bc = d.badgeClass || (sim >= 80 ? 'success' : sim >= 55 ? 'warning' : 'danger');
        $('risk-badge').textContent = sim.toFixed(1) + '%';
        $('risk-badge').className = 'badge bg-' + bc;

        var h = '<div class="risk-score text-center mb-3">' + sim.toFixed(1) + '%</div>'
            + '<div class="d-flex justify-content-between align-items-center mb-2">'
            + '<span class="fw-semibold">Benzerlik Skoru</span>'
            + '<span class="badge bg-warning text-dark fs-6">' + sim.toFixed(1) + '%</span>'
            + '</div>'
            + '<div class="progress mb-2" style="height:10px"><div class="progress-bar" style="width:' + sim + '%"></div></div>'
            + '<div class="alert alert-' + bc + ' py-2 mb-2"><strong>' + esc(d.statusLabel || 'Analiz Tamamlandı') + '</strong></div>';

        if (d.forensicAggregate != null) {
            var fa = d.forensicAggregate;
            var fbc = fa >= 70 ? 'success' : fa >= 45 ? 'warning' : 'danger';
            h += '<div class="d-flex justify-content-between align-items-center mb-2">'
                + '<span class="text-muted">Forensic Skor</span>'
                + '<span class="badge bg-' + fbc + ' fs-6">' + fa.toFixed(1) + '%</span>'
                + '</div>';
        }

        if (d.findings && d.findings.length > 0) {
            h += '<div class="mt-3"><strong class="text-warning">Bulgular:</strong><ul class="mt-2 ps-3">';
            d.findings.forEach(function (f) {
                h += '<li class="mb-1">' + esc(f) + '</li>';
            });
            h += '</ul></div>';
        }

        $('analysis-panel').innerHTML = h;
    }
    function renderRoiResult(d) {
        var sim = d.similarityPercent || 0; 
        var bc = d.badgeClass || (sim >= 80 ? 'success' : sim >= 55 ? 'warning' : 'danger');
        var layerNames = { vis: 'VIS', uv: 'UV', ir: 'IR', watermark: 'Filigran', micro: 'Mikrobaskı' };
        var layerName = layerNames[d.channel] || 'VIS';
        var layerNote = (d.channel === 'watermark' || d.channel === 'micro') ? ' · görsel karşılaştırma' : '';
        $('roi-badge').textContent = sim.toFixed(1) + '%'; 
        $('roi-badge').className = 'badge bg-' + bc;
        
        // ? FIX: Alan analizi sonuçlarını daha iyi göster
        var h = '<div style="border-top: 2px solid #' + (bc === 'success' ? '22c55e' : bc === 'warning' ? 'f59e0b' : 'ef4444') + '; padding-top: 12px;">'
            + '<div class="small text-muted mb-2">Seçili katman: <strong>' + esc(layerName + layerNote) + '</strong></div>'
            + '<div class="d-flex justify-content-between align-items-center mb-3">'
            + '<span class="fw-semibold">Benzerlik Oranı</span>'
            + '<span class="badge bg-' + bc + ' fs-5">' + sim.toFixed(1) + '%</span>'
            + '</div>'
            + '<div class="progress mb-3" style="height:6px"><div class="progress-bar bg-' + bc + '" style="width:' + sim + '%"></div></div>'
            + '<p class="text-muted small mb-2"><strong>' + esc(d.statusLabel || '') + '</strong></p>';
        
        if (d.forensicAggregate != null) { 
            var fa = d.forensicAggregate; 
            var fbc = fa >= 70 ? 'success' : fa >= 45 ? 'warning' : 'danger'; 
            h += '<div class="d-flex justify-content-between align-items-center mb-2">'
                + '<span class="text-muted small">Forensic Skor</span>'
                + '<span class="badge bg-' + fbc + '">' + fa.toFixed(1) + '%</span>'
                + '</div>'; 
        }
        
        if (d.semanticRoiAggregate != null) { 
            var sa = d.semanticRoiAggregate; 
            var sbc = sa >= 70 ? 'success' : sa >= 45 ? 'warning' : 'danger'; 
            h += '<div class="d-flex justify-content-between align-items-center mb-2">'
                + '<span class="text-muted small">Semantik Skor</span>'
                + '<span class="badge bg-' + sbc + '">' + sa.toFixed(1) + '%</span>'
                + '</div>'; 
        }
        
        if (d.refCropBase64 || d.subCropBase64) {
            h += '<div class="roi-crop-grid">';
            if (d.refCropBase64) {
                h += '<div class="roi-crop-card">'
                    + '<div class="roi-crop-title text-success"><span><i class="bi bi-shield-check"></i> Orijinal belge alanı</span><span class="roi-crop-meta">' + esc(fmtCrop(d.refCrop)) + '</span></div>'
                    + '<img src="' + d.refCropBase64 + '" class="roi-crop-thumb" alt="Orijinal belge seçilen alan" data-roi-title="Orijinal belge alanı" />'
                    + '</div>';
            }
            if (d.subCropBase64) {
                h += '<div class="roi-crop-card">'
                    + '<div class="roi-crop-title text-primary"><span><i class="bi bi-question-circle"></i> Şüpheli belge seçilen alan</span><span class="roi-crop-meta">' + esc(fmtCrop(d.subCrop)) + '</span></div>'
                    + '<img src="' + d.subCropBase64 + '" class="roi-crop-thumb" alt="Şüpheli belge seçilen alan" data-roi-title="Şüpheli belge seçilen alan" />'
                    + '</div>';
            }
            h += '</div>';
        }
        
        // ? Teknik detaylar listesi
        if (d.techniques && d.techniques.length > 0) {
            h += '<div class="mt-2"><strong class="text-info small">Teknik Skorlar:</strong><div class="mt-1">';
            d.techniques.forEach(function (t) {
                var tbc = t.badge || 'secondary';
                h += '<div class="d-flex justify-content-between align-items-center small mb-1">'
                    + '<span class="text-muted text-truncate me-2">' + esc(t.title || t.id) + '</span>'
                    + '<span class="badge bg-' + esc(tbc) + '">' + (Number(t.score) || 0).toFixed(1) + '%</span>'
                    + '</div>';
            });
            h += '</div></div>';
        }

        // ? Bulgular listesi
        if (d.findings && d.findings.length > 0) {
            h += '<div class="mt-2"><strong class="text-warning small">Bulgular:</strong><ul class="mt-1 ps-3 mb-0">';
            d.findings.forEach(function (f) { 
                h += '<li class="mb-1 small text-muted"><i class="bi bi-dot text-warning"></i> ' + esc(f) + '</li>'; 
            });
            h += '</ul></div>';
        }
        
        h += '</div>';
        $('roi-panel').innerHTML = h;
        document.querySelectorAll('#roi-panel .roi-crop-thumb').forEach(function (img) {
            img.addEventListener('click', function () {
                openRoiImageModal(img.src, img.getAttribute('data-roi-title'));
            });
        });
    }

    /* Export */
    $('btn-export-json').addEventListener('click', function (e) {
        e.preventDefault();
        if (!S.sessionId) { alert('Önce Analiz çalıştırın.'); return; }
        var data = { sessionId: S.sessionId, inspectionId: INSP_ID, exportedAt: new Date().toISOString(), annotations: S.annCache };
        var blob = new Blob([JSON.stringify(data, null, 2)], { type: 'application/json' });
        var a = document.createElement('a');
        var url = URL.createObjectURL(blob);
        a.href = url;
        a.download = 'forensic-report-insp.json';
        a.click();
        setTimeout(function () { URL.revokeObjectURL(url); }, 100);
        showMsg('JSON raporu indirildi.');
    });
    $('btn-export-jpeg').addEventListener('click', function (e) {
        e.preventDefault();
        var refB64 = S.layerCache.ref[S.activeLayer] || S.layerCache.ref['vis'];
        var subB64 = S.layerCache.sub[S.activeLayer] || S.layerCache.sub['vis'];
        if (!refB64 && !subB64) { alert('Görsel yüklenmemiş.'); return; }
        var oc = document.createElement('canvas');
        var gap = 8;
        function loadImg(b64, cb) { if (!b64) { cb(null); return; } var im = new Image(); im.onload = function () { cb(im); }; im.src = b64; }
        loadImg(refB64, function (refIm) {
            loadImg(subB64, function (subIm) {
                var rw = refIm ? refIm.naturalWidth : 0, rh = refIm ? refIm.naturalHeight : 0;
                var sw = subIm ? subIm.naturalWidth : 0, sh = subIm ? subIm.naturalHeight : 0;
                var totalW = rw + (sw ? gap + sw : 0);
                var totalH = Math.max(rh, sh) + 60;
                oc.width = Math.max(totalW, 400); oc.height = totalH;
                var ctx = oc.getContext('2d');
                ctx.fillStyle = '#0d0f17'; ctx.fillRect(0, 0, oc.width, oc.height);
                ctx.fillStyle = '#93c5fd'; ctx.font = 'bold 14px sans-serif';
                ctx.fillText('Forensic Workstation — İnceleme #' + INSP_ID + '  ' + new Date().toLocaleString('tr-TR'), 10, 22);
                ctx.fillStyle = '#4b5568'; ctx.font = '11px sans-serif';
                ctx.fillText('Katman: ' + S.activeLayer.toUpperCase() + '  |  Oturum: ' + (S.sessionId || '').substring(0, 8), 10, 40);
                var yOff = 52;
                if (refIm) { ctx.drawImage(refIm, 0, yOff, rw, rh); ctx.fillStyle = '#22c55e'; ctx.fillText('ORİJİNAL (REF)', 4, yOff + 14); }
                if (subIm) { ctx.drawImage(subIm, rw + gap, yOff, sw, sh); ctx.fillStyle = '#ef4444'; ctx.fillText('ŞÜPHELİ (SUB)', rw + gap + 4, yOff + 14); }
                S.annCache.forEach(function (a) {
                    if (!a.bounds) return;
                    var col = { high: '#ef4444', medium: '#f59e0b', low: '#22c55e' }[(a.risk || 'medium').toLowerCase()] || '#f59e0b';
                    ctx.strokeStyle = col; ctx.lineWidth = 2; ctx.setLineDash([]);
                    function drawAnnRect(ox, iw, ih) {
                        if (!iw || !ih) return;
                        if (a.bounds && a.bounds.nW > 0 && a.bounds.nH > 0) {
                            var x = a.bounds.nX * iw + ox, y = a.bounds.nY * ih + yOff, w = a.bounds.nW * iw, h = a.bounds.nH * ih;
                            ctx.strokeRect(x, y, w, h);
                            if (a.label) { ctx.fillStyle = col; ctx.fillText(a.label, x + 2, y - 2); }
                            return;
                        }
                        if (a.points && a.points.length) {
                            var pts = a.points.map(function (p) { return { x: (p.x || 0) * iw + ox, y: (p.y || 0) * ih + yOff }; });
                            ctx.beginPath();
                            ctx.moveTo(pts[0].x, pts[0].y);
                            for (var pi = 1; pi < pts.length; pi++) ctx.lineTo(pts[pi].x, pts[pi].y);
                            if (String(a.type || '').toLowerCase() === 'polygon' && pts.length > 2) ctx.closePath();
                            ctx.stroke();
                            if (String(a.type || '').toLowerCase() === 'arrow' && pts.length >= 2) drawArrow(ctx, pts[0].x, pts[0].y, pts[1].x, pts[1].y, col);
                            if (a.label) { ctx.fillStyle = col; ctx.fillText(a.label, pts[0].x + 2, pts[0].y - 2); }
                        }
                    }
                    if (a.layerId === S.activeLayer || a.mirroredToAll) {
                        drawAnnRect(0, rw, rh);
                        drawAnnRect(rw + gap, sw, sh);
                    }
                });
                oc.toBlob(function (blob) {
                    var blobUrl = URL.createObjectURL(blob);
                    var a = document.createElement('a');
                    a.href = blobUrl;
                    a.download = 'forensic-insp' + INSP_ID + '-' + S.activeLayer + '-' + new Date().toISOString().slice(0, 10) + '.jpg';
                    a.click();
                    setTimeout(function () { URL.revokeObjectURL(blobUrl); }, 1000);
                    showMsg('JPEG indirildi.');
                }, 'image/jpeg', 0.92);
            });
        });
    });
    $('btn-export-pdf').addEventListener('click', function (e) {
        e.preventDefault();
        if (!INSP_ID) { alert('İnceleme ID yok.'); return; }
        var refB64 = S.layerCache.ref[S.activeLayer] || S.layerCache.ref['vis'] || '';
        var subB64 = S.layerCache.sub[S.activeLayer] || S.layerCache.sub['vis'] || '';
        var now = new Date().toLocaleString('tr-TR');
        var layer = S.activeLayer.toUpperCase();
        var sesShort = (S.sessionId || '').substring(0, 8);
        var annsHtml = S.annCache.length === 0 ? '<p style="color:#4b5568">Annotation yok.</p>' :
            '<table style="width:100%;border-collapse:collapse;font-size:11px"><thead><tr style="background:#1e2235"><th>Etiket</th><th>Tip</th><th>Risk</th><th>Kategori</th><th>Açıklama</th></tr></thead><tbody>' +
            S.annCache.map(function (a) {
                var rc = { high: '#ef4444', medium: '#f59e0b', low: '#22c55e' }[(a.risk || 'medium').toLowerCase()] || '#f59e0b';
                return '<tr style="border-bottom:1px solid #252840">'
                    + '<td style="padding:3px 6px;color:' + rc + '">' + esc(a.label || '') + '</td>'
                    + '<td style="padding:3px 6px;color:#94a3b8">' + esc(a.type || '') + '</td>'
                    + '<td style="padding:3px 6px;color:' + rc + '">' + esc(a.risk || '') + '</td>'
                    + '<td style="padding:3px 6px;color:#94a3b8">' + esc(a.category || '') + '</td>'
                    + '<td style="padding:3px 6px;color:#64748b;font-size:10px">' + esc(a.description || '') + '</td>'
                    + '</tr>';
            }).join('') + '</tbody></table>';
        var analysisHtml = $('analysis-panel').innerHTML || '<p style="color:#4b5568">Analiz yok.</p>';
        var roiHtml = $('roi-panel') ? $('roi-panel').innerHTML : '';
        var html = '<!DOCTYPE html><html><head><meta charset="utf-8"/><title>Forensic Rapor — İnceleme #' + INSP_ID + '</title><style>body{background:#0d0f17;color:#e2e8f0;font-family:Arial,sans-serif;margin:0;padding:20px}h1{color:#93c5fd;border-bottom:1px solid #252840}h2{color:#64748b;font-size:13px}.meta{color:#4b5568;font-size:11px}.panel-row{display:flex;gap:12px;margin-bottom:16px}.panel-box{flex:1;background:#181b29;border:1px solid #252840;border-radius:4px;padding:8px}.panel-box img{width:100%}.lbl-ref{color:#22c55e}.lbl-sub{color:#ef4444}table{width:100%;border-collapse:collapse;font-size:11px}th{background:#1e2235;color:#93c5fd}.analysis{background:#181b29;border:1px solid #252840;border-radius:4px;padding:8px}@media print{body{background:#fff;color:#000}h1,h2,th{color:#000!important}.panel-box,.analysis{background:#fff!important;border-color:#ccc!important}}</style></head><body>'
            + '<h1>Forensic Workstation Raporu</h1><div class="meta">İnceleme ID: <strong>#' + INSP_ID + '</strong> &nbsp;|&nbsp; Katman: <strong>' + layer + '</strong> &nbsp;|&nbsp; Oturum: <strong>' + sesShort + '…' + '</strong> &nbsp;|&nbsp; Tarih: <strong>' + now + '</strong></div>'
            + '<div class="panel-row">';
        if (refB64) html += '<div class="panel-box"><div class="lbl-ref">ORİJİNAL (Referans)</div><img src="' + refB64 + '"/></div>';
        if (subB64) html += '<div class="panel-box"><div class="lbl-sub">ŞÜPHELİ Belge</div><img src="' + subB64 + '"/></div>';
        html += '</div><h2>Analiz Sonucu</h2><div class="analysis">' + analysisHtml + '</div>';
        if (roiHtml) html += '<h2>Alan Analizi (ROI)</h2><div class="analysis">' + roiHtml + '</div>';
        html += '<h2>Annotation Listesi (' + S.annCache.length + ')</h2>' + annsHtml
            + '<script>window.onload=function(){window.print();};<\/script></body></html>';
        var win = window.open('', '_blank', 'width=1100,height=800');
        win.document.write(html); win.document.close(); showMsg('PDF önizleme açıldı — Ctrl+P ile kaydedin.');
    });

    /* Forensics Button */
    $('btn-forensics').addEventListener('click', function () {
        if (!INSP_ID) { alert('İnceleme bulunamadı.'); return; }
        showMsg('Karşılaştırmalı forensic analizi çalışıyor…');
        $('forensic-panel').innerHTML = '<div class="text-center py-2"><div class="spinner-border spinner-border-sm text-warning"></div></div>';
        fetch(U.forensics + '?inspectionId=' + INSP_ID)
            .then(function (r) {
                if (!r.ok) throw new Error('Forensics sayfası alınamadı (' + r.status + ')');
                $('forensic-panel').innerHTML = '<div class="text-info small p-2"><i class="bi bi-info-circle me-1"></i>Detaylı forensic analiz için <a href="' + U.forensics + '?inspectionId=' + INSP_ID + '" class="text-warning" target="_blank">Forensics sayfasını açın</a>.</div>';
                showMsg('Forensics tamamlandı.');
            }).catch(function (e) { showErr(e.message); });
    });

    /* Timeline */
    function refreshTimeline() {
        if (!S.sessionId) return;
        fetch(U.timeline + '?sessionId=' + encodeURIComponent(S.sessionId) + '&limit=30')
            .then(function (r) { if (!r.ok) return { events: [] }; return r.json(); })
            .then(function (d) {
                var items = d.events || [];
                if (!items.length) { $('timeline-list').innerHTML = '<p class="text-muted small p-2 mb-0">Henüz kayıt yok.</p>'; return; }
                $('timeline-list').innerHTML = items.map(function (ev) {
                    var t = ev.timestamp ? new Date(ev.timestamp).toLocaleTimeString('tr-TR') : '';
                    var u = ev.userSicil ? '<span class="badge bg-secondary me-1">' + esc(ev.userSicil) + '</span>' : '';
                    return '<div class="tl-item"><span class="tl-dot"></span><span class="text-muted me-1">' + t + '</span>' + u + '<span>' + esc(ev.eventType) + ' — ' + esc(ev.details || '') + '</span></div>';
                }).join('');
            }).catch(function () { });
    }

    /* Data Loading */
    function loadWorkstationData(inspId) {
        if (!inspId) { showErr('İnceleme ID bulunamadı.'); return; }
        showMsg('Veriler yükleniyor…');
        fetch(U.getWsData + '?inspectionId=' + inspId)
            .then(function (r) { if (!r.ok) throw new Error('Sunucu hatası: ' + r.status); return r.json(); })
            .then(function (d) {
                if (!d.success) throw new Error(d.error || 'Veri alınamadı.');
                S.wsData = d;
                S.sessionId = d.sessionId;
                $('st-session').textContent = 'Oturum: ' + (d.sessionId ? d.sessionId.substring(0, 8) + '…' : '–');
                if ($('tb-refdoc-name')) $('tb-refdoc-name').textContent = d.refDocName + ' (' + d.inspectedAt + ')';
                // Isı haritası yalnızca gerçek analiz noktaları varsa çizilir.
                // Rastgele nokta üretmek inceleme bulgusu izlenimi verebilir.
                if (!Array.isArray(S.heatmapData)) S.heatmapData = [];
                loadLayerImages(S.activeLayer);
            })
            .catch(function (e) { showErr(e.message); });
    }
    function loadLayerImages(layerId) {
        if (S.currentAbort) {
            S.currentAbort.abort();
        }
        S.currentAbort = new AbortController();
        if (!S.wsData) return;
        var refUrl = S.wsData.reference[layerId];
        var subUrl = S.wsData.suspect[layerId];
        S.activeLayer = layerId;
        showLoading(true);
        function fetchImg(url, side) {
            if (!url) return Promise.resolve(null);
            if (S.layerCache[side][layerId]) return Promise.resolve(S.layerCache[side][layerId]);
            return fetch(
                U.getWsImage + '?imagePath=' + encodeURIComponent(url),
                { signal: S.currentAbort.signal }
            )
                .then(function (r) { if (!r.ok) throw new Error(side.toUpperCase() + ' görsel: ' + r.status); return r.json(); })
                .then(function (d) { if (!d.success) throw new Error(d.error); S.layerCache[side][layerId] = d.base64; return d.base64; });
        }
        Promise.all([fetchImg(refUrl, 'ref'), fetchImg(subUrl, 'sub')])
            .then(function (res) {
                showLoading(false);
                var pendingLoads = 0;
                var fitAfterImagesLoad = function () {
                    pendingLoads--;
                    if (pendingLoads > 0) return;
                    VP.fit();
                    if (imgA.src) mmImg.src = imgA.src;
                    redraw();
                };
                if (res[0]) { pendingLoads++; imgA.onload = fitAfterImagesLoad; imgA.src = res[0]; }
                else { var ea = $('error-a'); if (ea) { ea.textContent = layerId.toUpperCase() + ' katmanı referans belgede yok.'; ea.classList.remove('d-none'); } }
                if (res[1]) { pendingLoads++; imgB.onload = fitAfterImagesLoad; imgB.src = res[1]; }
                else { var eb = $('error-b'); if (eb) { eb.textContent = layerId.toUpperCase() + ' katmanı şüpheli belgede yok.'; eb.classList.remove('d-none'); } }
                if (pendingLoads === 0) redraw();
                showMsg(layerId.toUpperCase() + ' katmanı yüklendi.');
                if (S.sessionId) { refreshAnns(); refreshTimeline(); }
            })
            .catch(function (e) {
                if (e.name === 'AbortError') return;
                showLoading(false);
                showErr(e.message);
            });
    }
    function showLoading(on) {
        [$('loading-a'), $('loading-b')].forEach(function (el) { if (el) el.classList[on ? 'remove' : 'add']('d-none'); });
        if (!on) { [$('error-a'), $('error-b')].forEach(function (el) { if (el) el.classList.add('d-none'); }); }
    }

    // ? FIX: Seçimi normalized koordinatlarda sakla (her iki panelde sync olsun)
    function syncDrawRect() {
        if (S.drawDrag.on && S.tool === 'rectangle') {
            var iw = imgA.naturalWidth || 1, ih = imgA.naturalHeight || 1;
            
            // Canvas space'den normalized space'e çevir (0-1 range)
            var sx = S.drawDrag.sx, sy = S.drawDrag.sy;
            var ex = S.drawDrag.ex || sx, ey = S.drawDrag.ey || sy;
            
            var x = Math.min(sx, ex), y = Math.min(sy, ey);
            var w = Math.abs(ex - sx), h = Math.abs(ey - sy);
            
            // ? Normalized koordinatlar
            var nx = (x / iw);
            var ny = (y / ih);
            var nw = (w / iw);
            var nh = (h / ih);
            
            // ? Her iki panelde aynı alanı göster
            drawSyncRect(annA, imgA, wrapA, nx, ny, nw, nh);
            drawSyncRect(annB, imgB, wrapB, nx, ny, nw, nh);
        }
    }
    
    function drawSyncRect(canvas, img, wrap, nx, ny, nw, nh) {
        var ctx = canvas.getContext('2d');
        var iw = img.naturalWidth, ih = img.naturalHeight;
        
        // Normalized ? Screen (transform'lu) koordinatlar
        var rc = VP.norm2sFor(img, wrap, nx, ny, nw, nh, iw, ih);
        
        ctx.strokeStyle = '#f59e0b';
        ctx.fillStyle = 'rgba(245,158,11,0.15)';
        ctx.lineWidth = 2;
        ctx.setLineDash([5, 3]);
        
        ctx.fillRect(rc.x, rc.y, rc.w, rc.h);
        ctx.strokeRect(rc.x, rc.y, rc.w, rc.h);
        ctx.setLineDash([]);
    }

    /* Keyboard Shortcuts */
    document.addEventListener('keydown', function (e) {
        var tag = e.target.tagName; if (tag === 'INPUT' || tag === 'TEXTAREA' || tag === 'SELECT') return;
        if (e.key === '+' || e.key === '=') { applyZoom(1.2); return; }
        if (e.key === '-') { applyZoom(0.83); return; }
        if (e.key === 'f' || e.key === 'F') { fitAll(); return; }
        if (e.key === 'a' || e.key === 'A') { $('btn-analyze').click(); return; }
        if (e.key === 'l' || e.key === 'L') { $('btn-sync-lock').click(); return; }
        if (e.key === 'd' || e.key === 'D') { var mb = document.querySelector('[data-mode="diff"]'); if (mb) mb.click(); return; }
        if (e.key === 'n' || e.key === 'N') { var mb = document.querySelector('[data-mode="normal"]'); if (mb) mb.click(); return; }
        var tools = { r: 'rectangle', p: 'polygon', w: 'arrow', h: 'freehand' }; // text/highlight KALDIRILDI
        if (tools[e.key.toLowerCase()]) { var btn = document.querySelector('[data-tool="' + tools[e.key.toLowerCase()] + '"]'); if (btn) btn.click(); return; }
        if ((e.ctrlKey || e.metaKey) && (e.key === 'z' || e.key === 'Z')) { e.preventDefault(); $('btn-ann-undo').click(); return; }
        if ((e.ctrlKey || e.metaKey) && (e.key === 'y' || e.key === 'Y')) { e.preventDefault(); $('btn-ann-redo').click(); return; }
        if (e.key === 'Delete' && S.selectedAnnId) rmAnn(S.selectedAnnId);
        if (e.key === 'Escape') {
            S.pendingRect = null;
            S.polyPts = [];
            S.freePts = [];
            S.arrowSt = null;
            S.drawing = false;
            S.activeCanvas = null;
            S.selectedAnnId = null; $('ann-edit-card').classList.add('d-none');
            $('btn-ann-add').disabled = true; $('btn-roi-analyze').disabled = true; redraw();
        }
    });

    redraw();
    if (INSP_ID) loadWorkstationData(INSP_ID);
    else showErr('İnceleme ID bulunamadı. URL parametresi eksik.');
})();
