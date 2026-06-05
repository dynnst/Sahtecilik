// Compare Page - Image Comparison & Forensic Analysis Module
(function () {
    'use strict';

    function renderCanvas(canvas) {
        var src = canvas.getAttribute('data-src');
        if (!src) return;
        var rx = parseInt(canvas.getAttribute('data-x'), 10);
        var ry = parseInt(canvas.getAttribute('data-y'), 10);
        var rw = parseInt(canvas.getAttribute('data-w'), 10);
        var rh = parseInt(canvas.getAttribute('data-h'), 10);
        var img = new Image();
        img.onload = function () {
            canvas.width = rw;
            canvas.height = rh;
            canvas.getContext('2d').drawImage(img, rx, ry, rw, rh, 0, 0, rw, rh);
        };
        img.src = src;
    }
    document.querySelectorAll('.region-canvas').forEach(renderCanvas);

    var regionsDataEl = document.getElementById('regionsData');
    if (!regionsDataEl) return;

    var parsed = JSON.parse(regionsDataEl.textContent || '{}');
    var regions = parsed.regions || parsed;
    var refWidth = parsed.refWidth || 0;
    var refHeight = parsed.refHeight || 0;

    var COLORS = {
        Photo: '#3b82f6',
        PassportNumber: '#22c55e',
        BirthDate: '#f59e0b',
        ExpiryDate: '#ef4444',
        SewingThread: '#06b6d4',
        MrzLine: '#a855f7',
        FullPage: '#94a3b8'
    };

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
            s: s,
            natW: natW,
            natH: natH
        };
    }

    function mapRegionToImage(r, imgEl, isReference) {
        if (isReference || !refWidth || !refHeight) return r;
        var L = getLayout(imgEl);
        var sx = L.natW / refWidth;
        var sy = L.natH / refHeight;
        return {
            x: r.x * sx,
            y: r.y * sy,
            w: r.w * sx,
            h: r.h * sy,
            type: r.type,
            id: r.id
        };
    }

    function drawOverlays(imgEl, svgEl, isReference) {
        if (!imgEl || !svgEl || !regions.length) return;

        function draw() {
            var L = getLayout(imgEl);
            svgEl.innerHTML = '';
            regions.forEach(function (r) {
                var m = mapRegionToImage(r, imgEl, isReference);
                var c = COLORS[m.type] || '#fff';
                var rx = L.offX + m.x * L.s;
                var ry = L.offY + m.y * L.s;
                var rw = m.w * L.s;
                var rh = m.h * L.s;

                var rect = document.createElementNS('http://www.w3.org/2000/svg', 'rect');
                rect.setAttribute('x', rx);
                rect.setAttribute('y', ry);
                rect.setAttribute('width', rw);
                rect.setAttribute('height', rh);
                rect.setAttribute('fill', 'none');
                rect.setAttribute('stroke', c);
                rect.setAttribute('stroke-width', '2');
                rect.setAttribute('stroke-dasharray', '6,3');

                var lbl = document.createElementNS('http://www.w3.org/2000/svg', 'text');
                lbl.setAttribute('x', rx + 3);
                lbl.setAttribute('y', ry + 14);
                lbl.setAttribute('fill', c);
                lbl.setAttribute('font-size', '11');
                lbl.setAttribute('font-family', 'sans-serif');
                lbl.textContent = m.type;

                svgEl.appendChild(rect);
                svgEl.appendChild(lbl);
            });
        }

        imgEl.addEventListener('load', draw);
        if (imgEl.complete) draw();
        window.addEventListener('resize', draw);
    }

    drawOverlays(document.getElementById('refImage'), document.getElementById('refOverlay'), true);
    drawOverlays(document.getElementById('submittedImage'), document.getElementById('submittedOverlay'), false);

    var slider = document.getElementById('zoom-slider');
    var zoomVal = document.getElementById('zoom-val');
    var refWrap = document.getElementById('ref-zoom-wrapper');
    var subWrap = document.getElementById('sub-zoom-wrapper');
    var btnReset = document.getElementById('btn-reset-zoom');

    function applyZoom(z) {
        var t = 'scale(' + z + ')';
        refWrap.style.transform = t;
        subWrap.style.transform = t;
        zoomVal.textContent = z.toFixed(1) + '×';
        window.dispatchEvent(new Event('resize'));
    }

    var tabBtns = document.querySelectorAll('#channel-tabs button');
    var refImgEl = document.getElementById('refImage');
    var subImgEl = document.getElementById('submittedImage');
    var titles = document.querySelectorAll('.lblTitle');
    var regionChannelHint = document.getElementById('region-channel-hint');

    window.currentSelectedChannel = 'vis';

    tabBtns.forEach(function (btn) {
        btn.addEventListener('click', function () {
            tabBtns.forEach(function (b) {
                b.className = 'btn btn-outline-light';
            });
            this.className = 'btn btn-light';

            var channel = this.getAttribute('data-channel');
            window.currentSelectedChannel = channel;
            if (regionChannelHint) {
                regionChannelHint.textContent = channel.toUpperCase();
            }

            var refUrl = refImgEl.getAttribute('data-' + channel);
            var subUrl = subImgEl.getAttribute('data-' + channel);

            refImgEl.style.opacity = '0.5';
            subImgEl.style.opacity = '0.5';

            setTimeout(function () {
                refImgEl.src = refUrl || '';
                subImgEl.src = subUrl || '';
                refImgEl.alt = refUrl ? 'Referans' : 'Görsel Yok';
                subImgEl.alt = subUrl ? '?ncelenen' : 'Görsel Yok';
                refImgEl.style.opacity = '1';
                subImgEl.style.opacity = '1';
            }, 100);

            titles.forEach(function (t) {
                t.textContent = channel.toUpperCase();
            });

            setTimeout(function () {
                window.dispatchEvent(new Event('resize'));
            }, 300);
        });
    });

    function syncOrigin(e, el) {
        var rect = el.getBoundingClientRect();
        var xPerc = ((e.clientX - rect.left) / rect.width) * 100;
        var yPerc = ((e.clientY - rect.top) / rect.height) * 100;
        var origin = xPerc + '% ' + yPerc + '%';
        refWrap.style.transformOrigin = origin;
        subWrap.style.transformOrigin = origin;
    }

    if (slider) {
        slider.addEventListener('input', function () {
            applyZoom(parseFloat(this.value));
        });

        btnReset.addEventListener('click', function () {
            slider.value = 1;
            refWrap.style.transformOrigin = '50% 50%';
            subWrap.style.transformOrigin = '50% 50%';
            applyZoom(1);
        });

        [document.getElementById('ref-container'), document.getElementById('sub-container')]
            .forEach(function (el) {
                if (!el) return;

                el.addEventListener('mousemove', function (e) {
                    if (parseFloat(slider.value) > 1) {
                        syncOrigin(e, el);
                    }
                });

                el.addEventListener('wheel', function (e) {
                    e.preventDefault();
                    syncOrigin(e, el);

                    var cur = parseFloat(slider.value);
                    cur = Math.min(5, Math.max(1, cur + (e.deltaY < 0 ? 0.1 : -0.1)));
                    slider.value = cur;
                    applyZoom(cur);
                }, { passive: false });
            });
    }

    window.comparePageRegions = { list: regions, refWidth: refWidth, refHeight: refHeight };
    console.log('Compare page initialized');
})();
