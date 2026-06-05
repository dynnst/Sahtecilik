// Region Selection & Reanalysis Module
(function () {
    'use strict';

    var activeSelectId = null;
    var svg = document.getElementById('submittedOverlay');
    var imgEl = document.getElementById('submittedImage');
    var dragRect = null;
    var startPt = null;

    var compareContainer = document.querySelector('[data-inspection-id]');
    if (!compareContainer || !svg || !imgEl) return;

    var INSPECTION_ID = compareContainer.getAttribute('data-inspection-id');
    var REANALYZE_URL = compareContainer.getAttribute('data-reanalyze-url');

    var regionsDataEl = document.getElementById('regionsData');
    if (!regionsDataEl) return;

    var parsed = JSON.parse(regionsDataEl.textContent || '{}');
    var regions = parsed.regions || parsed;
    var refWidth = parsed.refWidth || 0;
    var refHeight = parsed.refHeight || 0;

    var refImgForHighlight = document.getElementById('refImage');
    var refOverlaySvg = document.getElementById('refOverlay');

    function getToken() {
        var t = document.querySelector('input[name="__RequestVerificationToken"]');
        return t ? t.value : '';
    }

    function getLayout(imgEl) {
        var r = imgEl.getBoundingClientRect();
        var natW = imgEl.naturalWidth || 1;
        var natH = imgEl.naturalHeight || 1;
        var conW = r.width;
        var conH = r.height;
        var s = Math.min(conW / natW, conH / natH);
        return {
            offX: (conW - natW * s) / 2,
            offY: (conH - natH * s) / 2,
            s: s
        };
    }

    function toImageCoords(clientX, clientY) {
        var L = getLayout(imgEl);
        var natW = imgEl.naturalWidth || 1;
        var natH = imgEl.naturalHeight || 1;
        return {
            x: Math.max(0, Math.min(natW, Math.round((clientX - L.offX - imgEl.getBoundingClientRect().left) / L.s))),
            y: Math.max(0, Math.min(natH, Math.round((clientY - L.offY - imgEl.getBoundingClientRect().top) / L.s)))
        };
    }

    function highlightRefRegion(regionId) {
        clearRefHighlight();
        if (!refImgForHighlight || !refOverlaySvg) return;
        var rid = parseInt(regionId, 10);
        var reg = regions.find(function (r) { return r.id === rid; });
        if (!reg) return;
        var L = getLayout(refImgForHighlight);
        var rx = L.offX + reg.x * L.s;
        var ry = L.offY + reg.y * L.s;
        var rw = reg.w * L.s;
        var rh = reg.h * L.s;
        var hi = document.createElementNS('http://www.w3.org/2000/svg', 'rect');
        hi.setAttribute('x', rx);
        hi.setAttribute('y', ry);
        hi.setAttribute('width', rw);
        hi.setAttribute('height', rh);
        hi.setAttribute('fill', 'rgba(250,204,21,0.22)');
        hi.setAttribute('stroke', '#facc15');
        hi.setAttribute('stroke-width', '3');
        hi.setAttribute('id', 'ref-region-highlight');
        refOverlaySvg.appendChild(hi);
    }

    function clearRefHighlight() {
        var old = document.getElementById('ref-region-highlight');
        if (old && old.parentNode) old.parentNode.removeChild(old);
    }

    function clearAnalysisHighlights() {
        ['ref-analysis-highlight', 'sub-analysis-highlight'].forEach(function (id) {
            var old = document.getElementById(id);
            if (old && old.parentNode) old.parentNode.removeChild(old);
        });
    }

    function drawImageHighlight(targetImg, targetSvg, rect, id, color) {
        if (!targetImg || !targetSvg || !rect) return;
        var L = getLayout(targetImg);
        var hi = document.createElementNS('http://www.w3.org/2000/svg', 'rect');
        hi.setAttribute('x', L.offX + rect.x * L.s);
        hi.setAttribute('y', L.offY + rect.y * L.s);
        hi.setAttribute('width', rect.w * L.s);
        hi.setAttribute('height', rect.h * L.s);
        hi.setAttribute('fill', color === 'sub' ? 'rgba(14,165,233,0.18)' : 'rgba(250,204,21,0.18)');
        hi.setAttribute('stroke', color === 'sub' ? '#0ea5e9' : '#facc15');
        hi.setAttribute('stroke-width', '3');
        hi.setAttribute('stroke-dasharray', '6,3');
        hi.setAttribute('id', id);
        targetSvg.appendChild(hi);
    }

    function showAnalysisHighlights(res) {
        clearAnalysisHighlights();
        drawImageHighlight(refImgForHighlight, refOverlaySvg, res.refCrop, 'ref-analysis-highlight', 'ref');
        drawImageHighlight(imgEl, svg, res.subCrop, 'sub-analysis-highlight', 'sub');
    }

    function cancelSelection() {
        activeSelectId = null;
        svg.style.pointerEvents = 'none';
        svg.style.cursor = 'default';
        if (dragRect && dragRect.parentNode) dragRect.parentNode.removeChild(dragRect);
        dragRect = null;
        startPt = null;
        document.querySelectorAll('.select-region').forEach(function (btn) {
            btn.classList.remove('btn-primary');
            btn.classList.add('btn-outline-primary');
            btn.textContent = 'Bölgeyi İncelenen Görselde Seç';
        });
        clearRefHighlight();
    }

    function renderForensicPanel(regionId, res) {
        var panel = document.querySelector('.region-forensic-panel[data-region-id="' + regionId + '"]');
        if (!panel) return;
        panel.style.display = 'block';
        panel.innerHTML = '';

        var hdr = document.createElement('div');
        hdr.className = 'small mb-2';
        hdr.innerHTML = '<strong>Bölge analizi</strong> ' +
            (res.channel ? '<span class="badge bg-secondary">' + res.channel.toUpperCase() + '</span> ' : '') +
            '<span class="badge bg-' + (res.badgeClass || 'secondary') + '">' +
            (res.similarityPercent != null ? res.similarityPercent + '%' : '—') + ' ' + (res.statusLabel || '') + '</span>';
        panel.appendChild(hdr);

        var techs = res.techniques || [];
        if (techs.length) {
            var table = document.createElement('table');
            table.className = 'table table-sm table-bordered mb-0';
            table.innerHTML = '<thead class="table-light"><tr><th>Teknik</th><th style="width:70px">Skor</th></tr></thead>';
            var tbody = document.createElement('tbody');
            techs.forEach(function (t) {
                var tr = document.createElement('tr');
                tr.innerHTML = '<td class="small">' + (t.title || '') +
                    (t.findings && t.findings.length ? '<div class="text-muted" style="font-size:10px">' + t.findings[0] + '</div>' : '') +
                    '</td><td><span class="badge bg-' + (t.badge || 'secondary') + '">' + (t.score != null ? t.score.toFixed(1) : '—') + '%</span></td>';
                tbody.appendChild(tr);
            });
            table.appendChild(tbody);
            panel.appendChild(table);
        }

        if (res.cropError) {
            var err = document.createElement('div');
            err.className = 'small text-danger mt-2';
            err.textContent = 'Kırpma: ' + res.cropError;
            panel.appendChild(err);
        }
    }

    function updateRegionUi(regionId, res, nx, ny, nw, nh) {
        var badgeEl = document.querySelector('.region-similarity-badge[data-region-id="' + regionId + '"]');
        if (badgeEl && res.similarityPercent != null) {
            badgeEl.textContent = Number(res.similarityPercent).toFixed(1) + '%';
            badgeEl.className = 'badge bg-' + (res.badgeClass || 'secondary') +
                (res.badgeClass === 'warning' ? ' text-dark region-similarity-badge' : ' region-similarity-badge');
        }

        var prog = document.querySelector('#region-progress-' + regionId);
        if (!prog && res.similarityPercent != null) {
            var cardBody = document.querySelector('.select-region[data-region-id="' + regionId + '"]');
            if (cardBody) cardBody = cardBody.closest('.card-body');
            if (cardBody) {
                prog = document.createElement('div');
                prog.id = 'region-progress-' + regionId;
                prog.className = 'progress mt-1';
                prog.style.height = '5px';
                prog.innerHTML = '<div class="progress-bar"></div>';
                cardBody.appendChild(prog);
            }
        }
        var progBar = document.querySelector('#region-progress-' + regionId + ' .progress-bar');
        if (progBar && res.similarityPercent != null) {
            progBar.style.width = Math.max(0, Math.min(100, res.similarityPercent)) + '%';
            progBar.className = 'progress-bar bg-' + (res.badgeClass || 'secondary');
        }

        var selectBtn = document.querySelector('.select-region[data-region-id="' + regionId + '"]');
        var cardBody = selectBtn ? selectBtn.closest('.card-body') : null;
        if (cardBody) {
            var ul = cardBody.querySelector('ul.list-unstyled');
            if (!ul) {
                ul = document.createElement('ul');
                ul.className = 'list-unstyled mt-2 mb-0';
                cardBody.insertBefore(ul, cardBody.querySelector('.region-forensic-panel'));
            }
            ul.innerHTML = '';
            (res.findings || []).forEach(function (f) {
                var li = document.createElement('li');
                li.className = 'small text-muted';
                var icon = res.badgeClass === 'success' ? 'bi-check-circle text-success'
                    : res.badgeClass === 'warning' ? 'bi-exclamation-circle text-warning'
                        : 'bi-x-circle text-danger';
                li.innerHTML = '<i class="bi ' + icon + '"></i> ' + f;
                ul.appendChild(li);
            });
        }

        renderForensicPanel(regionId, res);
        showAnalysisHighlights(res);

        var canvas = document.getElementById('sub-crop-canvas-' + regionId);
        var placeholder = document.getElementById('sub-crop-placeholder-' + regionId);
        var existingImg = document.getElementById('sub-crop-img-' + regionId);
        var refImg = document.querySelector('.ref-crop-img[data-region-id="' + regionId + '"]');
        var refCanvas = document.querySelector('.ref-crop-canvas[data-region-id="' + regionId + '"]');

        if (placeholder) placeholder.style.display = 'none';
        if (existingImg) existingImg.style.display = 'none';

        if (res.subCropBase64) {
            if (canvas) {
                var imgObj = new Image();
                imgObj.onload = function () {
                    canvas.width = Math.min(imgObj.naturalWidth, 200);
                    canvas.height = Math.min(imgObj.naturalHeight, 120);
                    canvas.style.display = 'block';
                    canvas.getContext('2d').drawImage(imgObj, 0, 0, canvas.width, canvas.height);
                };
                imgObj.src = res.subCropBase64;
            }
        } else if (canvas && imgEl.naturalWidth > 0) {
            canvas.width = Math.min(nw, 200);
            canvas.height = Math.min(nh, 120);
            canvas.style.display = 'block';
            canvas.getContext('2d').drawImage(imgEl, nx, ny, nw, nh, 0, 0, canvas.width, canvas.height);
        }

        if (res.refCropBase64) {
            if (refImg) {
                refImg.src = res.refCropBase64;
                refImg.style.display = 'block';
            } else if (refCanvas) {
                var refObj = new Image();
                refObj.onload = function () {
                    refCanvas.width = Math.min(refObj.naturalWidth, 200);
                    refCanvas.height = Math.min(refObj.naturalHeight, 120);
                    refCanvas.style.display = 'block';
                    refCanvas.getContext('2d').drawImage(refObj, 0, 0, refCanvas.width, refCanvas.height);
                };
                refObj.src = res.refCropBase64;
            }
        }

        var matchNote = existingImg ? existingImg.nextElementSibling : null;
        if (matchNote && matchNote.textContent) {
            matchNote.innerHTML = '<small class="text-muted" style="font-size:10px;">Manuel seçim → referans kayıtlı bölge</small>';
        }

        var mapped = document.querySelector('.mapped-indicator[data-region-id="' + regionId + '"]');
        if (mapped) {
            mapped.style.display = 'inline';
            mapped.textContent = 'Referans karşılığı gösterildi';
        }
    }

    document.querySelectorAll('.select-region').forEach(function (btn) {
        btn.addEventListener('click', function () {
            if (activeSelectId) {
                cancelSelection();
                return;
            }
            if (!imgEl.complete || !imgEl.naturalWidth) {
                alert('İncelenen görsel henüz yüklenmedi. Lütfen bekleyin.');
                return;
            }
            var ch = window.currentSelectedChannel || 'vis';
            var subUrl = imgEl.getAttribute('data-' + ch);
            if (!subUrl) {
                alert('Bu kanal için incelenen görsel yok. Başka bir kanal seçin veya görsel yükleyin.');
                return;
            }

            activeSelectId = this.getAttribute('data-region-id');
            svg.style.pointerEvents = 'auto';
            svg.style.cursor = 'crosshair';
            btn.classList.add('btn-primary');
            btn.classList.remove('btn-outline-primary');
            btn.textContent = 'Seçimi iptal (Esc) — sürükleyin';
            highlightRefRegion(activeSelectId);
        });
    });

    document.addEventListener('keydown', function (e) {
        if (e.key === 'Escape' && activeSelectId) cancelSelection();
    });

    svg.addEventListener('mousedown', function (e) {
        if (!activeSelectId) return;
        e.preventDefault();
        startPt = { x: e.clientX, y: e.clientY };
        if (dragRect && dragRect.parentNode) dragRect.parentNode.removeChild(dragRect);
        dragRect = document.createElementNS('http://www.w3.org/2000/svg', 'rect');
        dragRect.setAttribute('stroke', '#facc15');
        dragRect.setAttribute('stroke-width', '2');
        dragRect.setAttribute('fill', 'rgba(250,204,21,0.15)');
        dragRect.setAttribute('stroke-dasharray', '5,3');
        svg.appendChild(dragRect);
    });

    svg.addEventListener('mousemove', function (e) {
        if (!dragRect || !startPt) return;
        var svgR = svg.getBoundingClientRect();
        var x = Math.min(e.clientX, startPt.x) - svgR.left;
        var y = Math.min(e.clientY, startPt.y) - svgR.top;
        dragRect.setAttribute('x', x);
        dragRect.setAttribute('y', y);
        dragRect.setAttribute('width', Math.abs(e.clientX - startPt.x));
        dragRect.setAttribute('height', Math.abs(e.clientY - startPt.y));
    });

    svg.addEventListener('mouseup', function (e) {
        if (!dragRect || !startPt || !activeSelectId) return;

        var p1 = toImageCoords(startPt.x, startPt.y);
        var p2 = toImageCoords(e.clientX, e.clientY);
        var nx = Math.min(p1.x, p2.x);
        var ny = Math.min(p1.y, p2.y);
        var nw = Math.max(8, Math.abs(p2.x - p1.x));
        var nh = Math.max(8, Math.abs(p2.y - p1.y));

        var regionId = activeSelectId;
        cancelSelection();

        var xhr = new XMLHttpRequest();
        xhr.open('POST', REANALYZE_URL, true);
        xhr.setRequestHeader('Content-Type', 'application/x-www-form-urlencoded');
        xhr.onload = function () {
            if (xhr.status !== 200) {
                alert('Sunucu hatası: ' + xhr.status);
                return;
            }
            var res;
            try {
                res = JSON.parse(xhr.responseText);
            } catch (ex) {
                alert('Yanıt okunamadı.');
                return;
            }
            if (!res.success) {
                alert('Analiz hatası: ' + (res.error || '?'));
                return;
            }
            updateRegionUi(regionId, res, nx, ny, nw, nh);
        };
        xhr.onerror = function () {
            alert('Ağ hatası.');
        };
        xhr.send(
            '__RequestVerificationToken=' + encodeURIComponent(getToken()) +
            '&inspectionId=' + encodeURIComponent(INSPECTION_ID) +
            '&regionId=' + encodeURIComponent(regionId) +
            '&subX=' + encodeURIComponent(nx) +
            '&subY=' + encodeURIComponent(ny) +
            '&subW=' + encodeURIComponent(nw) +
            '&subH=' + encodeURIComponent(nh) +
            '&channel=' + encodeURIComponent(window.currentSelectedChannel || 'vis')
        );
    });

    console.log('Region selection module initialized');
})();
