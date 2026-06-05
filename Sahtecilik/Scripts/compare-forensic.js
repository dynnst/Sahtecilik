// Forensic Overlay Module
(function () {
    'use strict';

    // Get forensic data from page
    var forensicDataScript = document.querySelector('script[data-forensic-data]');
    if (!forensicDataScript) return;

    var foData = JSON.parse(forensicDataScript.textContent || 'null');
    if (!foData) return;

    var overlayOn = false;
    var btnFo = document.getElementById('btn-forensic-overlay');
    if (!btnFo) return;

    var STROKE = {
        success: '#22c55e',
        warning: '#eab308',
        danger: '#ef4444'
    };
    var FILL = {
        success: 'rgba(34,197,94,0.12)',
        warning: 'rgba(234,179,8,0.18)',
        danger: 'rgba(239,68,68,0.2)'
    };

    var regionsDataEl = document.getElementById('regionsData');
    var regions = regionsDataEl ? JSON.parse(regionsDataEl.textContent || '[]') : [];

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

    function regionSpec(title) {
        var t = (title || '').toLowerCase();
        if (t.indexOf('portre kenar') >= 0 || t.indexOf('yùz ùevresi') >= 0 ||
            t.indexOf('portre ùevresi') >= 0 || t.indexOf('foto') >= 0 ||
            t.indexOf('lif / kes') >= 0)
            return { type: 'region', regionType: 'Photo' };
        if (t.indexOf('numara') >= 0)
            return { type: 'region', regionType: 'PassportNumber' };
        if (t.indexOf('doùum') >= 0)
            return { type: 'region', regionType: 'BirthDate' };
        if (t.indexOf('son kullanma') >= 0)
            return { type: 'region', regionType: 'ExpiryDate' };
        if (t.indexOf('laminasyon') >= 0 || t.indexOf('ùst ùerit') >= 0)
            return { type: 'lamination' };
        if (t.indexOf('arka plan') >= 0)
            return { type: 'background' };
        return { type: 'whole' };
    }

    function coordsFromSpec(spec, imgEl) {
        var natW = imgEl.naturalWidth || 1, natH = imgEl.naturalHeight || 1;
        if (spec.type === 'whole') return [{ x: 0, y: 0, w: natW, h: natH }];
        if (spec.type === 'lamination') {
            var sh = Math.round(natH * 0.11);
            return [
                { x: 0, y: 0, w: natW, h: sh },
                { x: 0, y: natH - sh, w: natW, h: sh }
            ];
        }
        if (spec.type === 'background') {
            var mx = Math.round(natW * 0.08), my = Math.round(natH * 0.08);
            return [{ x: mx, y: my, w: natW - 2 * mx, h: natH - 2 * my }];
        }
        if (spec.type === 'region') {
            var found = regions.find(function (r) { return r.type === spec.regionType; });
            if (found) return [{ x: found.x, y: found.y, w: found.w, h: found.h }];
        }
        return [{ x: 0, y: 0, w: natW, h: natH }];
    }

    function svgNS(tag) {
        return document.createElementNS('http://www.w3.org/2000/svg', tag);
    }

    function drawOn(imgEl, foSvg) {
        foSvg.innerHTML = '';
        if (!overlayOn) return;

        var L = getLayout(imgEl);
        var allTech = (foData.techniques || [])
            .concat(foData.semantic || [])
            .concat(foData.priority || []);
        var problems = allTech.filter(function (t) {
            return t.badge === 'danger' || t.badge === 'warning';
        });
        var drawnKeys = {};
        var wholeList = [];

        problems.forEach(function (tech) {
            var spec = regionSpec(tech.title);
            if (spec.type === 'whole') {
                wholeList.push(tech);
                return;
            }

            var coordsList = coordsFromSpec(spec, imgEl);
            var dk = spec.type + (spec.regionType || '') + tech.badge;

            coordsList.forEach(function (c) {
                var rx = L.offX + c.x * L.s, ry = L.offY + c.y * L.s;
                var rw = c.w * L.s, rh = c.h * L.s;

                if (!drawnKeys[dk]) {
                    drawnKeys[dk] = true;
                    var rect = svgNS('rect');
                    rect.setAttribute('x', rx);
                    rect.setAttribute('y', ry);
                    rect.setAttribute('width', rw);
                    rect.setAttribute('height', rh);
                    rect.setAttribute('fill', FILL[tech.badge]);
                    rect.setAttribute('stroke', STROKE[tech.badge]);
                    rect.setAttribute('stroke-width', tech.badge === 'danger' ? '2.5' : '2');
                    rect.setAttribute('stroke-dasharray', tech.badge === 'warning' ? '6,3' : '0');
                    foSvg.appendChild(rect);
                }

                // Score pill
                var scoreStr = tech.score.toFixed(0) + '%';
                var pillX = rx + 4, pillY = ry + rh - 20;
                if (pillY < ry + 4) pillY = ry + 4;
                var pillW = scoreStr.length * 7 + 6;

                var g = svgNS('g');
                var pr = svgNS('rect');
                pr.setAttribute('x', pillX - 2);
                pr.setAttribute('y', pillY - 12);
                pr.setAttribute('width', pillW);
                pr.setAttribute('height', 14);
                pr.setAttribute('rx', '3');
                pr.setAttribute('ry', '3');
                pr.setAttribute('fill', STROKE[tech.badge]);
                pr.setAttribute('opacity', '0.88');
                g.appendChild(pr);

                var pt = svgNS('text');
                pt.setAttribute('x', pillX + 1);
                pt.setAttribute('y', pillY);
                pt.setAttribute('fill', 'white');
                pt.setAttribute('font-size', '10');
                pt.setAttribute('font-weight', 'bold');
                pt.setAttribute('font-family', 'sans-serif');
                pt.textContent = scoreStr;
                g.appendChild(pt);
                foSvg.appendChild(g);
            });
        });

        // Whole-image problems
        if (wholeList.length > 0) {
            var imgW = (imgEl.naturalWidth || 1) * L.s;
            var panelX = L.offX + imgW - 94;
            var panelY = L.offY + 6;
            wholeList.forEach(function (tech, idx) {
                var py = panelY + idx * 19;
                var bg = svgNS('rect');
                bg.setAttribute('x', panelX);
                bg.setAttribute('y', py);
                bg.setAttribute('width', 90);
                bg.setAttribute('height', 16);
                bg.setAttribute('rx', '4');
                bg.setAttribute('ry', '4');
                bg.setAttribute('fill', STROKE[tech.badge]);
                bg.setAttribute('opacity', '0.82');
                foSvg.appendChild(bg);

                var shortTitle = (tech.title || '').split('(')[0].split('/')[0].trim();
                if (shortTitle.length > 14) shortTitle = shortTitle.substring(0, 13) + 'ù';
                var lt = svgNS('text');
                lt.setAttribute('x', panelX + 3);
                lt.setAttribute('y', py + 11);
                lt.setAttribute('fill', 'white');
                lt.setAttribute('font-size', '9');
                lt.setAttribute('font-family', 'sans-serif');
                lt.textContent = tech.score.toFixed(0) + '% ' + shortTitle;
                foSvg.appendChild(lt);
            });
        }
    }

    function refreshFo() {
        var ri = document.getElementById('refImage'), si = document.getElementById('submittedImage');
        var rf = document.getElementById('refForensicOverlay'), sf = document.getElementById('submittedForensicOverlay');
        if (ri && rf) drawOn(ri, rf);
        if (si && sf) drawOn(si, sf);
    }

    btnFo.addEventListener('click', function () {
        overlayOn = !overlayOn;
        this.className = overlayOn
            ? 'btn btn-sm btn-warning'
            : 'btn btn-sm btn-outline-light';
        this.title = overlayOn ? 'Analiz katmanùnù gizle' : 'Adli analiz bulgularùnù gùrsel ùzerinde gùster';
        refreshFo();
    });

    window.addEventListener('resize', function () {
        if (overlayOn) refreshFo();
    });

    document.querySelectorAll('#channel-tabs button').forEach(function (b) {
        b.addEventListener('click', function () {
            setTimeout(function () {
                if (overlayOn) refreshFo();
            }, 350);
        });
    });

    console.log('Forensic overlay module initialized');
})();
