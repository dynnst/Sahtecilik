(function () {
    'use strict';

    var canvas = document.getElementById('login-cyber-canvas');
    if (!canvas) return;

    var ctx = canvas.getContext('2d');
    var reduceMotion = window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches;
    var width = 0;
    var height = 0;
    var dpr = 1;
    var start = Date.now();
    var rafId = 0;
    var columns = [];
    var nodes = [];

    function resize() {
        dpr = Math.max(1, Math.min(2, window.devicePixelRatio || 1));
        width = window.innerWidth || 1280;
        height = window.innerHeight || 720;
        canvas.width = Math.max(1, Math.floor(width * dpr));
        canvas.height = Math.max(1, Math.floor(height * dpr));
        canvas.style.width = width + 'px';
        canvas.style.height = height + 'px';
        ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
        buildScene();
        draw();
    }

    function buildScene() {
        columns = [];
        var count = Math.max(28, Math.floor(width / 34));
        for (var i = 0; i < count; i++) {
            columns.push({
                x: i * (width / count) + Math.random() * 12,
                y: Math.random() * height,
                speed: 18 + Math.random() * 44,
                length: 5 + Math.floor(Math.random() * 9),
                alpha: .12 + Math.random() * .28
            });
        }

        nodes = [];
        for (var n = 0; n < 12; n++) {
            nodes.push({
                x: width * (.12 + Math.random() * .74),
                y: height * (.14 + Math.random() * .68),
                r: 3 + Math.random() * 3,
                phase: Math.random() * Math.PI * 2
            });
        }
    }

    function roundedRect(x, y, w, h, r) {
        var radius = Math.min(r, w / 2, h / 2);
        ctx.beginPath();
        ctx.moveTo(x + radius, y);
        ctx.lineTo(x + w - radius, y);
        ctx.quadraticCurveTo(x + w, y, x + w, y + radius);
        ctx.lineTo(x + w, y + h - radius);
        ctx.quadraticCurveTo(x + w, y + h, x + w - radius, y + h);
        ctx.lineTo(x + radius, y + h);
        ctx.quadraticCurveTo(x, y + h, x, y + h - radius);
        ctx.lineTo(x, y + radius);
        ctx.quadraticCurveTo(x, y, x + radius, y);
        ctx.closePath();
    }

    function fillRound(x, y, w, h, r, color) {
        roundedRect(x, y, w, h, r);
        ctx.fillStyle = color;
        ctx.fill();
    }

    function drawBackground(t) {
        var bg = ctx.createLinearGradient(0, 0, width, height);
        bg.addColorStop(0, '#0e1018');
        bg.addColorStop(.45, '#172033');
        bg.addColorStop(1, '#101114');
        ctx.fillStyle = bg;
        ctx.fillRect(0, 0, width, height);

        ctx.save();
        ctx.globalAlpha = .20;
        ctx.strokeStyle = '#37d6c5';
        ctx.lineWidth = 1;
        var spacing = 56;
        var offset = reduceMotion ? 0 : (t * 12) % spacing;
        for (var x = -spacing; x < width + spacing; x += spacing) {
            ctx.beginPath();
            ctx.moveTo(x + offset, 0);
            ctx.lineTo(x + offset - height * .22, height);
            ctx.stroke();
        }
        ctx.globalAlpha = .12;
        ctx.strokeStyle = '#f0b84c';
        for (var y = -spacing; y < height + spacing; y += spacing) {
            ctx.beginPath();
            ctx.moveTo(0, y + offset);
            ctx.lineTo(width, y + offset - width * .08);
            ctx.stroke();
        }
        ctx.restore();
    }

    function drawCodeRain(t) {
        var chars = '01MRZUVCHIPHASHIDVERIFY<>PASS';
        ctx.save();
        ctx.font = '12px Consolas, monospace';
        columns.forEach(function (col, index) {
            if (!reduceMotion) {
                col.y += col.speed / 60;
                if (col.y > height + col.length * 16) col.y = -Math.random() * 220;
            }

            for (var i = 0; i < col.length; i++) {
                var ch = chars[(index + i + Math.floor(t * 8)) % chars.length];
                ctx.globalAlpha = col.alpha * (1 - i / (col.length + 1));
                ctx.fillStyle = i === 0 ? '#f0b84c' : '#37d6c5';
                ctx.fillText(ch, col.x, col.y - i * 16);
            }
        });
        ctx.restore();
    }

    function drawNetwork(t) {
        ctx.save();
        for (var i = 0; i < nodes.length; i++) {
            var a = nodes[i];
            for (var j = i + 1; j < nodes.length; j++) {
                var b = nodes[j];
                var dx = a.x - b.x;
                var dy = a.y - b.y;
                var dist = Math.sqrt(dx * dx + dy * dy);
                if (dist < 220) {
                    ctx.globalAlpha = .18 * (1 - dist / 220);
                    ctx.strokeStyle = '#37d6c5';
                    ctx.beginPath();
                    ctx.moveTo(a.x, a.y);
                    ctx.lineTo(b.x, b.y);
                    ctx.stroke();
                }
            }
        }

        nodes.forEach(function (node) {
            var pulse = reduceMotion ? .5 : .45 + Math.sin(t * 2 + node.phase) * .20;
            ctx.globalAlpha = pulse;
            ctx.fillStyle = '#37d6c5';
            ctx.beginPath();
            ctx.arc(node.x, node.y, node.r, 0, Math.PI * 2);
            ctx.fill();
        });
        ctx.restore();
    }

    function drawFloatingDocuments(t) {
        var docs = [
            { x: .10, y: .18, w: 180, h: 116, angle: -.10, delay: 0 },
            { x: .72, y: .16, w: 210, h: 132, angle: .08, delay: 1.2 },
            { x: .18, y: .70, w: 220, h: 138, angle: .06, delay: 2.1 },
            { x: .58, y: .66, w: 190, h: 122, angle: -.08, delay: 2.8 }
        ];

        docs.forEach(function (doc) {
            var bob = reduceMotion ? 0 : Math.sin(t * 1.2 + doc.delay) * 10;
            var x = width * doc.x;
            var y = height * doc.y + bob;
            var scan = reduceMotion ? .55 : ((t * .28 + doc.delay) % 1);

            ctx.save();
            ctx.translate(x, y);
            ctx.rotate(doc.angle);
            ctx.globalAlpha = .70;
            ctx.shadowColor = 'rgba(0, 0, 0, .34)';
            ctx.shadowBlur = 22;
            ctx.shadowOffsetY = 12;
            fillRound(-doc.w / 2, -doc.h / 2, doc.w, doc.h, 8, 'rgba(255, 250, 240, .86)');
            ctx.shadowBlur = 0;

            ctx.fillStyle = 'rgba(23, 32, 51, .16)';
            ctx.fillRect(-doc.w / 2 + 18, -doc.h / 2 + 22, 50, 64);
            ctx.fillStyle = 'rgba(23, 32, 51, .28)';
            ctx.beginPath();
            ctx.arc(-doc.w / 2 + 43, -doc.h / 2 + 44, 14, 0, Math.PI * 2);
            ctx.fill();
            ctx.fillRect(-doc.w / 2 + 28, -doc.h / 2 + 64, 30, 18);

            ctx.fillStyle = '#172033';
            for (var i = 0; i < 4; i++) {
                fillRound(-doc.w / 2 + 86, -doc.h / 2 + 28 + i * 17, doc.w - 112 - i * 8, 6, 3, 'rgba(23, 32, 51, .22)');
            }

            ctx.fillStyle = '#172033';
            ctx.font = '9px Consolas, monospace';
            ctx.fillText('P<TURSECURE<<DOC<<<<<<<', -doc.w / 2 + 18, doc.h / 2 - 28);
            ctx.fillText('A1234567<7TUR9001011', -doc.w / 2 + 18, doc.h / 2 - 14);

            ctx.globalCompositeOperation = 'screen';
            ctx.fillStyle = 'rgba(55, 214, 197, .36)';
            ctx.fillRect(-doc.w / 2 + 12, -doc.h / 2 + 12 + scan * (doc.h - 24), doc.w - 24, 5);
            ctx.restore();
        });
    }

    function drawCenterLens(t) {
        var x = width * .50;
        var y = height * .46;
        var r = Math.min(width, height) * .13;

        ctx.save();
        ctx.globalCompositeOperation = 'screen';
        var glow = ctx.createRadialGradient(x, y, 10, x, y, r * 2.4);
        glow.addColorStop(0, 'rgba(55, 214, 197, .26)');
        glow.addColorStop(.5, 'rgba(240, 184, 76, .10)');
        glow.addColorStop(1, 'rgba(55, 214, 197, 0)');
        ctx.fillStyle = glow;
        ctx.fillRect(x - r * 2.4, y - r * 2.4, r * 4.8, r * 4.8);

        ctx.globalAlpha = .72;
        ctx.strokeStyle = '#37d6c5';
        ctx.lineWidth = 2;
        ctx.beginPath();
        ctx.arc(x, y, r, 0, Math.PI * 2);
        ctx.stroke();
        ctx.beginPath();
        ctx.arc(x, y, r * .68, 0, Math.PI * 2);
        ctx.stroke();

        var sweep = reduceMotion ? .9 : t * 1.8;
        ctx.strokeStyle = '#f0b84c';
        ctx.lineWidth = 3;
        ctx.beginPath();
        ctx.arc(x, y, r * .84, sweep, sweep + Math.PI * .34);
        ctx.stroke();

        ctx.font = '800 12px Consolas, monospace';
        ctx.fillStyle = '#dffcf8';
        ctx.globalAlpha = .90;
        ctx.fillText('FORENSIC ACCESS', x - 58, y + 4);
        ctx.restore();
    }

    function drawVignette() {
        ctx.save();
        var vignette = ctx.createRadialGradient(width * .52, height * .42, 80, width * .52, height * .42, Math.max(width, height) * .72);
        vignette.addColorStop(0, 'rgba(0, 0, 0, 0)');
        vignette.addColorStop(1, 'rgba(0, 0, 0, .62)');
        ctx.fillStyle = vignette;
        ctx.fillRect(0, 0, width, height);
        ctx.restore();
    }

    function draw() {
        var t = (Date.now() - start) / 1000;
        drawBackground(t);
        drawCodeRain(t);
        drawNetwork(t);
        drawFloatingDocuments(t);
        drawCenterLens(t);
        drawVignette();

        if (!reduceMotion) {
            rafId = window.requestAnimationFrame(draw);
        }
    }

    window.addEventListener('resize', resize);
    resize();

    if (!reduceMotion) {
        rafId = window.requestAnimationFrame(draw);
    }

    window.addEventListener('beforeunload', function () {
        if (rafId) window.cancelAnimationFrame(rafId);
    });
})();
