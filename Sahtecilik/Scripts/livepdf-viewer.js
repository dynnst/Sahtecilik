(function () {
    'use strict';

    var sessionId = '', dpi = 150, analyze = false, obs = null;
    var resizeListeners = []; // temizlik için

    var dropZone = document.getElementById('dropZone');
    var fileInput = document.getElementById('pdfFileInput');
    var selectedFileDiv = document.getElementById('selectedFileName');
    var fileNameLabel = document.getElementById('fileNameLabel');
    var urlInput = document.getElementById('pdfUrlInput');
    var dpiSel = document.getElementById('dpiSelector');
    var btnLoad = document.getElementById('btnLoadPdf');
    var chkA = document.getElementById('chkAnalyze');
    var chkHeat = document.getElementById('chkHeatmap');
    var chkOcr = document.getElementById('chkOcr');
    var loading = document.getElementById('pdfLoading');
    var errBox = document.getElementById('pdfError');
    var pCount = document.getElementById('pdfPageCount');
    var cont = document.getElementById('pdfContainer');

    var selectedFile = null;

    // Dosya Seçim & Sürükle Bırak Olayları
    if (dropZone && fileInput) {
        dropZone.addEventListener('click', function () {
            fileInput.click();
        });

        fileInput.addEventListener('change', function (e) {
            if (e.target.files && e.target.files.length > 0) {
                setFile(e.target.files[0]);
            }
        });

        dropZone.addEventListener('dragover', function (e) {
            e.preventDefault();
            dropZone.classList.add('bg-white');
        });

        dropZone.addEventListener('dragleave', function (e) {
            e.preventDefault();
            dropZone.classList.remove('bg-white');
        });

        dropZone.addEventListener('drop', function (e) {
            e.preventDefault();
            dropZone.classList.remove('bg-white');
            if (e.dataTransfer && e.dataTransfer.files && e.dataTransfer.files.length > 0) {
                var f = e.dataTransfer.files[0];
                if (f.name.toLowerCase().endsWith('.pdf') || f.type === 'application/pdf') {
                    setFile(f);
                } else {
                    alert('Lütfen yalnızca PDF dosyası seçin.');
                }
            }
        });
    }

    function setFile(f) {
        selectedFile = f;
        if (fileNameLabel && selectedFileDiv) {
            fileNameLabel.textContent = f.name + ' (' + (f.size / (1024 * 1024)).toFixed(2) + ' MB)';
            selectedFileDiv.classList.remove('d-none');
        }
    }

    var config = window.__livePdfConfig || {};
    if (!config.initUrl || !config.pageUrl || !config.analyzeUrl) {
        showErr('LivePdfViewer yapılandırması eksik. Sayfayı yenileyin.');
        return;
    }

    btnLoad.addEventListener('click', function () {
        var activeTab = document.querySelector('#pills-tab .nav-link.active');
        var isFileMode = activeTab && activeTab.id === 'tab-file';
        var url = urlInput ? urlInput.value.trim() : '';

        var fd = new FormData();

        if (isFileMode) {
            if (!selectedFile) {
                alert('Lütfen bir PDF dosyası seçin veya sürükleyip bırakın.');
                return;
            }
            fd.append('pdfFile', selectedFile);
        } else {
            if (!url) {
                alert('Lütfen geçerli bir PDF bağlantı adresi girin.');
                return;
            }
            fd.append('pdfUrl', url);
        }

        dpi = dpiSel ? dpiSel.value : 150;
        analyze = chkA ? chkA.checked : false;

        loading.classList.remove('d-none');
        errBox.classList.add('d-none');
        cont.classList.add('d-none');
        cont.innerHTML = '';
        pCount.classList.add('d-none');

        // Önceki resize listener'ları temizle
        resizeListeners.forEach(function (fn) {
            window.removeEventListener('resize', fn);
        });
        resizeListeners = [];

        if (obs) { obs.disconnect(); obs = null; }

        fetch(config.initUrl, { method: 'POST', body: fd })
            .then(readJsonResponse)
            .then(function (d) {
                loading.classList.add('d-none');
                if (!d.success) { showErr(d.error || 'PDF oturumu başlatılamadı.'); return; }

                sessionId = d.sessionId;
                pCount.innerHTML = '<i class="bi bi-file-earmark-check-fill me-1"></i> ' + d.totalPages + ' sayfalık PDF RAM belleğe alındı. Diske yazılmadan canlı işleniyor.';
                pCount.classList.remove('d-none');
                cont.classList.remove('d-none');
                cont.classList.add('d-flex');
                buildSkeletons(d.totalPages);
            })
            .catch(function (e) {
                loading.classList.add('d-none');
                showErr(e && e.message ? e.message : 'Bağlantı hatası.');
            });
    });

    function buildSkeletons(total) {
        obs = new IntersectionObserver(function (entries) {
            entries.forEach(function (e) {
                if (e.isIntersecting && !e.target.dataset.loaded) {
                    e.target.dataset.loaded = '1';
                    loadPage(e.target, parseInt(e.target.dataset.idx, 10));
                    obs.unobserve(e.target);
                }
            });
        }, { rootMargin: '400px', threshold: 0.05 });

        for (var i = 0; i < total; i++) {
            var c = document.createElement('div');
            c.className = 'card shadow border-0 rounded-4 w-100 position-relative';
            c.style.maxWidth = '960px';
            c.dataset.idx = i;
            c.innerHTML = '<div class="card-body text-center py-5"><div class="spinner-border text-secondary" role="status"></div>'
                + '<p class="mt-2 text-muted fw-semibold">Sayfa ' + (i + 1) + ' hazırlanıyor...</p></div>';
            cont.appendChild(c);
            obs.observe(c);
        }
    }

    function loadPage(card, idx) {
        var action = analyze ? config.analyzeUrl : config.pageUrl;
        fetch(action + '?sessionId=' + encodeURIComponent(sessionId) + '&pageIndex=' + idx + '&dpi=' + dpi)
            .then(readJsonResponse)
            .then(function (data) {
                if (!data.success) {
                    card.innerHTML = '<div class="alert alert-danger m-4 rounded-3">Sayfa ' + (idx + 1) + ' yüklenemedi: ' + esc(data.error) + '</div>';
                    return;
                }
                if (analyze) renderAnalyzed(card, data);
                else renderSimple(card, data);
            })
            .catch(function (e) {
                card.innerHTML = '<div class="alert alert-danger m-4 rounded-3">Sayfa ' + (idx + 1) + ' hata: ' + esc(e.message || 'Ağ hatası.') + '</div>';
            });
    }

    function readJsonResponse(r) {
        var contentType = (r.headers.get('content-type') || '').toLowerCase();
        if (!r.ok) throw new Error('Sunucu hatası: ' + r.status);
        if (contentType.indexOf('application/json') === -1) {
            return r.text().then(function (t) {
                throw new Error('JSON bekleniyordu fakat farklı bir yanıt döndü: ' + t.substring(0, 120));
            });
        }
        return r.json();
    }

    function renderSimple(card, d) {
        card.innerHTML = '<span class="badge bg-dark position-absolute top-0 start-0 m-2 fs-6 px-3 py-2 rounded-pill">Sayfa ' + d.page + '</span>'
            + '<img src="' + d.base64 + '" class="card-img-top w-100 d-block" style="background:#fff" alt="Sayfa ' + d.page + '"/>';
    }

    function renderAnalyzed(card, d) {
        var pid = 'p' + d.page;
        card.innerHTML =
            '<span class="badge bg-dark position-absolute top-0 start-0 m-2 fs-6 px-3 py-2 rounded-pill" style="z-index:5">Sayfa ' + d.page + '</span>'
            + '<span class="badge bg-' + d.riskBadge + ' position-absolute top-0 end-0 m-2 fs-6 px-3 py-2 rounded-pill" style="z-index:5">'
            + esc(d.riskLabel || riskFallback(d.riskBadge, d.overallRisk)) + '</span>'
            + '<div class="position-relative" style="line-height:0">'
            + '<img id="img-' + pid + '" src="' + d.base64 + '" class="w-100 d-block" style="background:#fff" alt="Sayfa ' + d.page + '"/>'
            + '<canvas id="cvs-' + pid + '" class="position-absolute top-0 start-0 w-100 h-100" style="pointer-events:none;z-index:4;"></canvas>'
            + '</div>'
            + buildPanel(d);

        var img = document.getElementById('img-' + pid);
        var cvs = document.getElementById('cvs-' + pid);
        var resizeHandler = function () { drawOverlay(); };

        function drawOverlay() {
            if (!img || !cvs) return;
            if (img.offsetWidth === 0 || img.offsetHeight === 0) return;
            cvs.width = img.offsetWidth;
            cvs.height = img.offsetHeight;
            var sx = img.offsetWidth / img.naturalWidth;
            var sy = img.offsetHeight / img.naturalHeight;
            var ctx = cvs.getContext('2d');
            ctx.clearRect(0, 0, cvs.width, cvs.height);

            if (chkHeat && chkHeat.checked) {
                (d.heatmap || []).forEach(function (h) {
                    ctx.fillStyle = h.color;
                    ctx.fillRect(h.x * sx, h.y * sy, h.w * sx, (h.h || h.h2 || 0) * sy);
                });
            }

            (d.suspiciousRegions || []).forEach(function (r) {
                var col = r.heatmapColor || '#ef4444';
                ctx.strokeStyle = col.replace(/[\d.]+\)$/, '0.9)');
                ctx.lineWidth = 2;
                ctx.setLineDash([6, 3]);
                ctx.strokeRect(r.x * sx, r.y * sy, r.width * sx, r.height * sy);
                ctx.fillStyle = col;
                ctx.fillRect(r.x * sx, r.y * sy, r.width * sx, r.height * sy);
                ctx.setLineDash([]);
                ctx.fillStyle = 'rgba(0,0,0,0.75)';
                ctx.fillRect(r.x * sx, r.y * sy, r.width * sx, 16);
                ctx.fillStyle = '#fff';
                ctx.font = 'bold 10px sans-serif';
                ctx.fillText(r.label + ' (' + r.riskScore.toFixed(0) + '%)', r.x * sx + 3, r.y * sy + 12);
            });

            if (chkOcr && chkOcr.checked) {
                (d.ocrBlocks || []).forEach(function (b) {
                    ctx.strokeStyle = 'rgba(59,130,246,.6)';
                    ctx.lineWidth = 1;
                    ctx.setLineDash([3, 2]);
                    ctx.strokeRect(b.x * sx, b.y * sy, b.width * sx, b.height * sy);
                    ctx.setLineDash([]);
                    ctx.fillStyle = 'rgba(59,130,246,.85)';
                    ctx.font = '9px sans-serif';
                    ctx.fillText(b.text + ' (' + b.confidence.toFixed(0) + '%)', b.x * sx + 3, b.y * sy + 11);
                });
            }
        }

        if (img.complete) drawOverlay();
        else img.addEventListener('load', drawOverlay);

        window.addEventListener('resize', resizeHandler);
        resizeListeners.push(resizeHandler);
        setTimeout(drawOverlay, 50);
    }

    function buildPanel(d) {
        var confColor = d.confidenceLevel >= 70 ? 'success' : d.confidenceLevel >= 45 ? 'warning' : 'secondary';
        var confBar = '<div class="mb-2 small"><strong>Analiz Güveni:</strong> '
            + '<div class="progress" style="height:8px;border-radius:4px;"><div class="progress-bar bg-' + confColor + '" style="width:' + d.confidenceLevel + '%"></div></div>'
            + '<span class="text-muted">' + d.confidenceLevel.toFixed(1) + '%</span>'
            + ' &nbsp; <strong>Manipülasyon Olasılığı:</strong> '
            + '<span class="badge bg-' + (d.manipulationProb > 60 ? 'danger' : d.manipulationProb > 30 ? 'warning text-dark' : 'success') + '">'
            + d.manipulationProb.toFixed(1) + '%</span>'
            + ' &nbsp; <span class="text-muted small"><i class="bi bi-stopwatch"></i> ' + d.analysisDurationMs + 'ms</span>'
            + '</div>';

        var metricsHtml = (d.metrics || []).map(function (m) {
            var bc = m.rawScore >= 70 ? 'success' : m.rawScore >= 45 ? 'warning' : 'danger';
            return '<tr><td class="small">' + esc(m.name) + '</td>'
                + '<td><div class="progress" style="height:5px;width:70px"><div class="progress-bar bg-' + bc + '" style="width:' + m.rawScore + '%"></div></div></td>'
                + '<td><span class="badge bg-' + bc + (bc === 'warning' ? ' text-dark' : '') + '">' + m.rawScore.toFixed(1) + '%</span></td>'
                + '<td class="small text-muted">' + esc(m.interpretation || '') + '</td></tr>';
        }).join('');

        var findings = (d.findings || []).map(function (f) {
            var icon = f.indexOf('UYARI') >= 0 ? 'bi-exclamation-triangle-fill text-danger'
                : f.indexOf('NOT') >= 0 ? 'bi-info-circle text-info'
                    : 'bi-dot text-muted';
            return '<li class="small"><i class="bi ' + icon + ' me-1"></i>' + esc(f) + '</li>';
        }).join('');

        return '<div class="card-footer bg-dark bg-opacity-10 p-3 rounded-bottom-4">'
            + confBar
            + '<div class="row g-2 mt-1">'
            + '<div class="col-md-6"><p class="fw-semibold small mb-1"><i class="bi bi-bar-chart-line"></i> Metrik Detayları</p>'
            + '<table class="table table-sm table-borderless mb-0 align-middle small"><tbody>' + metricsHtml + '</tbody></table></div>'
            + '<div class="col-md-6"><p class="fw-semibold small mb-1"><i class="bi bi-search"></i> Adli Bulgular</p>'
            + '<ul class="ps-3 mb-0">' + (findings || '<li class="small text-success"><i class="bi bi-shield-check me-1"></i>Anomali sinyali tespit edilmedi.</li>') + '</ul></div>'
            + '</div></div>';
    }

    function riskFallback(badge, score) {
        if (badge === 'success') return 'Düşük Risk (' + (score || 0).toFixed(1) + '%)';
        if (badge === 'warning') return 'Orta Risk (' + (score || 0).toFixed(1) + '%)';
        return 'Yüksek Risk (' + (score || 0).toFixed(1) + '%)';
    }

    function showErr(msg) {
        errBox.innerHTML = '<i class="bi bi-x-octagon me-1"></i> ' + esc(msg);
        errBox.classList.remove('d-none');
    }

    function esc(s) {
        return String(s == null ? '' : s)
            .replace(/&/g, '&amp;')
            .replace(/</g, '&lt;')
            .replace(/>/g, '&gt;');
    }
})();