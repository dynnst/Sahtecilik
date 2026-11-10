const fs = require('fs');
const path = 'C:\\Users\\fb\\source\\repos\\GZPCEZA\\gzpegm\\Views\\Course\\Details.cshtml';

let content = fs.readFileSync(path, 'utf8');

// ============================================================
// 1. ADD CSS STYLES
// ============================================================
const cssAnchor = '/* 🛂 MODÜL 3: HUDUT MASASI 15s KARAR SİMÜLATÖRÜ STILLERI */';

const newCss = `        /* ---------------------------------------------------- */
        /* ⚖️ ADLİ MUKAYESE & YAN YANA KARŞILAŞTIRMA MASASI STILLERI */
        /* ---------------------------------------------------- */
        .forgery-student-marker {
            position: absolute;
            width: 38px;
            height: 38px;
            transform: translate(-50%, -50%);
            z-index: 28;
            pointer-events: none;
            display: flex;
            align-items: center;
            justify-content: center;
            animation: studentMarkerBounce 0.4s ease-out;
        }
        .forgery-student-marker.correct .marker-circle {
            background: rgba(16, 185, 129, 0.4);
            border: 2px solid #10b981;
            box-shadow: 0 0 15px #10b981;
            color: #10b981;
        }
        .forgery-student-marker.wrong .marker-circle {
            background: rgba(239, 68, 68, 0.4);
            border: 2px solid #ef4444;
            box-shadow: 0 0 15px #ef4444;
            color: #ef4444;
        }
        .forgery-student-marker .marker-circle {
            width: 32px;
            height: 32px;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 13px;
        }
        .forgery-student-marker .marker-label {
            position: absolute;
            top: -24px;
            white-space: nowrap;
            font-size: 10px;
            font-weight: 700;
            padding: 2px 6px;
            border-radius: 4px;
            letter-spacing: 0.5px;
            text-transform: uppercase;
        }
        .forgery-student-marker.correct .marker-label {
            background: #10b981;
            color: #071739;
        }
        .forgery-student-marker.wrong .marker-label {
            background: #ef4444;
            color: #ffffff;
        }

        @@keyframes studentMarkerBounce {
            0% { transform: translate(-50%, -50%) scale(0.3); opacity: 0; }
            70% { transform: translate(-50%, -50%) scale(1.15); opacity: 1; }
            100% { transform: translate(-50%, -50%) scale(1.0); opacity: 1; }
        }

        .forgery-target-zone.revealed-hint {
            border: 2px dashed #f59e0b !important;
            background: rgba(245, 158, 11, 0.25) !important;
            box-shadow: 0 0 25px #f59e0b, inset 0 0 12px rgba(245, 158, 11, 0.35) !important;
            opacity: 1 !important;
            animation: targetFoundPulse 1.2s infinite alternate;
        }
        .forgery-target-label {
            position: absolute;
            bottom: -22px;
            left: 50%;
            transform: translateX(-50%);
            white-space: nowrap;
            font-size: 10px;
            font-weight: 700;
            padding: 2px 6px;
            border-radius: 4px;
            background: #f59e0b;
            color: #000;
            text-transform: uppercase;
            pointer-events: none;
            box-shadow: 0 2px 6px rgba(0,0,0,0.6);
        }

        /* Yan Yana Karşılaştırma Masası Kartı */
        .forensic-comparison-card {
            background: rgba(7, 15, 33, 0.95);
            border: 2px solid #f59e0b;
            border-radius: 16px;
            box-shadow: 0 20px 50px rgba(0, 0, 0, 0.8), inset 0 0 30px rgba(245, 158, 11, 0.1);
            backdrop-filter: blur(12px);
            margin-top: 20px;
        }
        .forensic-crop-viewer {
            width: 100%;
            height: 180px;
            background-color: #000;
            background-repeat: no-repeat;
            background-size: 450% 450%;
            border-radius: 10px;
            position: relative;
            overflow: hidden;
            box-shadow: inset 0 0 25px rgba(0, 0, 0, 0.9);
            transition: background-position 0.2s ease;
        }
        .forensic-crop-viewer::after {
            content: '';
            position: absolute;
            inset: 0;
            border: 1px solid rgba(255, 255, 255, 0.2);
            border-radius: 10px;
            pointer-events: none;
        }
        .forensic-crop-crosshair {
            position: absolute;
            top: 50%;
            left: 50%;
            transform: translate(-50%, -50%);
            width: 28px;
            height: 28px;
            pointer-events: none;
        }
        .forensic-crop-crosshair::before,
        .forensic-crop-crosshair::after {
            content: '';
            position: absolute;
            background: rgba(255, 255, 255, 0.8);
        }
        .forensic-crop-crosshair::before {
            top: 13px; left: 0; right: 0; height: 2px;
        }
        .forensic-crop-crosshair::after {
            left: 13px; top: 0; bottom: 0; width: 2px;
        }

        /* Spektral Karşılaştırma Masası (Modül 2) */
        .spectral-comparison-view {
            background: #000;
            border: 2px solid #38bdf8;
            border-radius: 14px;
            overflow: hidden;
            position: relative;
            height: 260px;
        }
        .spectral-comparison-view img {
            width: 100%;
            height: 100%;
            object-fit: contain;
        }

        /* Hudut Karar Kıyaslama Masası (Modül 3) */
        .booth-comparison-col {
            border-radius: 12px;
            padding: 14px;
            background: rgba(255, 255, 255, 0.04);
            border: 1.5px solid rgba(255, 255, 255, 0.12);
        }
        .booth-comparison-col.correct {
            border-color: #10b981;
            background: rgba(16, 185, 129, 0.1);
        }
        .booth-comparison-col.wrong {
            border-color: #ef4444;
            background: rgba(239, 68, 68, 0.1);
        }

        ` + cssAnchor;

content = content.replace(cssAnchor, newCss);

// ============================================================
// 2. MODÜL 1 HTML: ADD COMPARISON SECTION & SCROLL BUTTON
// ============================================================
const mod1ButtonAnchor = `<button type="button" class="btn btn-warning btn-block font-weight-bold py-2" id="btnActionNextCase">`;
const mod1ButtonReplace = `<button type="button" class="btn btn-sm btn-outline-info btn-block mb-2 font-weight-bold d-none" id="btnScrollToForgeryCmp">
                                    <i class="fas fa-balance-scale mr-1"></i> Yan Yana Kıyaslamayı Gör
                                </button>
                                <button type="button" class="btn btn-warning btn-block font-weight-bold py-2" id="btnActionNextCase">`;

content = content.replace(mod1ButtonAnchor, mod1ButtonReplace);

const mod1SectionAnchor = `                <!-- Sahtecilik Avcısı Başarı Bannerı -->
                <div id="forgeryWinBanner"`;

const mod1ComparisonHtml = `                <!-- YAN YANA ADLİ KARŞILAŞTIRMA & FARK ANALİZ MASASI -->
                <div id="forgeryComparisonSection" class="forensic-comparison-card p-3 p-md-4 mt-4 d-none animate__animated animate__fadeIn">
                    <div class="d-flex flex-wrap align-items-center justify-content-between mb-3 border-bottom pb-2">
                        <div class="d-flex align-items-center">
                            <span class="badge badge-warning text-dark font-weight-bold px-2 py-1 mr-2">
                                <i class="fas fa-balance-scale mr-1"></i> ADLİ MUKAYESE &amp; FARK ANALİZİ
                            </span>
                            <span class="text-white font-weight-bold small">Öğrenci Yanıtı ile Orijinal Numune Kıyaslama Masası</span>
                        </div>
                        <div class="mt-2 mt-sm-0">
                            <button type="button" class="btn btn-xs btn-outline-warning mr-2" id="btnRetryCurrentCase">
                                <i class="fas fa-redo mr-1"></i> Bu Vakayı Tekrar Dene
                            </button>
                            <button type="button" class="btn btn-xs btn-warning text-dark font-weight-bold" id="btnContinueNextCase">
                                <i class="fas fa-arrow-right mr-1"></i> Sonraki Vaka
                            </button>
                        </div>
                    </div>

                    <!-- 3'LÜ YAN YANA BÜYÜTÜLMÜŞ ADLİ KARŞILAŞTIRMA PENCERELERİ -->
                    <div class="row g-3">
                        <!-- 1. PENCERE: ÖĞRENCİNİN İŞARETLEDİĞİ ALAN -->
                        <div class="col-md-4 col-12 mb-3 mb-md-0">
                            <div class="p-3 rounded h-100" style="background: rgba(0,0,0,0.5); border: 1.5px solid rgba(239, 68, 68, 0.4);" id="cmpStudentBox">
                                <div class="d-flex align-items-center justify-content-between mb-2">
                                    <span class="badge badge-secondary" id="cmpStudentBadge"><i class="fas fa-crosshairs mr-1"></i> Sizin İşaretiniz</span>
                                    <span class="small font-weight-bold text-danger" id="cmpStudentStatus">Hatalı Bölge</span>
                                </div>
                                <div class="forensic-crop-viewer mb-2" id="cmpStudentCrop" style="border: 2px solid #ef4444;">
                                    <div class="forensic-crop-crosshair"></div>
                                    <span class="badge badge-dark position-absolute" style="bottom: 6px; left: 6px; font-size: 10px; opacity: 0.85;">4x Büyütme</span>
                                </div>
                                <div class="small text-white-50" id="cmpStudentDesc">
                                    İşaretlediğiniz alanda herhangi bir mekanik silinti, sahte mürekkep veya dikiş tahrifatı bulunmamaktadır.
                                </div>
                            </div>
                        </div>

                        <!-- 2. PENCERE: ŞÜPHELİ BELGEDEKİ GERÇEK TAHRİFAT ALANI -->
                        <div class="col-md-4 col-12 mb-3 mb-md-0">
                            <div class="p-3 rounded h-100" style="background: rgba(0,0,0,0.5); border: 1.5px solid rgba(245, 158, 11, 0.5);" id="cmpSuspectBox">
                                <div class="d-flex align-items-center justify-content-between mb-2">
                                    <span class="badge badge-warning text-dark font-weight-bold"><i class="fas fa-exclamation-triangle mr-1"></i> Gerçek Tahrifat Alanı</span>
                                    <span class="small font-weight-bold text-warning">Şüpheli Bölge</span>
                                </div>
                                <div class="forensic-crop-viewer mb-2" id="cmpSuspectCrop" style="border: 2px solid #f59e0b;">
                                    <div class="forensic-crop-crosshair"></div>
                                    <span class="badge badge-dark position-absolute" style="bottom: 6px; left: 6px; font-size: 10px; opacity: 0.85;">4x Büyütme</span>
                                </div>
                                <div class="small text-white" id="cmpSuspectDesc" style="line-height: 1.4;">
                                    Tahrifatın bulunduğu asıl nokta.
                                </div>
                            </div>
                        </div>

                        <!-- 3. PENCERE: PRADO ORİJİNAL NUMUNE STANDARDI -->
                        <div class="col-md-4 col-12">
                            <div class="p-3 rounded h-100" style="background: rgba(0,0,0,0.5); border: 1.5px solid rgba(16, 185, 129, 0.5);" id="cmpRefBox">
                                <div class="d-flex align-items-center justify-content-between mb-2">
                                    <span class="badge badge-success"><i class="fas fa-shield-alt mr-1"></i> PRADO Orijinal Standart</span>
                                    <span class="small font-weight-bold text-success">Referans Numune</span>
                                </div>
                                <div class="forensic-crop-viewer mb-2" id="cmpRefCrop" style="border: 2px solid #10b981;">
                                    <div class="forensic-crop-crosshair"></div>
                                    <span class="badge badge-dark position-absolute" style="bottom: 6px; left: 6px; font-size: 10px; opacity: 0.85;">4x Büyütme</span>
                                </div>
                                <div class="small text-white-50" id="cmpRefDesc" style="line-height: 1.4;">
                                    Orijinal belgede yer alan güvenlik standardı.
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- ADLİ FARK VE DERS ÇIKARIMI RAPORU -->
                    <div class="mt-3 p-3 rounded" style="background: rgba(15, 23, 42, 0.85); border-left: 4px solid #f59e0b;">
                        <div class="row align-items-center">
                            <div class="col-lg-9 col-md-8">
                                <div class="font-weight-bold text-warning small mb-1">
                                    <i class="fas fa-graduation-cap mr-1"></i> ADLİ FARK &amp; UZMAN TESPİT BRİFİ:
                                </div>
                                <div class="text-white small" id="cmpDifferenceExplanation" style="line-height: 1.5;">
                                    <!-- Dinamik Fark Açıklaması -->
                                </div>
                            </div>
                            <div class="col-lg-3 col-md-4 text-md-right mt-2 mt-md-0">
                                <button type="button" class="btn btn-sm btn-outline-info font-weight-bold btn-block" id="btnOpenCmpFullscreen">
                                    <i class="fas fa-search-plus mr-1"></i> Mikroskopta İncele
                                </button>
                            </div>
                        </div>
                    </div>
                </div>

` + mod1SectionAnchor;

content = content.replace(mod1SectionAnchor, mod1ComparisonHtml);

// ============================================================
// 3. MODÜL 2 HTML: ADD HUD BUTTONS & COMPARISON SECTION
// ============================================================
const mod2HudAnchor = `<button type="button" class="btn btn-sm btn-outline-info font-weight-bold px-3" id="btnResetUv">
                            <i class="fas fa-redo mr-1"></i> Sıfırla
                        </button>`;

const mod2HudReplace = `<button type="button" class="btn btn-sm btn-outline-info font-weight-bold px-3" id="btnResetUv">
                            <i class="fas fa-redo mr-1"></i> Sıfırla
                        </button>
                        <button type="button" class="btn btn-sm btn-info font-weight-bold px-3 ml-2" id="btnToggleUvComparison">
                            <i class="fas fa-columns mr-1"></i> Spektral Yan Yana Kıyasla
                        </button>
                        <button type="button" class="btn btn-sm btn-outline-warning font-weight-bold px-3 ml-2" id="btnRevealAllUv" title="Bulamadığınız tüm gizli emareleri ve UV reaksiyonlarını açığa çıkarın">
                            <i class="fas fa-eye mr-1"></i> Tüm Emareleri Göster
                        </button>`;

content = content.replace(mod2HudAnchor, mod2HudReplace);

const mod2SectionAnchor = `                <!-- UV Başarı Kartı -->
                <div id="uvWinBanner"`;

const mod2ComparisonHtml = `                <!-- SPEKTRAL YAN YANA KIYASLAMA MASASI (VIS vs 365nm UV) -->
                <div id="uvComparisonSection" class="forensic-comparison-card p-3 p-md-4 mt-4 d-none animate__animated animate__fadeIn">
                    <div class="d-flex flex-wrap align-items-center justify-content-between mb-3 border-bottom pb-2">
                        <div class="d-flex align-items-center">
                            <span class="badge badge-info text-dark font-weight-bold px-2 py-1 mr-2">
                                <i class="fas fa-lightbulb mr-1"></i> SPEKTRAL MUKAYESE
                            </span>
                            <span class="text-white font-weight-bold small">Görünür Işık (VIS) ve 365 nm UV Floresan Yan Yana Analizi</span>
                        </div>
                        <button type="button" class="btn btn-xs btn-outline-light" id="btnCloseUvComparison">
                            <i class="fas fa-times mr-1"></i> Kapat
                        </button>
                    </div>

                    <!-- SOL VE SAĞ İKİ TAM SPEKTRAL GÖRÜNÜM -->
                    <div class="row g-3 mb-3">
                        <!-- SOL: GÖRÜNÜR IŞIK (VIS) -->
                        <div class="col-md-6 col-12 mb-3 mb-md-0">
                            <div class="p-3 rounded h-100" style="background: rgba(0,0,0,0.6); border: 1.5px solid rgba(255, 255, 255, 0.2);">
                                <div class="d-flex align-items-center justify-content-between mb-2">
                                    <span class="badge badge-light text-dark font-weight-bold"><i class="fas fa-sun mr-1"></i> Görünür Işık (VIS - Günışığı)</span>
                                    <span class="small text-white-50">Çıplak Gözle Bakış</span>
                                </div>
                                <div class="spectral-comparison-view mb-2">
                                    <img src="" id="cmpUvVisImg" alt="Görünür Işık" />
                                    <div class="position-absolute" style="bottom: 8px; left: 8px; background: rgba(0,0,0,0.7); padding: 2px 8px; border-radius: 4px; font-size: 11px; color: #fff;">
                                        <i class="fas fa-eye-slash text-warning mr-1"></i> UV Emareler Görünmez
                                    </div>
                                </div>
                                <small class="text-white-50 d-block">
                                    Normal gün ışığında pasaport kağıdı ve polikarbonat katman üzerindeki optik değişken ve floresan güvenlik unsurları çıplak gözle görülemez.
                                </small>
                            </div>
                        </div>

                        <!-- SAĞ: 365 NM ULTRAVİYOLE FLORESAN -->
                        <div class="col-md-6 col-12">
                            <div class="p-3 rounded h-100" style="background: rgba(0,0,0,0.6); border: 1.5px solid rgba(56, 189, 248, 0.5);">
                                <div class="d-flex align-items-center justify-content-between mb-2">
                                    <span class="badge badge-info text-dark font-weight-bold"><i class="fas fa-fingerprint mr-1"></i> 365 nm UV Floresan Katmanı</span>
                                    <span class="small font-weight-bold text-info">Kriminal Spektrum</span>
                                </div>
                                <div class="spectral-comparison-view mb-2" style="border-color: #a855f7;">
                                    <img src="" id="cmpUvReactImg" alt="365 nm UV" />
                                    <div class="position-absolute" style="bottom: 8px; left: 8px; background: rgba(0,0,0,0.7); padding: 2px 8px; border-radius: 4px; font-size: 11px; color: #38bdf8;">
                                        <i class="fas fa-check-circle mr-1"></i> 3 Gizli Emare Işıldıyor
                                    </div>
                                </div>
                                <small class="text-white-50 d-block">
                                    365 nm UVA dalga boyunda organik pigmentler fotolüminesans reaksiyonu verir; arma, güvenlik lifleri ve giljoş desenleri parlak ışıma yapar.
                                </small>
                            </div>
                        </div>
                    </div>

                    <!-- 3 GÜVENLİK EMARESİ ÖĞRENCİ ANALİZ TABLOSU -->
                    <div class="row g-2">
                        <div class="col-md-4 col-12">
                            <div class="p-2 rounded border border-secondary" style="background: rgba(0,0,0,0.4);" id="cmpUvCard1">
                                <div class="d-flex align-items-center justify-content-between mb-1">
                                    <strong class="text-white small">1. Gizli Devlet Arması</strong>
                                    <span class="badge badge-secondary" id="cmpUvSpotBadge1">Bulunamadı</span>
                                </div>
                                <p class="text-white-50 small mb-1" style="font-size: 11px;">
                                    Normal ışıkta renksiz polimer tabakası, 365 nm UV altında sarı-yeşil floresan arma olarak belirir.
                                </p>
                                <button type="button" class="btn btn-xs btn-outline-info btn-block btn-goto-spot" data-spot="1">
                                    <i class="fas fa-crosshairs mr-1"></i> Masada Odaklan
                                </button>
                            </div>
                        </div>
                        <div class="col-md-4 col-12">
                            <div class="p-2 rounded border border-secondary" style="background: rgba(0,0,0,0.4);" id="cmpUvCard2">
                                <div class="d-flex align-items-center justify-content-between mb-1">
                                    <strong class="text-white small">2. Güvenlik Lifleri</strong>
                                    <span class="badge badge-secondary" id="cmpUvSpotBadge2">Bulunamadı</span>
                                </div>
                                <p class="text-white-50 small mb-1" style="font-size: 11px;">
                                    Kağıt hamuruna rastgele gömülüdür; UV altında kırmızı ve mavi renklerde çift dalga boyu yayar.
                                </p>
                                <button type="button" class="btn btn-xs btn-outline-info btn-block btn-goto-spot" data-spot="2">
                                    <i class="fas fa-crosshairs mr-1"></i> Masada Odaklan
                                </button>
                            </div>
                        </div>
                        <div class="col-md-4 col-12">
                            <div class="p-2 rounded border border-secondary" style="background: rgba(0,0,0,0.4);" id="cmpUvCard3">
                                <div class="d-flex align-items-center justify-content-between mb-1">
                                    <strong class="text-white small">3. Reaktif Hat &amp; Giljoş</strong>
                                    <span class="badge badge-secondary" id="cmpUvSpotBadge3">Bulunamadı</span>
                                </div>
                                <p class="text-white-50 small mb-1" style="font-size: 11px;">
                                    Floresan reaktif mürekkep dalgaları optik fotokopi veya lazer tarayıcı ile kopyalanamaz.
                                </p>
                                <button type="button" class="btn btn-xs btn-outline-info btn-block btn-goto-spot" data-spot="3">
                                    <i class="fas fa-crosshairs mr-1"></i> Masada Odaklan
                                </button>
                            </div>
                        </div>
                    </div>
                </div>

` + mod2SectionAnchor;

content = content.replace(mod2SectionAnchor, mod2ComparisonHtml);

// ============================================================
// 4. MODÜL 3 HTML: REPLACE VERDICT BOX WITH SIDE-BY-SIDE TABLE
// ============================================================
const mod3VerdictOld = `                                <!-- Mevzuat & Karar Sonuç Paneli (Geri Bildirim) -->
                                <div class="booth-verdict-box alert d-none p-3 rounded mb-3" id="boothVerdictBox">
                                    <div class="d-flex align-items-center mb-1">
                                        <i class="fas fa-check-circle fa-lg mr-2" id="boothVerdictIcon"></i>
                                        <strong id="boothVerdictTitle">Doğru Karar!</strong>
                                    </div>
                                    <p class="small mb-0" id="boothVerdictDesc">Pasaport Kanunu Md. 34 ve YUKK Md. 7 uyarınca geçiş onaylandı.</p>
                                </div>`;

const mod3VerdictNew = `                                <!-- Mevzuat & Karar Sonuç Paneli (Geri Bildirim) -->
                                <div class="booth-verdict-box alert d-none p-3 rounded mb-3" id="boothVerdictBox">
                                    <div class="d-flex align-items-center justify-content-between mb-2 border-bottom pb-2">
                                        <div class="d-flex align-items-center">
                                            <i class="fas fa-balance-scale fa-lg mr-2" id="boothVerdictIcon"></i>
                                            <strong id="boothVerdictTitle">Karar Değerlendirmesi</strong>
                                        </div>
                                        <span class="badge badge-dark" id="boothVerdictXpBadge">+0 XP</span>
                                    </div>

                                    <!-- YAN YANA KARAR KIYASLAMASI (ÖĞRENCİ KARARI VS MEVZUAT KARARI) -->
                                    <div class="row g-2 mb-2">
                                        <!-- SOL: ÖĞRENCİNİN KARARI -->
                                        <div class="col-6">
                                            <div class="booth-comparison-col h-100" id="boothUserDecisionCol">
                                                <small class="text-white-50 d-block mb-1"><strong>SİZİN KARARINIZ:</strong></small>
                                                <h6 class="font-weight-bold mb-1" id="boothUserDecisionText">KABUL</h6>
                                                <div class="small" id="boothUserDecisionImpact" style="font-size: 11px; line-height: 1.3;">
                                                    Risk değerlendirmesi...
                                                </div>
                                            </div>
                                        </div>

                                        <!-- SAĞ: DOĞRU MEVZUAT KARARI -->
                                        <div class="col-6">
                                            <div class="booth-comparison-col correct h-100" id="boothCorrectDecisionCol">
                                                <small class="text-success d-block mb-1"><strong>DOĞRU ADLİ KARAR:</strong></small>
                                                <h6 class="font-weight-bold text-success mb-1" id="boothCorrectDecisionText">INAD RET</h6>
                                                <div class="small text-white-50" id="boothCorrectLegalBadge" style="font-size: 11px; line-height: 1.3;">
                                                    YUKK &amp; Pasaport Kanunu Dayanağı
                                                </div>
                                            </div>
                                        </div>
                                    </div>

                                    <!-- MEVZUAT VE ADLİ DELİL AÇIKLAMASI -->
                                    <div class="p-2 rounded mt-2" style="background: rgba(0,0,0,0.3); border-left: 3px solid #38bdf8;">
                                        <div class="text-info small font-weight-bold mb-1"><i class="fas fa-gavel mr-1"></i> Kriminal &amp; Hukuki Gerekçe:</div>
                                        <p class="small mb-0 text-white" id="boothVerdictDesc" style="line-height: 1.4;"></p>
                                    </div>

                                    <!-- TEKRAR DENE BUTONU -->
                                    <div class="mt-2 text-right">
                                        <button type="button" class="btn btn-xs btn-outline-warning" id="btnRetryCurrentPax">
                                            <i class="fas fa-redo mr-1"></i> Bu Yolcuyu Tekrar Değerlendir
                                        </button>
                                    </div>
                                </div>`;

content = content.replace(mod3VerdictOld, mod3VerdictNew);

// ============================================================
// 5. UPDATE JAVASCRIPT: MODÜL 1, 2, 3
// ============================================================

// Replace loadForgeryCase reset logic
const jsLoadResetOld = `                // Alert ve Butonları Sıfırla
                $('#forgeryResultAlert').addClass('d-none').removeClass('alert-success alert-danger');
                $('#btnActionNextCase').prop('disabled', true).addClass('opacity-50');
            }`;

const jsLoadResetNew = `                // Öğrenci İşaretlerini, Kıyaslamayı ve Butonları Sıfırla
                $('.forgery-student-marker').remove();
                $('#forgeryTargetZone').removeClass('revealed revealed-hint');
                $('#forgeryTargetLabel').remove();
                $('#forgeryComparisonSection').addClass('d-none');
                $('#btnScrollToForgeryCmp').addClass('d-none');
                $('#forgeryResultAlert').addClass('d-none').removeClass('alert-success alert-danger');
                $('#btnActionNextCase').prop('disabled', true).addClass('opacity-50');
            }`;

content = content.replace(jsLoadResetOld, jsLoadResetNew);

// Replace click handler in Modül 1
const jsClickOld = `                if (dist <= c.target.radius + 20) {
                    // DOĞRU İSABET!
                    isCurrentForgerySolved = true;
                    forgerySolvedCount++;
                    forgeryXp += 100;
                    $('#forgerySuccessCount').text(forgerySolvedCount);
                    $('#forgeryXpCount').text(forgeryXp);

                    $('#forgeryTargetZone').addClass('revealed');
                    playSound('ding');

                    $('#forgeryResultIcon').attr('class', 'fas fa-check-circle fa-lg mr-2 text-success');
                    $('#forgeryResultTitle').text('Tebrikler! Tahrifat Tespit Edildi (+100 XP)');
                    $('#forgeryResultMsg').html('<strong>Adli İnceleme Bulgusu:</strong><br/>' + c.rationale);
                    $('#forgeryResultAlert')
                        .removeClass('d-none alert-danger')
                        .addClass('alert-success animate__animated animate__fadeIn');

                    $('#btnActionNextCase').prop('disabled', false).removeClass('opacity-50');

                    if (forgerySolvedCount >= forgeryCases.length) {
                        setTimeout(function () {
                            $('#forgeryWinBanner').removeClass('d-none');
                            playSound('fanfare');
                        }, 800);
                    }
                } else {
                    // ISKA / YANLIŞ BÖLGE
                    var $wrongMarker = $('<div class="forgery-wrong-marker"><i class="fas fa-times"></i></div>');
                    $wrongMarker.css({ left: (normX / boxW * 100) + '%', top: (normY / boxH * 100) + '%' });
                    $('#forgeryCanvasWrapper').append($wrongMarker);
                    setTimeout(function () { $wrongMarker.remove(); }, 1400);

                    playSound('buzz');
                    $('#forgeryResultIcon').attr('class', 'fas fa-times-circle fa-lg mr-2 text-danger');
                    $('#forgeryResultTitle').text('Tahrifat Emaresi Tespit Edilemedi!');
                    $('#forgeryResultMsg').html('Tıkladığınız alanda adli aykırılık bulunamadı.<br/><strong class="text-warning">Kriminal İpucu:</strong> ' + c.tip + '<br/><span class="text-info"><i class="fas fa-arrow-right mr-1"></i> Sağdaki <em>PRADO Orijinal Numunesi</em> ile karşılaştırarak tekrar deneyin.</span>');
                    $('#forgeryResultAlert')
                        .removeClass('d-none alert-success')
                        .addClass('alert-danger animate__animated animate__shakeX');
                }`;

const jsClickNew = `                // Önceki işaretleri temizle
                $('.forgery-student-marker').remove();
                $('#forgeryTargetLabel').remove();

                var targetAssetUrl = $('#forgeryDocImg').attr('src');
                var refAssetUrl = $('#forgeryRefImg').attr('src');

                if (dist <= c.target.radius + 20) {
                    // DOĞRU İSABET!
                    isCurrentForgerySolved = true;
                    forgerySolvedCount++;
                    forgeryXp += 100;
                    $('#forgerySuccessCount').text(forgerySolvedCount);
                    $('#forgeryXpCount').text(forgeryXp);

                    $('#forgeryTargetZone').removeClass('revealed-hint').addClass('revealed');
                    $('#forgeryTargetZone').append('<div class="forgery-target-label" id="forgeryTargetLabel"><i class="fas fa-check mr-1"></i> TAHRİFAT ALANI</div>');

                    var correctMarkerHtml = '<div class="forgery-student-marker correct" style="left:' + (normX / boxW * 100) + '%; top:' + (normY / boxH * 100) + '%;">' +
                        '<div class="marker-label">SİZİN İŞARETİNİZ (DOĞRU)</div>' +
                        '<div class="marker-circle"><i class="fas fa-check"></i></div>' +
                        '</div>';
                    $('#forgeryCanvasWrapper').append(correctMarkerHtml);

                    playSound('ding');

                    $('#forgeryResultIcon').attr('class', 'fas fa-check-circle fa-lg mr-2 text-success');
                    $('#forgeryResultTitle').text('Tebrikler! Tahrifat Tespit Edildi (+100 XP)');
                    $('#forgeryResultMsg').html('<strong>Adli İnceleme Bulgusu:</strong><br/>' + c.rationale);
                    $('#forgeryResultAlert')
                        .removeClass('d-none alert-danger')
                        .addClass('alert-success animate__animated animate__fadeIn');

                    $('#btnActionNextCase').prop('disabled', false).removeClass('opacity-50');
                    $('#btnScrollToForgeryCmp').removeClass('d-none');

                    // Yan Yana Karşılaştırma Masasını Doldur (DOĞRU İSABET)
                    renderForgeryComparison(true, normX, normY, boxW, boxH, c, targetAssetUrl, refAssetUrl);

                    if (forgerySolvedCount >= forgeryCases.length) {
                        setTimeout(function () {
                            $('#forgeryWinBanner').removeClass('d-none');
                            playSound('fanfare');
                        }, 800);
                    }
                } else {
                    // ISKA / YANLIŞ BÖLGE (Öğrencinin Yanıtı ile Doğru Alanı Yan Yana Getir!)
                    $('#forgeryTargetZone').removeClass('revealed').addClass('revealed-hint');
                    $('#forgeryTargetZone').append('<div class="forgery-target-label" id="forgeryTargetLabel"><i class="fas fa-exclamation-triangle mr-1"></i> ASIL TAHRİFAT BURADA</div>');

                    var wrongMarkerHtml = '<div class="forgery-student-marker wrong" style="left:' + (normX / boxW * 100) + '%; top:' + (normY / boxH * 100) + '%;">' +
                        '<div class="marker-label">SİZİN İŞARETİNİZ (HATALI)</div>' +
                        '<div class="marker-circle"><i class="fas fa-times"></i></div>' +
                        '</div>';
                    $('#forgeryCanvasWrapper').append(wrongMarkerHtml);

                    playSound('buzz');
                    $('#forgeryResultIcon').attr('class', 'fas fa-times-circle fa-lg mr-2 text-danger');
                    $('#forgeryResultTitle').text('Tahrifat Emaresi Tespit Edilemedi!');
                    $('#forgeryResultMsg').html('Tıkladığınız alanda adli aykırılık bulunamadı.<br/><strong class="text-warning">Kriminal İpucu:</strong> ' + c.tip + '<br/><span class="text-info"><i class="fas fa-arrow-down mr-1"></i> Aşağıdaki <em>Adli Mukayese Masasında</em> işaretlediğiniz bölge ile gerçek tahrifatı yan yana inceleyin.</span>');
                    $('#forgeryResultAlert')
                        .removeClass('d-none alert-success')
                        .addClass('alert-danger animate__animated animate__shakeX');

                    $('#btnScrollToForgeryCmp').removeClass('d-none');

                    // Yan Yana Karşılaştırma Masasını Doldur (HATALI İSABET - EĞİTİCİ KIYASLAMA)
                    renderForgeryComparison(false, normX, normY, boxW, boxH, c, targetAssetUrl, refAssetUrl);
                }`;

content = content.replace(jsClickOld, jsClickNew);

// Add renderForgeryComparison and helper button events in Modül 1 JS
const jsForgeryHelperAnchor = `            // Orijinal PRADO Referansını Büyüt
            $('#btnInspectRefHd, #refImgWrapper').on('click', function (e) {`;

const jsForgeryHelperNew = `            function renderForgeryComparison(isHit, normX, normY, boxW, boxH, c, docUrl, refUrl) {
                var studentPctX = Math.round((normX / boxW) * 100);
                var studentPctY = Math.round((normY / boxH) * 100);

                // Öğrenci Alanı Kırpılmış Görüntüsü (4.5x Zoom)
                $('#cmpStudentCrop').css({
                    'background-image': 'url("' + docUrl + '")',
                    'background-position': studentPctX + '% ' + studentPctY + '%'
                });

                // Şüpheli Belgedeki Gerçek Tahrifat Kırpılmış Görüntüsü
                $('#cmpSuspectCrop').css({
                    'background-image': 'url("' + docUrl + '")',
                    'background-position': c.target.leftPct + '% ' + c.target.topPct + '%'
                });

                // PRADO Orijinal Numune Standardı Kırpılmış Görüntüsü
                $('#cmpRefCrop').css({
                    'background-image': 'url("' + refUrl + '")',
                    'background-position': c.target.leftPct + '% ' + c.target.topPct + '%'
                });

                if (isHit) {
                    $('#cmpStudentBadge').html('<i class="fas fa-check-circle mr-1"></i> Sizin İşaretiniz');
                    $('#cmpStudentStatus').text('Doğru Tespit (+100 XP)').attr('class', 'small font-weight-bold text-success');
                    $('#cmpStudentBox').css('border-color', '#10b981');
                    $('#cmpStudentCrop').css('border-color', '#10b981');
                    $('#cmpStudentDesc').text('Tahrifat noktasını tam yerinden tespit ettiniz. Şüpheli bölge ile orijinal numune arasındaki farkı yan yana inceleyebilirsiniz.');

                    $('#cmpSuspectDesc').html('<strong>Tespit Edilen Tahrifat:</strong><br/>' + c.rationale);
                    $('#cmpRefDesc').html('<strong>PRADO Standardı:</strong><br/>' + c.standard);
                    $('#cmpDifferenceExplanation').html('<strong class="text-success"><i class="fas fa-check-circle mr-1"></i> Tebrikler!</strong> Şüpheli belgedeki bu anomaliyi doğru teşhis ettiniz. Orijinal standartta (<em>' + c.standard + '</em>) olması gerekirken incelenen belgede (<em>' + c.rationale + '</em>) saptanmıştır.');
                } else {
                    $('#cmpStudentBadge').html('<i class="fas fa-times-circle mr-1"></i> Sizin İşaretiniz');
                    $('#cmpStudentStatus').text('Tahrifatsız Bölge (Hatalı)').attr('class', 'small font-weight-bold text-danger');
                    $('#cmpStudentBox').css('border-color', '#ef4444');
                    $('#cmpStudentCrop').css('border-color', '#ef4444');
                    $('#cmpStudentDesc').text('İşaretlediğiniz koordinatta (X:%' + studentPctX + ', Y:%' + studentPctY + ') baskı lifleri ve dikiş hatasızdır; bu alanda tahrifat emaresi yoktur.');

                    $('#cmpSuspectDesc').html('<strong class="text-warning">Asıl Tahrifat Buradaydı (X:%' + c.target.leftPct + ', Y:%' + c.target.topPct + '):</strong><br/>' + c.rationale);
                    $('#cmpRefDesc').html('<strong>PRADO Standardı (Aynı Bölge):</strong><br/>' + c.standard);
                    $('#cmpDifferenceExplanation').html('<strong class="text-danger"><i class="fas fa-info-circle mr-1"></i> Neden Yanlış?</strong> Seçtiğiniz alanda adli aykırılık yoktur. Asıl tahrifat, belgenin dikiş/biyoveri hattındaki <strong>X:%' + c.target.leftPct + ', Y:%' + c.target.topPct + '</strong> bölgesinde yer almaktadır.<br/><strong class="text-warning"><i class="fas fa-lightbulb mr-1"></i> Kriminal İpucu:</strong> ' + c.tip + ' "Bu Vakayı Tekrar Dene" butonuna basarak doğru noktayı işaretleyebilirsiniz.');
                }

                $('#forgeryComparisonSection').removeClass('d-none');
            }

            $('#btnRetryCurrentCase').on('click', function (e) {
                e.stopPropagation();
                initAudio();
                playSound('snap');
                $('.forgery-student-marker').remove();
                $('#forgeryTargetZone').removeClass('revealed revealed-hint');
                $('#forgeryTargetLabel').remove();
                $('#forgeryComparisonSection').addClass('d-none');
                $('#btnScrollToForgeryCmp').addClass('d-none');
                $('#forgeryResultAlert').addClass('d-none');
                isCurrentForgerySolved = false;
            });

            $('#btnContinueNextCase').on('click', function (e) {
                e.stopPropagation();
                $('#btnActionNextCase').trigger('click');
            });

            $('#btnScrollToForgeryCmp').on('click', function (e) {
                e.stopPropagation();
                $('html, body').animate({
                    scrollTop: $('#forgeryComparisonSection').offset().top - 80
                }, 400);
            });

            $('#btnOpenCmpFullscreen').on('click', function (e) {
                e.stopPropagation();
                var c = forgeryCases[currentForgeryIdx];
                var docImg = $('#forgeryDocImg').attr('src');
                openForensicLightbox(docImg, 'Adli Mukayese - ' + c.title);
            });

` + jsForgeryHelperAnchor;

content = content.replace(jsForgeryHelperAnchor, jsForgeryHelperNew);

// ============================================================
// 6. UPDATE JAVASCRIPT: MODÜL 2 (UV COMPARISON & SPOT ACTIONS)
// ============================================================
const mod2InitAnchor = `                $('#uvBaseImage').attr('src', baseImg.url);
                $('#uvReactionImage').attr('src', uvImg.url);`;

const mod2InitReplace = `                $('#uvBaseImage').attr('src', baseImg.url);
                $('#uvReactionImage').attr('src', uvImg.url);
                $('#cmpUvVisImg').attr('src', baseImg.url);
                $('#cmpUvReactImg').attr('src', uvImg.url);`;

content = content.replace(mod2InitAnchor, mod2InitReplace);

const mod2ResetAnchor = `                $('#uvWinBanner').addClass('d-none');
                $('.uv-hotspot').removeClass('found in-beam');
                $('.uv-task-item').removeClass('done');`;

const mod2ResetReplace = `                $('#uvWinBanner').addClass('d-none');
                $('.uv-hotspot').removeClass('found in-beam');
                $('.uv-task-item').removeClass('done');
                $('#cmpUvSpotBadge1, #cmpUvSpotBadge2, #cmpUvSpotBadge3').text('Bulunamadı').attr('class', 'badge badge-secondary');
                $('#cmpUvCard1, #cmpUvCard2, #cmpUvCard3').removeClass('border-success border-info').addClass('border-secondary');
                $('#uvComparisonSection').addClass('d-none');`;

content = content.replace(mod2ResetAnchor, mod2ResetReplace);

const mod2SpotFoundAnchor = `                $('#uvTaskItem' + idx).addClass('done');
                $('#uvFoundCount').text(uvFoundSpots.length);`;

const mod2SpotFoundReplace = `                $('#uvTaskItem' + idx).addClass('done');
                $('#uvFoundCount').text(uvFoundSpots.length);
                $('#cmpUvSpotBadge' + idx).text('Tespit Edildi').attr('class', 'badge badge-success');
                $('#cmpUvCard' + idx).removeClass('border-secondary').addClass('border-success');`;

content = content.replace(mod2SpotFoundAnchor, mod2SpotFoundReplace);

const mod2ButtonsAnchor = `            $('#btnResetUv, #btnRestartUv').on('click', function () {
                initAudio();
                playSound('snap');
                resetUvGame();
            });`;

const mod2ButtonsReplace = `            $('#btnResetUv, #btnRestartUv').on('click', function () {
                initAudio();
                playSound('snap');
                resetUvGame();
            });

            $('#btnToggleUvComparison').on('click', function () {
                initAudio();
                playSound('snap');
                var isHidden = $('#uvComparisonSection').hasClass('d-none');
                if (isHidden) {
                    $('#uvComparisonSection').removeClass('d-none');
                    $('html, body').animate({
                        scrollTop: $('#uvComparisonSection').offset().top - 80
                    }, 400);
                } else {
                    $('#uvComparisonSection').addClass('d-none');
                }
            });

            $('#btnCloseUvComparison').on('click', function () {
                $('#uvComparisonSection').addClass('d-none');
            });

            $('#btnRevealAllUv').on('click', function () {
                initAudio();
                playSound('pling');
                $('.uv-hotspot').addClass('found');
                $('.uv-task-item').addClass('done');
                $('#cmpUvSpotBadge1, #cmpUvSpotBadge2, #cmpUvSpotBadge3').text('Açıklandı').attr('class', 'badge badge-info');
                $('#cmpUvCard1, #cmpUvCard2, #cmpUvCard3').removeClass('border-secondary border-success').addClass('border-info');
                $glow.css('clip-path', 'circle(120% at 50% 50%)');
                $('#uvComparisonSection').removeClass('d-none');
                $('html, body').animate({
                    scrollTop: $('#uvComparisonSection').offset().top - 80
                }, 400);
            });

            $('.btn-goto-spot').on('click', function () {
                var spotIdx = $(this).data('spot');
                var $spot = $('#uvHotspot' + spotIdx);
                if ($spot.length) {
                    var pos = $spot.position();
                    var x = pos.left + 22;
                    var y = pos.top + 22;
                    $lens.css({ left: x + 'px', top: y + 'px', display: 'block' });
                    $glow.css('clip-path', 'circle(95px at ' + x + 'px ' + y + 'px)');
                    $spot.addClass('in-beam');
                    $('html, body').animate({
                        scrollTop: $('#uvInspectionDesk').offset().top - 80
                    }, 300);
                }
            });`;

content = content.replace(mod2ButtonsAnchor, mod2ButtonsReplace);

// ============================================================
// 7. UPDATE JAVASCRIPT: MODÜL 3 (DECISION SIDE-BY-SIDE COMPARISON)
// ============================================================
const mod3DecideAnchor = `                // Karar Doğruluk Kontrolü
                if (decision === p.correctDecision) {
                    setTimeout(function () {
                        playSound('ding');
                    }, 250);
                    boothStreak++;
                    boothScore += 100;
                    $('#boothStreakText').text(boothStreak + 'x 🔥');
                    $('#boothScoreText').text(boothScore);

                    $('#boothVerdictIcon').attr('class', 'fas fa-check-circle fa-lg mr-2 text-success');
                    $('#boothVerdictTitle').text('Tebrikler! Doğru Hudut Kararı (+100 XP)');
                    $('#boothVerdictDesc').text(p.legalRationale);
                    $('#boothVerdictBox')
                        .removeClass('d-none alert-danger')
                        .addClass('alert-success animate__animated animate__fadeIn');
                } else {
                    setTimeout(function () {
                        playSound('buzz');
                    }, 250);
                    boothStreak = 0;
                    $('#boothStreakText').text('0x');

                    $('#boothVerdictIcon').attr('class', 'fas fa-times-circle fa-lg mr-2 text-danger');
                    $('#boothVerdictTitle').text('Hatalı Karar!');
                    $('#boothVerdictDesc').text('Bu yolcu için doğru karar ' + (p.correctDecision === 'ACCEPT' ? 'KABUL' : (p.correctDecision === 'SECOND_LINE' ? 'İKİNCİ HAT' : 'INAD RED')) + ' olmalıydı. ' + p.legalRationale);
                    $('#boothVerdictBox')
                        .removeClass('d-none alert-success')
                        .addClass('alert-danger animate__animated animate__shakeX');
                }`;

const mod3DecideReplace = `                // Karar Doğruluk Kontrolü & Yan Yana Mukayese Masası
                var decisionLabels = {
                    'ACCEPT': 'KABUL (Giriş İzni)',
                    'SECOND_LINE': '2. HAT (Detaylı Belge İnceleme)',
                    'INAD_REJECT': 'INAD RED (Giriş Ret)'
                };

                var isCorrect = (decision === p.correctDecision);

                $('#boothUserDecisionText').text(decisionLabels[decision] || decision);
                $('#boothCorrectDecisionText').text(decisionLabels[p.correctDecision] || p.correctDecision);

                if (isCorrect) {
                    setTimeout(function () {
                        playSound('ding');
                    }, 250);
                    boothStreak++;
                    boothScore += 100;
                    $('#boothStreakText').text(boothStreak + 'x 🔥');
                    $('#boothScoreText').text(boothScore);

                    $('#boothUserDecisionCol').removeClass('wrong').addClass('correct');
                    $('#boothUserDecisionImpact').html('<span class="text-success font-weight-bold"><i class="fas fa-check-circle mr-1"></i> Kusursuz Polis Refleksi!</span> Mevzuata ve risk kriterlerine tam uygun hareket ettiniz.');

                    $('#boothVerdictIcon').attr('class', 'fas fa-check-circle fa-lg mr-2 text-success');
                    $('#boothVerdictTitle').text('Tebrikler! Doğru Hudut Kararı');
                    $('#boothVerdictXpBadge').text('+100 XP').attr('class', 'badge badge-success');
                    $('#boothVerdictDesc').text(p.legalRationale);
                    $('#boothVerdictBox')
                        .removeClass('d-none alert-danger')
                        .addClass('alert-success animate__animated animate__fadeIn');
                } else {
                    setTimeout(function () {
                        playSound('buzz');
                    }, 250);
                    boothStreak = 0;
                    $('#boothStreakText').text('0x');

                    $('#boothUserDecisionCol').removeClass('correct').addClass('wrong');
                    var impactText = '';
                    if (decision === 'ACCEPT') {
                        impactText = '<span class="text-danger font-weight-bold"><i class="fas fa-exclamation-triangle mr-1"></i> Sınır İhlali Riski!</span> Kusurlu/tahrifatlı veya tahditli yolcuya giriş verildi; YUKK ve sınır güvenliği zaafı doğdu.';
                    } else if (decision === 'INAD_REJECT') {
                        impactText = '<span class="text-danger font-weight-bold"><i class="fas fa-exclamation-triangle mr-1"></i> Hatalı Ret Kararı!</span> Haksız INAD düzenlenmesi uluslararası seyahat hakkı ihlali veya delilsiz işlem riski doğurur.';
                    } else {
                        impactText = '<span class="text-warning font-weight-bold"><i class="fas fa-info-circle mr-1"></i> Operasyonel Gecikme!</span> Birinci hatta doğrudan çözülmesi gereken açık bir durum için yolcu gereksiz 2. hatta sevk edildi.';
                    }
                    $('#boothUserDecisionImpact').html(impactText);

                    $('#boothVerdictIcon').attr('class', 'fas fa-times-circle fa-lg mr-2 text-danger');
                    $('#boothVerdictTitle').text('Hatalı Hudut Kararı!');
                    $('#boothVerdictXpBadge').text('0 XP').attr('class', 'badge badge-danger');
                    $('#boothVerdictDesc').text('Bu yolcu için doğru karar ' + (decisionLabels[p.correctDecision] || p.correctDecision) + ' olmalıydı. ' + p.legalRationale);
                    $('#boothVerdictBox')
                        .removeClass('d-none alert-success')
                        .addClass('alert-danger animate__animated animate__shakeX');
                }`;

content = content.replace(mod3DecideAnchor, mod3DecideReplace);

const mod3RetryBtnAnchor = `            $('#btnNextPassenger').on('click', function () {`;

const mod3RetryBtnReplace = `            $('#btnRetryCurrentPax').on('click', function (e) {
                e.stopPropagation();
                initAudio();
                playSound('snap');
                loadBoothPassenger(currentBoothPaxIdx);
            });

            $('#btnNextPassenger').on('click', function () {`;

content = content.replace(mod3RetryBtnAnchor, mod3RetryBtnReplace);

fs.writeFileSync(path, content, 'utf8');
console.log('SUCCESS: Details.cshtml updated with educational side-by-side comparison features!');
