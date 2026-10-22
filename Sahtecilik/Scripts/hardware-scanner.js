/**
 * Hardware Scanner & Audio Feedback Helper
 * Pasaport İnceleme Sistemi - Ortak Donanım & Okuyucu Scripti
 */

(function (window) {
    'use strict';

    /**
     * Web Audio API tabanlı sesli onay ve hata sinyali
     * @param {boolean} isSuccess - true: pozitif çift ton (880Hz), false: negatif bas ton (330Hz)
     */
    function playScanBeep(isSuccess) {
        try {
            var AudioCtx = window.AudioContext || window.webkitAudioContext;
            if (!AudioCtx) return;
            var ctx = new AudioCtx();
            if (ctx.state === 'suspended') {
                ctx.resume();
            }
            var osc = ctx.createOscillator();
            var gain = ctx.createGain();
            osc.type = 'sine';
            var freq = (isSuccess !== false) ? 880 : 330;
            osc.frequency.setValueAtTime(freq, ctx.currentTime);
            gain.gain.setValueAtTime(0.15, ctx.currentTime);
            gain.gain.exponentialRampToValueAtTime(0.001, ctx.currentTime + (isSuccess !== false ? 0.18 : 0.35));
            osc.connect(gain);
            gain.connect(ctx.destination);
            osc.start();
            osc.stop(ctx.currentTime + (isSuccess !== false ? 0.18 : 0.35));
        } catch (e) {
            // Sessiz yakalama - tarayıcı autoplay kısıtlaması
        }
    }

    /**
     * Optik ve Wedge (Klavye Emülasyonu) donanım tarayıcı dinleyicisi
     * Barkod, MRZ veya Wedge okuyuculardan gelen seri klavye vuruşlarını tamponlar.
     */
    function createWedgeScannerListener(onScanComplete) {
        var buffer = '';
        var lastKeyTime = 0;
        var timeoutId = null;

        return function (e) {
            var target = e.target;
            // Eğer kullanıcı normal bir form metin kutusuna veya textarea'ya yazıyorsa klavye dinleyicisini bypass et
            if (target && (target.tagName === 'INPUT' || target.tagName === 'TEXTAREA') && !target.classList.contains('scanner-trap')) {
                return;
            }

            var now = Date.now();
            if (now - lastKeyTime > 300) {
                buffer = '';
            }
            lastKeyTime = now;

            if (e.key === 'Enter') {
                if (buffer.length > 5) {
                    if (typeof onScanComplete === 'function') {
                        onScanComplete(buffer);
                    }
                    buffer = '';
                }
                return;
            }

            if (e.key && e.key.length === 1) {
                buffer += e.key;
                clearTimeout(timeoutId);
                timeoutId = setTimeout(function () {
                    if (buffer.indexOf('P<') >= 0 || buffer.indexOf('I<') >= 0 || buffer.indexOf('V<') >= 0 || buffer.indexOf('START') >= 0) {
                        if (typeof onScanComplete === 'function') {
                            onScanComplete(buffer);
                        }
                        buffer = '';
                    }
                }, 180);
            }
        };
    }

    // Global nesneye aktar
    window.playScanBeep = playScanBeep;
    window.createWedgeScannerListener = createWedgeScannerListener;

})(window);
