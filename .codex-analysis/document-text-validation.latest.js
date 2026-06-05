(function () {
            'use strict';

            var validateUrl = '@Url.Action("ValidateDocumentText", "Inspection")';
            var typeEl = document.getElementById('check-type');
            var inputEl = document.getElementById('check-input');
            var checkDigitWrap = document.getElementById('check-digit-wrap');
            var checkDigitEl = document.getElementById('check-digit');
            var resultEl = document.getElementById('check-result');
            var helpEl = document.getElementById('check-help');
            var runBtn = document.getElementById('btn-check-run');
            var clearBtn = document.getElementById('btn-check-clear');
            var imageFileEl = document.getElementById('mrz-image-file');
            var imageCanvas = document.getElementById('mrz-image-canvas');
            var imageStage = document.getElementById('mrz-image-stage');
            var imageStageEmpty = document.getElementById('mrz-stage-empty');
            var ocrBtn = document.getElementById('btn-mrz-ocr');
            var clearSelectionBtn = document.getElementById('btn-mrz-clear-selection');
            var ocrStatus = document.getElementById('ocr-status');
            var mrzZoomRange = document.getElementById('mrz-zoom-range');
            var mrzZoomLabel = document.getElementById('mrz-zoom-label');
            var mrzZoomInBtn = document.getElementById('btn-mrz-zoom-in');
            var mrzZoomOutBtn = document.getElementById('btn-mrz-zoom-out');
            var mrzZoomFitBtn = document.getElementById('btn-mrz-zoom-fit');
            var separateCheckTypes = {
                passport: true,
                visa: true,
                date: true,
                weighted: true
            };
            var mrzImage = null;
            var mrzSelection = null;
            var mrzDrag = null;
            var mrzZoom = 1.9;
            var tesseractPromise = null;
            var tesseractCdn = 'https://cdn.jsdelivr.net/npm/tesseract.js@5/dist/tesseract.min.js';

            var help = {
                auto: 'Otomatik algılama 11 haneli saf rakamları T.C. kimlik no, MRZ satırlarını ICAO formatı, tek satırlı tam değerleri ise 7-3-1 kontrol hanesi olarak doğrular.',
                mrz: 'MRZ için belge üzerindeki MRZ satırlarını olduğu gibi yapıştırın. Sistem TD3 pasaport, TD1/TD2 kimlik kartı ve MRV vize formatlarını otomatik ayırır.',
                'passport-mrz': 'Tüm ülke pasaportları için 2 satır x 44 karakterlik TD3 MRZ alanını yapıştırın. Belge no, doğum tarihi, son kullanım tarihi, kişisel no ve birleşik kontrol hanesi doğrulanır.',
                'idcard-mrz': 'Tüm ülke kimlik kartları için MRZ satırlarını yapıştırın. Sistem TD1 (3x30) veya TD2 (2x36) kimlik formatını otomatik ayırır.',
                td1: 'Kimlik kartı TD1 formatı için 3 satır x 30 karakterlik MRZ alanını yapıştırın.',
                td2: 'Kimlik kartı TD2 formatı için 2 satır x 36 karakterlik MRZ alanını yapıştırın.',
                'de-passport': 'Almanya pasaportu da genel TD3 pasaport profiliyle doğrulanır. MRZ alanındaki 2 satırı birlikte yapıştırın.',
                'nl-id': 'Hollanda kimlik kartı da genel kimlik MRZ profiliyle doğrulanır. MRZ alanındaki 3 satırı birlikte yapıştırın.',
                'de-id': 'Almanya kimlik kartı da genel kimlik MRZ profiliyle doğrulanır. MRZ alanındaki 3 satırı birlikte yapıştırın.',
                mrva: 'Vize MRV-A için 2 satır x 44 karakterlik MRZ alanını yapıştırın. Vize no, doğum tarihi ve son kullanım tarihi kontrol edilir.',
                mrvb: 'Vize MRV-B için 2 satır x 36 karakterlik MRZ alanını yapıştırın. Vize no, doğum tarihi ve son kullanım tarihi kontrol edilir.',
                passport: 'Pasaport numarası ve kontrol hanesini birlikte yazabilirsiniz. Kontrol hanesini ayrı girmek isterseniz son haneyi alttaki alana yazın.',
                visa: 'Vize/pul seri numarası ve kontrol hanesini birlikte yazabilirsiniz. Harfler A=10, B=11 şeklinde değerlendirilir.',
                date: 'Tarih alanını YYMMDD + kontrol hanesi olarak yazabilirsiniz. İsterseniz YYMMDD değerini üst alana, kontrol kodunu alttaki alana girin.',
                tckn: 'T.C. kimlik numarası 11 haneli olmalıdır. 10. ve 11. hane standart algoritmayla kontrol edilir.',
                weighted: 'Serbest modda değeri kontrol hanesiyle birlikte yazabilir veya kontrol hanesini alttaki ayrı alana girebilirsiniz.'
            };

            function updateCheckDigitVisibility() {
                var needsCode = !!separateCheckTypes[typeEl.value];
                checkDigitWrap.classList.toggle('d-none', !needsCode);
                if (!needsCode) {
                    checkDigitEl.value = '';
                }
            }

            function setOcrStatus(message, cssClass) {
                ocrStatus.textContent = message || '';
                ocrStatus.className = 'doc-ocr-status' + (cssClass ? ' ' + cssClass : '');
            }

            function updateMrzZoomUi() {
                var pct = Math.round(mrzZoom * 100);
                mrzZoomRange.value = String(pct);
                mrzZoomLabel.textContent = pct + '%';
                var enabled = !!mrzImage;
                mrzZoomRange.disabled = !enabled;
                mrzZoomInBtn.disabled = !enabled;
                mrzZoomOutBtn.disabled = !enabled;
                mrzZoomFitBtn.disabled = !enabled;
            }

            function esc(value) {
                return String(value == null ? '' : value)
                    .replace(/&/g, '&amp;')
                    .replace(/</g, '&lt;')
                    .replace(/>/g, '&gt;')
                    .replace(/"/g, '&quot;')
                    .replace(/'/g, '&#39;');
            }

            function prop(obj, camel, pascal, fallback) {
                if (!obj) return fallback;
                if (obj[camel] !== undefined) return obj[camel];
                if (obj[pascal] !== undefined) return obj[pascal];
                return fallback;
            }

            function renderEmpty(message) {
                resultEl.innerHTML = '<div class="doc-check-result-empty"><div><i class="bi bi-info-circle fs-3 d-block mb-2"></i>' + esc(message) + '</div></div>';
            }

            function renderResult(validation) {
                var score = Number(prop(validation, 'scorePercent', 'ScorePercent', 0)) || 0;
                var badge = prop(validation, 'badgeClass', 'BadgeClass', 'secondary') || 'secondary';
                var status = prop(validation, 'statusLabel', 'StatusLabel', 'Sonuç') || 'Sonuç';
                var title = prop(validation, 'title', 'Title', 'Belge Metni Doğrulama') || 'Belge Metni Doğrulama';
                var normalized = prop(validation, 'normalizedInput', 'NormalizedInput', '') || '';
                var checks = prop(validation, 'checks', 'Checks', []) || [];
                var findings = prop(validation, 'findings', 'Findings', []) || [];

                var html = '<div class="doc-check-score">'
                    + '<div class="doc-check-score-value ' + esc(badge) + '">' + score.toFixed(1) + '%</div>'
                    + '<div><div class="doc-check-status">' + esc(status) + '</div>'
                    + '<div class="text-muted small">' + esc(title) + '</div></div>'
                    + '</div>';

                if (normalized) {
                    html += '<div class="small fw-bold text-muted">Normalize edilen metin</div>'
                        + '<div class="doc-check-normalized">' + esc(normalized) + '</div>';
                }

                if (checks.length) {
                    html += '<div class="table-responsive mb-3"><table class="table table-sm table-bordered doc-check-table">'
                        + '<thead><tr><th>Kontrol</th><th>Beklenen</th><th>Okunan</th><th>Durum</th><th>Açıklama</th></tr></thead><tbody>';
                    checks.forEach(function (item) {
                        var skipped = !!prop(item, 'isSkipped', 'IsSkipped', false);
                        var ok = !!prop(item, 'isValid', 'IsValid', false);
                        var rowBadge = skipped ? 'secondary' : ok ? 'success' : 'danger';
                        var rowText = skipped ? 'Atlandı' : ok ? 'Uygun' : 'Uyumsuz';
                        html += '<tr>'
                            + '<td>' + esc(prop(item, 'name', 'Name', '')) + '</td>'
                            + '<td><code>' + esc(prop(item, 'expected', 'Expected', '')) + '</code></td>'
                            + '<td><code>' + esc(prop(item, 'actual', 'Actual', '')) + '</code></td>'
                            + '<td><span class="badge bg-' + rowBadge + '">' + rowText + '</span></td>'
                            + '<td>' + esc(prop(item, 'detail', 'Detail', '')) + '</td>'
                            + '</tr>';
                    });
                    html += '</tbody></table></div>';
                }

                if (findings.length) {
                    html += '<div class="small fw-bold text-muted mb-1">Bulgular</div><ul class="doc-check-findings">';
                    findings.forEach(function (finding) {
                        html += '<li>' + esc(finding) + '</li>';
                    });
                    html += '</ul>';
                }

                resultEl.innerHTML = html;
            }

            function drawMrzImage() {
                var ctx = imageCanvas.getContext('2d');
                ctx.clearRect(0, 0, imageCanvas.width, imageCanvas.height);

                if (!mrzImage) return;

                ctx.drawImage(mrzImage, 0, 0, imageCanvas.width, imageCanvas.height);

                if (mrzSelection) {
                    ctx.save();
                    ctx.fillStyle = 'rgba(14, 165, 233, .18)';
                    ctx.strokeStyle = '#38bdf8';
                    ctx.lineWidth = 2;
                    ctx.setLineDash([7, 4]);
                    ctx.fillRect(mrzSelection.x, mrzSelection.y, mrzSelection.w, mrzSelection.h);
                    ctx.strokeRect(mrzSelection.x, mrzSelection.y, mrzSelection.w, mrzSelection.h);
                    ctx.setLineDash([]);
                    ctx.fillStyle = '#e0f2fe';
                    ctx.font = '12px Arial';
                    ctx.fillText('MRZ alanı', mrzSelection.x + 6, Math.max(16, mrzSelection.y - 6));
                    ctx.restore();
                }
            }

            function fitMrzCanvas() {
                if (!mrzImage) return;

                var maxWidth = Math.max(320, imageStage.clientWidth - 2);
                var oldW = imageCanvas.width || 0;
                var oldH = imageCanvas.height || 0;
                var fitScale = maxWidth / mrzImage.naturalWidth;
                var scale = Math.max(0.25, Math.min(4, fitScale * mrzZoom));
                imageCanvas.width = Math.max(1, Math.round(mrzImage.naturalWidth * scale));
                imageCanvas.height = Math.max(1, Math.round(mrzImage.naturalHeight * scale));

                if (mrzSelection && oldW > 0 && oldH > 0) {
                    var sx = imageCanvas.width / oldW;
                    var sy = imageCanvas.height / oldH;
                    mrzSelection = {
                        x: mrzSelection.x * sx,
                        y: mrzSelection.y * sy,
                        w: mrzSelection.w * sx,
                        h: mrzSelection.h * sy
                    };
                }

                drawMrzImage();
                updateMrzZoomUi();
            }

            function getCanvasPoint(event) {
                var rect = imageCanvas.getBoundingClientRect();
                return {
                    x: Math.max(0, Math.min(imageCanvas.width, (event.clientX - rect.left) * imageCanvas.width / rect.width)),
                    y: Math.max(0, Math.min(imageCanvas.height, (event.clientY - rect.top) * imageCanvas.height / rect.height))
                };
            }

            function normalizeSelection(a, b) {
                var x = Math.min(a.x, b.x);
                var y = Math.min(a.y, b.y);
                var w = Math.abs(a.x - b.x);
                var h = Math.abs(a.y - b.y);
                return { x: x, y: y, w: w, h: h };
            }

            function cropSelectedMrz() {
                if (!mrzImage || !mrzSelection || mrzSelection.w < 8 || mrzSelection.h < 8) return null;

                var sx = Math.max(0, Math.round(mrzSelection.x * mrzImage.naturalWidth / imageCanvas.width));
                var sy = Math.max(0, Math.round(mrzSelection.y * mrzImage.naturalHeight / imageCanvas.height));
                var sw = Math.min(mrzImage.naturalWidth - sx, Math.round(mrzSelection.w * mrzImage.naturalWidth / imageCanvas.width));
                var sh = Math.min(mrzImage.naturalHeight - sy, Math.round(mrzSelection.h * mrzImage.naturalHeight / imageCanvas.height));
                var crop = document.createElement('canvas');
                crop.width = Math.max(1, sw);
                crop.height = Math.max(1, sh);
                crop.getContext('2d').drawImage(mrzImage, sx, sy, sw, sh, 0, 0, crop.width, crop.height);
                return crop;
            }

            function preprocessMrzCrop(crop) {
                var scale = 3;
                var prepared = document.createElement('canvas');
                prepared.width = Math.max(1, crop.width * scale);
                prepared.height = Math.max(1, crop.height * scale);
                var pctx = prepared.getContext('2d');
                pctx.fillStyle = '#ffffff';
                pctx.fillRect(0, 0, prepared.width, prepared.height);
                pctx.imageSmoothingEnabled = true;
                pctx.drawImage(crop, 0, 0, prepared.width, prepared.height);

                var img = pctx.getImageData(0, 0, prepared.width, prepared.height);
                var data = img.data;
                var total = 0;
                for (var i = 0; i < data.length; i += 4) {
                    var gray = Math.round(data[i] * .299 + data[i + 1] * .587 + data[i + 2] * .114);
                    total += gray;
                }
                var avg = total / (data.length / 4);
                var invert = avg < 110;
                var threshold = invert ? 110 : Math.max(120, Math.min(190, avg * .92));
                for (var j = 0; j < data.length; j += 4) {
                    var g = Math.round(data[j] * .299 + data[j + 1] * .587 + data[j + 2] * .114);
                    if (invert) g = 255 - g;
                    var v = g > threshold ? 255 : 0;
                    data[j] = data[j + 1] = data[j + 2] = v;
                    data[j + 3] = 255;
                }
                pctx.putImageData(img, 0, 0);
                return prepared;
            }

            function expectedMrzLineCount(prepared) {
                if (typeEl.value === 'td1') return 3;
                if (typeEl.value === 'idcard-mrz') {
                    var ratio = prepared && prepared.width ? prepared.height / prepared.width : 0;
                    return ratio > 0.20 ? 3 : 2;
                }
                if (typeEl.value === 'td2') return 2;
                if (typeEl.value === 'mrvb') return 2;
                return 2;
            }

            function splitPreparedMrzLines(prepared) {
                var count = expectedMrzLineCount(prepared);
                // Small crops such as "9505211" are a single field, not a full MRZ block.
                if (!prepared || prepared.height < 120 || count < 2) return [prepared];

                var lines = [];
                var overlap = Math.round(prepared.height * 0.035);
                for (var i = 0; i < count; i++) {
                    var y0 = Math.max(0, Math.floor(i * prepared.height / count) - overlap);
                    var y1 = Math.min(prepared.height, Math.ceil((i + 1) * prepared.height / count) + overlap);
                    var lineCanvas = document.createElement('canvas');
                    lineCanvas.width = prepared.width;
                    lineCanvas.height = Math.max(1, y1 - y0);
                    lineCanvas.getContext('2d').drawImage(prepared, 0, y0, prepared.width, lineCanvas.height, 0, 0, lineCanvas.width, lineCanvas.height);
                    lines.push(lineCanvas);
                }
                return lines;
            }

            function normalizeOcrMrz(text) {
                var raw = String(text || '')
                    .toUpperCase()
                    .replace(/[«‹<]/g, '<')
                    .replace(/[’'`]/g, '')
                    .replace(/[|]/g, 'I');

                var lines = raw.split(/\r?\n/)
                    .map(function (line) {
                        return line.replace(/[^A-Z0-9<]/g, '');
                    })
                    .filter(function (line) { return line.length >= 8; });

                if (!lines.length) {
                    var compact = raw.replace(/[^A-Z0-9<]/g, '');
                    if (compact.length >= 20) lines = [compact];
                }

                return lines.join('\n');
            }

            function normalizeOcrSmallField(text) {
                return String(text || '')
                    .toUpperCase()
                    .replace(/[«‹<]/g, '<')
                    .replace(/[’'`]/g, '')
                    .replace(/[|]/g, 'I')
                    .replace(/[^A-Z0-9<]/g, '');
            }

            function numericScore(text) {
                text = String(text || '');
                if (!text.length) return 0;
                var digits = (text.match(/[0-9]/g) || []).length;
                return digits / text.length;
            }

            function mrzCharValue(ch) {
                if (ch >= '0' && ch <= '9') return ch.charCodeAt(0) - 48;
                if (ch >= 'A' && ch <= 'Z') return ch.charCodeAt(0) - 55;
                return 0;
            }

            function mrzCheckDigit(value) {
                var weights = [7, 3, 1];
                var sum = 0;
                value = String(value || '');
                for (var i = 0; i < value.length; i++) {
                    sum += mrzCharValue(value[i]) * weights[i % 3];
                }
                return String(sum % 10);
            }

            function asMrzDigit(ch) {
                var map = { O: '0', Q: '0', D: '0', I: '1', L: '1', Z: '2', S: '5', B: '8', G: '6' };
                ch = String(ch || '').toUpperCase();
                return /[0-9]/.test(ch) ? ch : (map[ch] || ch);
            }

            function asMrzLetter(ch) {
                var map = { '0': 'O', '1': 'I', '2': 'Z', '5': 'S', '8': 'B', '6': 'G' };
                ch = String(ch || '').toUpperCase();
                return /[A-Z]/.test(ch) ? ch : (map[ch] || ch);
            }

            function fitMrzLine(line, length) {
                line = String(line || '').replace(/[^A-Z0-9<]/g, '');
                if (line.length > length) return line.substring(0, length);
                while (line.length < length) line += '<';
                return line;
            }

            function repairTd3FirstLine(line) {
                line = fitMrzLine(line, 44);
                var chars = line.split('');
                chars[0] = chars[0] === 'P' ? 'P' : asMrzLetter(chars[0]);
                chars[1] = '<';
                for (var i = 2; i <= 4; i++) chars[i] = asMrzLetter(chars[i]);

                var name = chars.slice(5).join('');
                var nameBody = name.replace(/<+$/g, '');
                if (nameBody.indexOf('<<') < 0) {
                    name = name.replace(/([A-Z]{2,})(SS|55|II|11|I1|1I)([A-Z0-9<])/, '$1<<$3');
                }
                name = name.replace(/[S5I1]{5,}$/g, function (m) { return '<'.repeat(m.length); });
                name = name.replace(/<{3,}/g, function (m) { return '<'.repeat(m.length); });

                return fitMrzLine(chars.slice(0, 5).join('') + name, 44);
            }

            function repairTd3SecondLine(line) {
                line = fitMrzLine(line, 44);
                var chars = line.split('');

                chars[9] = asMrzDigit(chars[9]);
                for (var c = 10; c <= 12; c++) chars[c] = asMrzLetter(chars[c]);
                for (var b = 13; b <= 19; b++) chars[b] = asMrzDigit(chars[b]);

                if (chars[20] !== 'M' && chars[20] !== 'F' && chars[20] !== '<') {
                    chars[20] = /[0ODQ]/.test(chars[20]) ? 'M' : asMrzLetter(chars[20]);
                    if (chars[20] !== 'M' && chars[20] !== 'F') chars[20] = '<';
                }

                for (var e = 21; e <= 27; e++) chars[e] = asMrzDigit(chars[e]);
                chars[42] = asMrzDigit(chars[42]);
                chars[43] = asMrzDigit(chars[43]);

                return chars.join('');
            }

            function repairTd3ByCheckDigits(line2) {
                var line = repairTd3SecondLine(line2);
                var chars = line.split('');

                // Nationality is not covered by TD3 check digits, so repair common OCR confusions positionally.
                for (var i = 10; i <= 12; i++) chars[i] = asMrzLetter(chars[i]);

                var docNo = chars.slice(0, 9).join('');
                if (mrzCheckDigit(docNo) !== chars[9]) chars[9] = asMrzDigit(chars[9]);

                var birth = chars.slice(13, 19).join('');
                if (mrzCheckDigit(birth) !== chars[19]) chars[19] = asMrzDigit(chars[19]);

                var expiry = chars.slice(21, 27).join('');
                if (mrzCheckDigit(expiry) !== chars[27]) chars[27] = asMrzDigit(chars[27]);

                var personal = chars.slice(28, 42).join('');
                if (mrzCheckDigit(personal) !== chars[42]) chars[42] = asMrzDigit(chars[42]);

                return chars.join('');
            }

            function repairMrzText(text) {
                var normalized = normalizeOcrMrz(text);
                var lines = normalized.split(/\n/).filter(function (line) { return line.length >= 8; });
                if (!lines.length) return normalized;

                if (lines.length === 1 && lines[0].length === 88) {
                    lines = [lines[0].substring(0, 44), lines[0].substring(44, 88)];
                }

                if (lines.length >= 2) {
                    var first = lines[0];
                    var second = lines[1];
                    if ((first[0] === 'P' || first.length >= 40) && second.length >= 40) {
                        return repairTd3FirstLine(first) + '\n' + repairTd3ByCheckDigits(second);
                    }
                }

                return normalized;
            }

            function ensureTesseract() {
                if (window.Tesseract) return Promise.resolve(window.Tesseract);
                if (tesseractPromise) return tesseractPromise;

                tesseractPromise = new Promise(function (resolve, reject) {
                    var script = document.createElement('script');
                    script.src = tesseractCdn;
                    script.async = true;
                    script.onload = function () {
                        if (window.Tesseract) resolve(window.Tesseract);
                        else reject(new Error('OCR kütüphanesi yüklenemedi.'));
                    };
                    script.onerror = function () {
                        reject(new Error('OCR kütüphanesi indirilemedi. İnternet bağlantısını kontrol edin veya MRZ metnini manuel yazın.'));
                    };
                    document.head.appendChild(script);
                });

                return tesseractPromise;
            }

            function recognizeMrzCanvas(Tesseract, canvas, pageSegMode, loggerPrefix, whitelist) {
                return Tesseract.recognize(canvas, 'eng', {
                    tessedit_char_whitelist: whitelist || 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789<',
                    tessedit_pageseg_mode: String(pageSegMode || 7),
                    preserve_interword_spaces: '1',
                    user_defined_dpi: '300',
                    logger: function (m) {
                        if (m && m.status) {
                            var progress = m.progress ? ' ' + Math.round(m.progress * 100) + '%' : '';
                            setOcrStatus((loggerPrefix || 'OCR') + ': ' + m.status + progress, 'text-info');
                        }
                    }
                });
            }

            function recognizeSingleMrzField(Tesseract, canvas) {
                return Promise.all([
                    recognizeMrzCanvas(Tesseract, canvas, 7, 'OCR tek alan', 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789<'),
                    recognizeMrzCanvas(Tesseract, canvas, 7, 'OCR rakam kontrol', '0123456789')
                ]).then(function (items) {
                    var general = normalizeOcrSmallField(items[0] && items[0].data ? items[0].data.text : '');
                    var numeric = normalizeOcrSmallField(items[1] && items[1].data ? items[1].data.text : '');

                    // If the selected field is a date/check area, digit-only OCR is often much more reliable.
                    if (numeric.length >= 4 && numeric.length >= general.length - 2 && numericScore(general) < 0.6) {
                        return { data: { text: numeric }, smallField: true };
                    }

                    return { data: { text: general || numeric }, smallField: true };
                });
            }

            function runMrzOcr() {
                var crop = cropSelectedMrz();
                if (!crop) {
                    setOcrStatus('Önce resim üzerinde MRZ satırlarını kapsayan alanı seçin.', 'text-danger');
                    return;
                }

                var prepared = preprocessMrzCrop(crop);
                ocrBtn.disabled = true;
                setOcrStatus('OCR hazırlanıyor...', 'text-info');

                ensureTesseract()
                    .then(function (Tesseract) {
                        setOcrStatus('OCR çalışıyor; MRZ satırları ayrı ayrı okunuyor...', 'text-info');
                        var lineCanvases = splitPreparedMrzLines(prepared);
                        if (lineCanvases.length > 1) {
                            return Promise.all(lineCanvases.map(function (lineCanvas, index) {
                                return recognizeMrzCanvas(Tesseract, lineCanvas, 7, 'OCR satır ' + (index + 1));
                            })).then(function (items) {
                                return {
                                    data: {
                                        text: items.map(function (item) {
                                            return item && item.data ? item.data.text : '';
                                        }).join('\n')
                                    }
                                };
                            });
                        }

                        if (prepared.height < 120) {
                            setOcrStatus('OCR çalışıyor; seçilen küçük alan tek parça okunuyor...', 'text-info');
                            return recognizeSingleMrzField(Tesseract, prepared);
                        }

                        return recognizeMrzCanvas(Tesseract, prepared, 6, 'OCR');
                    })
                    .then(function (result) {
                        var text = result && result.smallField
                            ? normalizeOcrSmallField(result.data ? result.data.text : '')
                            : repairMrzText(result && result.data ? result.data.text : '');
                        if (!text) {
                            setOcrStatus('OCR MRZ metni çıkaramadı. Seçimi daraltıp tekrar deneyin veya manuel yazın.', 'text-warning');
                            return;
                        }

                        inputEl.value = text;
                        if (!result.smallField && (typeEl.value === 'auto' || separateCheckTypes[typeEl.value])) {
                            typeEl.value = 'mrz';
                            helpEl.textContent = help.mrz;
                            updateCheckDigitVisibility();
                        }
                        if (result.smallField) {
                            setOcrStatus('Seçilen küçük alan metne aktarıldı. Tam MRZ kontrolü için tüm MRZ satırlarını seçin veya metni manuel kullanın.', 'text-success');
                        } else {
                            setOcrStatus('MRZ metni aktarıldı. Gerekirse düzeltip Hesapla düğmesine basın.', 'text-success');
                            runValidation();
                        }
                    })
                    .catch(function (error) {
                        setOcrStatus(error.message || 'OCR işlemi tamamlanamadı. MRZ metnini manuel yazabilirsiniz.', 'text-danger');
                    })
                    .finally(function () {
                        ocrBtn.disabled = !(mrzImage && mrzSelection && mrzSelection.w >= 8 && mrzSelection.h >= 8);
                    });
            }

            function runValidation() {
                var input = inputEl.value || '';
                if (!input.trim()) {
                    renderEmpty('Lütfen doğrulanacak metni girin.');
                    return;
                }

                if (typeEl.value === 'mrz'
                    || typeEl.value === 'passport-mrz'
                    || typeEl.value === 'idcard-mrz'
                    || typeEl.value === 'td1'
                    || typeEl.value === 'td2'
                    || typeEl.value === 'mrva'
                    || typeEl.value === 'mrvb') {
                    var repaired = repairMrzText(input);
                    if (repaired && repaired !== input) {
                        inputEl.value = repaired;
                        input = repaired;
                    }
                }

                runBtn.disabled = true;
                runBtn.innerHTML = '<span class="spinner-border spinner-border-sm me-1"></span> Hesaplanıyor';

                var body = new URLSearchParams();
                body.append('checkType', typeEl.value);
                body.append('input', input);
                body.append('checkDigit', checkDigitEl.value || '');

                fetch(validateUrl, {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/x-www-form-urlencoded; charset=UTF-8' },
                    body: body.toString()
                })
                    .then(function (response) {
                        if (!response.ok) throw new Error('Sunucu: ' + response.status);
                        return response.json();
                    })
                    .then(function (data) {
                        if (!data.success) throw new Error(data.error || 'Doğrulama yapılamadı.');
                        renderResult(data.validation || data.Validation);
                    })
                    .catch(function (error) {
                        resultEl.innerHTML = '<div class="alert alert-danger mb-0">' + esc(error.message) + '</div>';
                    })
                    .finally(function () {
                        runBtn.disabled = false;
                        runBtn.innerHTML = '<i class="bi bi-play-fill"></i> Hesapla';
                    });
            }

            typeEl.addEventListener('change', function () {
                helpEl.textContent = help[typeEl.value] || help.weighted;
                updateCheckDigitVisibility();
            });

            imageFileEl.addEventListener('change', function () {
                var file = imageFileEl.files && imageFileEl.files[0];
                if (!file) return;
                if (!/^image\/(png|jpeg|jpg)$/i.test(file.type)) {
                    setOcrStatus('Sadece PNG veya JPG görsel yüklenebilir.', 'text-danger');
                    imageFileEl.value = '';
                    return;
                }

                var url = URL.createObjectURL(file);
                var img = new Image();
                img.onload = function () {
                    URL.revokeObjectURL(url);
                    mrzImage = img;
                    mrzSelection = null;
                    mrzZoom = 1.9;
                    imageCanvas.classList.remove('d-none');
                    imageStageEmpty.classList.add('d-none');
                    fitMrzCanvas();
                    ocrBtn.disabled = true;
                    clearSelectionBtn.disabled = false;
                    setOcrStatus('MRZ satırlarını kapsayan alanı resim üzerinde sürükleyerek seçin.', 'text-info');
                };
                img.onerror = function () {
                    URL.revokeObjectURL(url);
                    setOcrStatus('Görsel yüklenemedi.', 'text-danger');
                };
                img.src = url;
            });

            mrzZoomRange.addEventListener('input', function () {
                mrzZoom = Math.max(0.8, Math.min(3.2, Number(mrzZoomRange.value || 190) / 100));
                fitMrzCanvas();
            });

            mrzZoomInBtn.addEventListener('click', function () {
                mrzZoom = Math.min(3.2, mrzZoom + 0.2);
                fitMrzCanvas();
            });

            mrzZoomOutBtn.addEventListener('click', function () {
                mrzZoom = Math.max(0.8, mrzZoom - 0.2);
                fitMrzCanvas();
            });

            mrzZoomFitBtn.addEventListener('click', function () {
                mrzZoom = 1;
                fitMrzCanvas();
            });

            imageCanvas.addEventListener('mousedown', function (event) {
                if (!mrzImage) return;
                var point = getCanvasPoint(event);
                mrzDrag = { start: point, end: point };
                mrzSelection = { x: point.x, y: point.y, w: 1, h: 1 };
                drawMrzImage();
                event.preventDefault();
            });

            imageCanvas.addEventListener('mousemove', function (event) {
                if (!mrzDrag) return;
                mrzDrag.end = getCanvasPoint(event);
                mrzSelection = normalizeSelection(mrzDrag.start, mrzDrag.end);
                drawMrzImage();
            });

            document.addEventListener('mouseup', function () {
                if (!mrzDrag) return;
                mrzDrag = null;
                var valid = mrzSelection && mrzSelection.w >= 8 && mrzSelection.h >= 8;
                ocrBtn.disabled = !valid;
                if (valid) {
                    setOcrStatus('Seçim hazır. OCR ile okumak için düğmeye basın.', 'text-info');
                } else {
                    mrzSelection = null;
                    drawMrzImage();
                    setOcrStatus('Seçim çok küçük. MRZ satırlarını kapsayan alanı yeniden seçin.', 'text-warning');
                }
            });

            window.addEventListener('resize', function () {
                fitMrzCanvas();
            });

            ocrBtn.addEventListener('click', runMrzOcr);
            clearSelectionBtn.addEventListener('click', function () {
                mrzSelection = null;
                drawMrzImage();
                ocrBtn.disabled = true;
                setOcrStatus(mrzImage ? 'MRZ alanını yeniden seçebilirsiniz.' : 'Görsel yükleyin.', 'text-info');
            });

            inputEl.addEventListener('input', function () {
                var compact = (inputEl.value || '').replace(/\D/g, '');
                var onlyDigits = compact.length === (inputEl.value || '').replace(/\s/g, '').length;
                if (compact.length === 11 && onlyDigits && typeEl.value === 'auto') {
                    typeEl.value = 'tckn';
                    helpEl.textContent = help.tckn;
                    updateCheckDigitVisibility();
                }
            });

            if (checkDigitEl) {
                checkDigitEl.addEventListener('input', function () {
                    checkDigitEl.value = (checkDigitEl.value || '').replace(/\D/g, '').slice(0, 1);
                });
            }

            runBtn.addEventListener('click', runValidation);
            clearBtn.addEventListener('click', function () {
                inputEl.value = '';
                checkDigitEl.value = '';
                renderEmpty('Hesaplama sonucu burada gösterilecek.');
                inputEl.focus();
            });
            inputEl.addEventListener('keydown', function (event) {
                if ((event.ctrlKey || event.metaKey) && event.key === 'Enter') {
                    runValidation();
                }
            });

            updateCheckDigitVisibility();
            updateMrzZoomUi();
        })();