(function () {
    'use strict';

    var canvas = document.getElementById('landing-motion');
    if (!canvas) return;

    var ctx = canvas.getContext('2d');
    var reduceMotion = window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches;
    var width = 0;
    var height = 0;
    var dpr = 1;
    var start = Date.now();
    var rafId = 0;
    var loopSeconds = 18;

    function resize() {
        dpr = Math.max(1, Math.min(2, window.devicePixelRatio || 1));
        width = canvas.clientWidth || window.innerWidth;
        height = canvas.clientHeight || window.innerHeight;
        canvas.width = Math.max(1, Math.floor(width * dpr));
        canvas.height = Math.max(1, Math.floor(height * dpr));
        ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
        draw();
    }

    function clamp(value, min, max) {
        return Math.max(min, Math.min(max, value));
    }

    function lerp(a, b, t) {
        return a + (b - a) * t;
    }

    function smooth(t) {
        t = clamp(t, 0, 1);
        return t * t * (3 - 2 * t);
    }

    function segment(time, startTime, endTime) {
        return smooth((time - startTime) / (endTime - startTime));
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

    function strokeRound(x, y, w, h, r, color, lineWidth) {
        roundedRect(x, y, w, h, r);
        ctx.strokeStyle = color;
        ctx.lineWidth = lineWidth || 1;
        ctx.stroke();
    }

    function drawTerminalBackground(t) {
        var sky = ctx.createLinearGradient(0, 0, width, height);
        sky.addColorStop(0, '#10141d');
        sky.addColorStop(.48, '#1b2432');
        sky.addColorStop(1, '#0f1117');
        ctx.fillStyle = sky;
        ctx.fillRect(0, 0, width, height);

        ctx.save();
        ctx.globalAlpha = .42;
        ctx.strokeStyle = '#89a7b8';
        ctx.lineWidth = 1;
        var vanishing = height * .18;
        for (var i = 0; i < 12; i++) {
            var x = width * .42 + i * width * .07;
            ctx.beginPath();
            ctx.moveTo(x, 0);
            ctx.lineTo(width * .56 + (x - width * .55) * .28, height);
            ctx.stroke();
        }
        for (var y = vanishing; y < height * .72; y += 54) {
            ctx.beginPath();
            ctx.moveTo(width * .38, y);
            ctx.lineTo(width, y + (y - vanishing) * .16);
            ctx.stroke();
        }
        ctx.restore();

        drawDepartureBoard(width * .64, height * .10, t);
        drawCrowd(t);
        drawCinematicLights(t);
    }

    function drawDepartureBoard(x, y, t) {
        var w = Math.min(310, width * .28);
        if (w < 180) return;
        var h = 92;
        fillRound(x, y, w, h, 8, 'rgba(6, 12, 18, .78)');
        strokeRound(x, y, w, h, 8, 'rgba(126, 224, 210, .22)', 1);

        ctx.save();
        ctx.font = '700 10px Consolas, monospace';
        ctx.fillStyle = '#7ee0d2';
        ctx.fillText('DEPARTURES', x + 16, y + 20);
        ctx.font = '10px Consolas, monospace';
        var rows = ['IST  12:40  ON TIME', 'AMS  13:05  BOARDING', 'FRA  13:20  CHECK'];
        rows.forEach(function (row, index) {
            var blink = index === 1 && !reduceMotion ? .72 + Math.sin(t * 4) * .28 : 1;
            ctx.globalAlpha = blink;
            ctx.fillStyle = index === 1 ? '#f0b84c' : '#dbeafe';
            ctx.fillText(row, x + 16, y + 42 + index * 18);
        });
        ctx.restore();
    }

    function drawCrowd(t) {
        ctx.save();
        ctx.globalAlpha = .62;
        for (var i = 0; i < 12; i++) {
            var lane = i % 4;
            var baseX = width * (.58 + lane * .08);
            var drift = reduceMotion ? 0 : Math.sin(t * .7 + i * 1.9) * 16;
            var x = baseX + drift + (i % 3) * 18;
            var y = height * (.62 + (i % 5) * .035);
            var s = .72 + (i % 3) * .12;
            drawSilhouette(x, y, s, i % 2 === 0 ? '#2b3342' : '#202838');
        }
        ctx.restore();
    }

    function drawSilhouette(x, y, s, color) {
        ctx.fillStyle = color;
        ctx.beginPath();
        ctx.arc(x, y - 34 * s, 9 * s, 0, Math.PI * 2);
        ctx.fill();
        roundedRect(x - 13 * s, y - 24 * s, 26 * s, 42 * s, 8 * s);
        ctx.fill();
        ctx.fillRect(x - 10 * s, y + 16 * s, 7 * s, 24 * s);
        ctx.fillRect(x + 3 * s, y + 16 * s, 7 * s, 24 * s);
    }

    function drawCinematicLights(t) {
        ctx.save();
        ctx.globalCompositeOperation = 'screen';
        var glow = ctx.createRadialGradient(width * .82, height * .18, 10, width * .82, height * .18, width * .36);
        glow.addColorStop(0, 'rgba(216, 154, 43, .23)');
        glow.addColorStop(1, 'rgba(216, 154, 43, 0)');
        ctx.fillStyle = glow;
        ctx.fillRect(0, 0, width, height);

        var cyan = ctx.createRadialGradient(width * .62, height * .48, 10, width * .62, height * .48, width * .28);
        cyan.addColorStop(0, 'rgba(126, 224, 210, .18)');
        cyan.addColorStop(1, 'rgba(126, 224, 210, 0)');
        ctx.fillStyle = cyan;
        ctx.fillRect(0, 0, width, height);

        if (!reduceMotion) {
            ctx.globalAlpha = .18 + Math.sin(t * 1.4) * .05;
        }
        ctx.strokeStyle = '#f0d89f';
        ctx.lineWidth = 2;
        ctx.beginPath();
        ctx.moveTo(width * .58, height * .08);
        ctx.lineTo(width * .86, height * .78);
        ctx.stroke();
        ctx.restore();
    }

    function drawDesk(sceneX, sceneY, sceneW, t, scanProgress, verified) {
        var deskH = Math.max(112, height * .16);
        var deskY = sceneY + sceneW * .31;
        ctx.save();

        var deskGrad = ctx.createLinearGradient(sceneX, deskY, sceneX, deskY + deskH);
        deskGrad.addColorStop(0, '#2a3140');
        deskGrad.addColorStop(1, '#141922');
        fillRound(sceneX, deskY, sceneW, deskH, 10, deskGrad);
        ctx.fillStyle = 'rgba(255, 255, 255, .08)';
        ctx.fillRect(sceneX + 16, deskY + 18, sceneW - 32, 1);

        var screenX = sceneX + sceneW * .57;
        var screenY = deskY - sceneW * .22;
        var screenW = sceneW * .34;
        var screenH = sceneW * .22;
        drawComputerScreen(screenX, screenY, screenW, screenH, t, verified);

        var scannerX = sceneX + sceneW * .35;
        var scannerY = deskY - 32;
        drawScanner(scannerX, scannerY, sceneW * .25, 70, t, scanProgress, verified);

        ctx.restore();
    }

    function drawComputerScreen(x, y, w, h, t, verified) {
        ctx.save();
        fillRound(x, y, w, h, 8, '#07111c');
        strokeRound(x, y, w, h, 8, 'rgba(126, 224, 210, .42)', 1);

        ctx.fillStyle = '#0f1d2c';
        ctx.fillRect(x + 10, y + 10, w - 20, h - 20);
        ctx.strokeStyle = 'rgba(126, 224, 210, .20)';
        ctx.lineWidth = 1;
        for (var i = 0; i < 4; i++) {
            ctx.beginPath();
            ctx.moveTo(x + 16, y + 28 + i * 18);
            ctx.lineTo(x + w - 18, y + 28 + i * 18);
            ctx.stroke();
        }

        ctx.fillStyle = '#7ee0d2';
        ctx.font = '700 10px Consolas, monospace';
        ctx.fillText('DOCUMENT READER', x + 18, y + 24);

        var status = verified ? 'IDENTITY VERIFIED' : 'ANALYZING MRZ / UV';
        ctx.fillStyle = verified ? '#75d39b' : '#f0b84c';
        ctx.font = '800 13px Consolas, monospace';
        ctx.fillText(status, x + 18, y + h - 24);

        var pulse = reduceMotion ? .7 : .45 + Math.sin(t * 5) * .25;
        ctx.globalAlpha = pulse;
        ctx.fillStyle = verified ? '#75d39b' : '#7ee0d2';
        ctx.beginPath();
        ctx.arc(x + w - 28, y + h - 30, 8, 0, Math.PI * 2);
        ctx.fill();
        ctx.restore();
    }

    function drawScanner(x, y, w, h, t, progress, verified) {
        ctx.save();
        fillRound(x, y, w, h, 8, '#0f1724');
        strokeRound(x, y, w, h, 8, 'rgba(255, 255, 255, .18)', 1);
        fillRound(x + 14, y + 14, w - 28, h - 28, 6, '#07111c');

        ctx.globalCompositeOperation = 'screen';
        var active = progress > .05 && progress < .98;
        var color = verified ? 'rgba(117, 211, 155, .55)' : 'rgba(126, 224, 210, .52)';
        if (active || verified) {
            ctx.fillStyle = color;
            var beamX = x + 18 + (w - 36) * (active ? progress : .78);
            ctx.fillRect(beamX, y + 18, 4, h - 36);
            ctx.globalAlpha = .36;
            ctx.fillRect(x + 18, y + 18, w - 36, h - 36);
        }
        ctx.restore();
    }

    function drawOfficer(sceneX, sceneY, sceneW, t) {
        var x = sceneX + sceneW * .20;
        var y = sceneY + sceneW * .26;
        var s = sceneW / 600;
        ctx.save();

        ctx.fillStyle = '#202838';
        roundedRect(x - 72 * s, y + 74 * s, 144 * s, 132 * s, 24 * s);
        ctx.fill();
        ctx.fillStyle = '#1c2433';
        ctx.fillRect(x - 54 * s, y + 102 * s, 108 * s, 92 * s);

        ctx.fillStyle = '#c89a72';
        ctx.beginPath();
        ctx.arc(x, y + 40 * s, 34 * s, 0, Math.PI * 2);
        ctx.fill();
        ctx.fillStyle = '#2a1f1a';
        ctx.beginPath();
        ctx.arc(x, y + 22 * s, 36 * s, Math.PI, Math.PI * 2);
        ctx.fill();

        ctx.fillStyle = '#111827';
        ctx.beginPath();
        ctx.arc(x - 11 * s, y + 42 * s, 2.2 * s, 0, Math.PI * 2);
        ctx.arc(x + 11 * s, y + 42 * s, 2.2 * s, 0, Math.PI * 2);
        ctx.fill();
        ctx.strokeStyle = '#614126';
        ctx.lineWidth = 2 * s;
        ctx.beginPath();
        ctx.arc(x, y + 53 * s, 8 * s, 0, Math.PI);
        ctx.stroke();

        var armLift = reduceMotion ? .2 : .2 + Math.sin(t * 2.4) * .06;
        ctx.strokeStyle = '#202838';
        ctx.lineWidth = 22 * s;
        ctx.lineCap = 'round';
        ctx.beginPath();
        ctx.moveTo(x + 46 * s, y + 120 * s);
        ctx.lineTo(x + 135 * s, y + (138 - armLift * 38) * s);
        ctx.stroke();
        ctx.fillStyle = '#c89a72';
        ctx.beginPath();
        ctx.arc(x + 144 * s, y + (138 - armLift * 38) * s, 11 * s, 0, Math.PI * 2);
        ctx.fill();

        ctx.fillStyle = '#d89a2b';
        roundedRect(x - 18 * s, y + 102 * s, 36 * s, 6 * s, 3 * s);
        ctx.fill();
        ctx.restore();
    }

    function drawTraveler(sceneX, sceneY, sceneW, t, handover) {
        var x = sceneX + sceneW * (.86 - handover * .08);
        var y = sceneY + sceneW * .31;
        var s = sceneW / 620;
        ctx.save();

        ctx.fillStyle = '#263247';
        roundedRect(x - 50 * s, y + 68 * s, 100 * s, 126 * s, 22 * s);
        ctx.fill();
        ctx.fillStyle = '#d3a77d';
        ctx.beginPath();
        ctx.arc(x, y + 34 * s, 31 * s, 0, Math.PI * 2);
        ctx.fill();
        ctx.fillStyle = '#1e1a18';
        ctx.beginPath();
        ctx.arc(x, y + 16 * s, 33 * s, Math.PI, Math.PI * 2);
        ctx.fill();

        ctx.strokeStyle = '#263247';
        ctx.lineWidth = 18 * s;
        ctx.lineCap = 'round';
        ctx.beginPath();
        ctx.moveTo(x - 38 * s, y + 92 * s);
        ctx.lineTo(x - (116 - handover * 52) * s, y + 122 * s);
        ctx.stroke();
        ctx.fillStyle = '#d3a77d';
        ctx.beginPath();
        ctx.arc(x - (124 - handover * 52) * s, y + 124 * s, 9 * s, 0, Math.PI * 2);
        ctx.fill();

        ctx.restore();
    }

    function drawPassport(x, y, w, angle, t, scanProgress, verified) {
        var h = w * .62;
        ctx.save();
        ctx.translate(x, y);
        ctx.rotate(angle);
        ctx.shadowColor = 'rgba(0, 0, 0, .34)';
        ctx.shadowBlur = 18;
        ctx.shadowOffsetY = 10;
        fillRound(-w / 2, -h / 2, w, h, 8, '#163b62');
        ctx.shadowBlur = 0;

        ctx.fillStyle = 'rgba(255, 255, 255, .08)';
        ctx.fillRect(-w / 2 + 10, -h / 2 + 10, w - 20, h - 20);
        ctx.strokeStyle = 'rgba(240, 216, 159, .82)';
        ctx.lineWidth = 2;
        roundedRect(-w / 2 + 14, -h / 2 + 14, w - 28, h - 28, 5);
        ctx.stroke();

        ctx.fillStyle = '#f0d89f';
        ctx.font = '800 ' + Math.max(10, w * .065) + 'px Segoe UI, Arial';
        ctx.fillText('PASSPORT', -w * .27, -h * .20);

        ctx.beginPath();
        ctx.arc(0, 0, w * .13, 0, Math.PI * 2);
        ctx.strokeStyle = 'rgba(240, 216, 159, .78)';
        ctx.lineWidth = 2;
        ctx.stroke();
        ctx.fillStyle = 'rgba(240, 216, 159, .28)';
        ctx.fillRect(-w * .28, h * .18, w * .56, 8);
        ctx.fillRect(-w * .28, h * .30, w * .46, 6);

        if (scanProgress > .08 || verified) {
            ctx.globalCompositeOperation = 'screen';
            ctx.globalAlpha = verified ? .42 : .28 + Math.sin(t * 5) * .10;
            ctx.fillStyle = verified ? '#75d39b' : '#7ee0d2';
            ctx.fillRect(-w / 2 + 8, -h / 2 + 8, w - 16, h - 16);
        }
        ctx.restore();
    }

    function drawMacroPanels(sceneX, sceneY, sceneW, t, scanProgress, verified) {
        var appear = segment(scanProgress, .18, .62);
        if (appear <= 0 && !verified) return;

        var panelW = sceneW * .30;
        if (panelW < 150) return;
        var x = sceneX + sceneW * .60;
        var y = sceneY + sceneW * .06;
        var alpha = verified ? 1 : appear;

        ctx.save();
        ctx.globalAlpha = alpha;
        fillRound(x, y, panelW, panelW * .56, 8, 'rgba(255, 250, 240, .90)');
        strokeRound(x, y, panelW, panelW * .56, 8, 'rgba(126, 224, 210, .34)', 1);

        ctx.fillStyle = '#172033';
        ctx.font = '800 11px Segoe UI, Arial';
        ctx.fillText('SECURITY FEATURES', x + 14, y + 22);

        var lensX = x + panelW * .28;
        var lensY = y + panelW * .31;
        var r = panelW * .17;
        ctx.beginPath();
        ctx.arc(lensX, lensY, r, 0, Math.PI * 2);
        ctx.fillStyle = '#172033';
        ctx.fill();
        ctx.strokeStyle = '#0f8b8d';
        ctx.lineWidth = 3;
        ctx.stroke();

        ctx.save();
        ctx.beginPath();
        ctx.arc(lensX, lensY, r - 4, 0, Math.PI * 2);
        ctx.clip();
        ctx.strokeStyle = '#d89a2b';
        ctx.lineWidth = 1;
        for (var i = 0; i < 9; i++) {
            ctx.beginPath();
            ctx.moveTo(lensX - r, lensY - r + i * 9);
            ctx.lineTo(lensX + r, lensY - r + i * 9 + Math.sin(t + i) * 8);
            ctx.stroke();
        }
        ctx.restore();

        var items = [
            { label: 'Hologram', color: '#0f8b8d' },
            { label: 'UV Pattern', color: '#7c4dff' },
            { label: 'Microprint', color: '#d89a2b' },
            { label: 'Biometric Chip', color: '#2f8f5b' }
        ];
        items.forEach(function (item, index) {
            var yy = y + 44 + index * 22;
            ctx.fillStyle = item.color;
            ctx.beginPath();
            ctx.arc(x + panelW * .58, yy - 4, 4, 0, Math.PI * 2);
            ctx.fill();
            ctx.fillStyle = '#343842';
            ctx.font = '700 10px Segoe UI, Arial';
            ctx.fillText(item.label, x + panelW * .64, yy);
        });

        if (verified) {
            fillRound(x + 14, y + panelW * .56 - 34, panelW - 28, 22, 5, '#2f8f5b');
            ctx.fillStyle = '#ffffff';
            ctx.font = '800 10px Segoe UI, Arial';
            ctx.fillText('IDENTITY VERIFIED', x + 24, y + panelW * .56 - 18);
        }
        ctx.restore();
    }

    function drawBorderGate(sceneX, sceneY, sceneW, t, open) {
        var gateX = sceneX + sceneW * .76;
        var gateY = sceneY + sceneW * .42;
        var gateW = sceneW * .18;
        var gateH = sceneW * .20;
        if (gateW < 80) return;

        ctx.save();
        ctx.globalAlpha = .92;
        fillRound(gateX, gateY, gateW, gateH, 8, 'rgba(10, 15, 23, .86)');
        strokeRound(gateX, gateY, gateW, gateH, 8, 'rgba(126, 224, 210, .24)', 1);
        ctx.fillStyle = open ? '#75d39b' : '#f0b84c';
        ctx.font = '800 10px Segoe UI, Arial';
        ctx.fillText(open ? 'GATE OPEN' : 'BORDER GATE', gateX + 14, gateY + 22);

        var split = open ? Math.sin(Math.min(1, open) * Math.PI / 2) * gateW * .30 : 0;
        fillRound(gateX + 18 - split, gateY + 44, gateW * .38, gateH - 60, 5, 'rgba(255, 250, 240, .18)');
        fillRound(gateX + gateW * .56 + split, gateY + 44, gateW * .38, gateH - 60, 5, 'rgba(255, 250, 240, .18)');
        ctx.restore();
    }

    function drawStamp(sceneX, sceneY, sceneW, stampProgress) {
        if (stampProgress <= 0) return;
        var x = sceneX + sceneW * .43;
        var y = sceneY + sceneW * .33 - stampProgress * 18;
        var s = sceneW / 620;

        ctx.save();
        ctx.globalAlpha = stampProgress;
        ctx.translate(x + 44 * s, y + 21 * s);
        ctx.rotate(-.12);
        ctx.strokeStyle = '#b84a4a';
        ctx.lineWidth = 4 * s;
        ctx.strokeRect(-44 * s, -21 * s, 88 * s, 42 * s);
        ctx.font = '800 ' + 12 * s + 'px Consolas, monospace';
        ctx.fillStyle = '#b84a4a';
        ctx.fillText('APPROVED', -36 * s, 6 * s);
        ctx.restore();
    }

    function drawFilmScene(t) {
        var cycle = reduceMotion ? 12.5 : t % loopSeconds;
        var handover = segment(cycle, 1.2, 5.0);
        var scan = segment(cycle, 4.3, 10.4);
        var verified = cycle > 10.2 && cycle < 16.8;
        var stamp = segment(cycle, 11.0, 12.6) * (1 - segment(cycle, 15.8, 17.4));
        var gateOpen = segment(cycle, 12.2, 15.4);

        var sceneW = Math.min(width * .54, 700);
        var sceneX = width < 760 ? width * .24 : width * .46;
        var sceneY = Math.max(90, height * .18);

        if (width < 760) {
            sceneW = width * .82;
            sceneX = width * .10;
            sceneY = height * .32;
        }

        drawTerminalBackground(t);
        drawDesk(sceneX, sceneY, sceneW, t, scan, verified);
        drawOfficer(sceneX, sceneY, sceneW, t);
        drawTraveler(sceneX, sceneY, sceneW, t, handover);

        var passportStartX = sceneX + sceneW * .74;
        var passportStartY = sceneY + sceneW * .49;
        var passportEndX = sceneX + sceneW * .45;
        var passportEndY = sceneY + sceneW * .36;
        var macroPush = segment(cycle, 6.6, 8.8) * (1 - segment(cycle, 10.8, 12.0));
        var px = lerp(passportStartX, passportEndX, handover);
        var py = lerp(passportStartY, passportEndY, handover) - macroPush * sceneW * .08;
        var pScale = 1 + macroPush * .56;
        drawPassport(px, py, sceneW * .15 * pScale, lerp(.18, -.10, handover), t, scan, verified);

        drawMacroPanels(sceneX, sceneY, sceneW, t, scan, verified);
        drawBorderGate(sceneX, sceneY, sceneW, t, gateOpen);
        drawStamp(sceneX, sceneY, sceneW, stamp);
        drawLetterbox();
    }

    function drawLetterbox() {
        ctx.save();
        ctx.fillStyle = 'rgba(0, 0, 0, .30)';
        ctx.fillRect(0, 0, width, Math.max(18, height * .035));
        ctx.fillRect(0, height - Math.max(18, height * .035), width, Math.max(18, height * .035));
        ctx.restore();
    }

    function draw() {
        var t = (Date.now() - start) / 1000;
        ctx.clearRect(0, 0, width, height);
        drawFilmScene(t);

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

    // Eski news slider JS kaldırıldı — artık saf CSS 3D carousel kullanılıyor
})();
