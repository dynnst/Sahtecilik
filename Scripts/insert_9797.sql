-- =========================================================================================
-- EdisonTD #9797 - Azerbaycan Ulusal Biyometrik Pasaportu (Model 2024) Veritabanı Kayıt Betiği
-- Veritabanı: PasaportDB (veya CEZA)
-- Oluşturulma Tarihi: 2026-11-09T22:02:10.021Z
-- =========================================================================================

SET NOCOUNT ON;

-- 1. Referans Belge Kaydını Ekle / Güncelle
IF NOT EXISTS (SELECT 1 FROM ReferenceDocuments WHERE Id = 9797)
BEGIN
    SET IDENTITY_INSERT ReferenceDocuments ON;
    INSERT INTO ReferenceDocuments (
        Id, Country, DocumentType, Description,
        VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath,
        CreatedAt, CreatedBy, CreatedBySicil, CreatedGate, SharingScope
    )
    VALUES (
        9797,
        N'Azerbaycan',
        N'Ulusal Biyometrik Pasaport',
        N'Azerbaycan Ulusal Biyometrik Pasaportu (Model 2024 - 50 Sayfa) [EdisonTD Ref: 558.NAP.006.S.0 - No: 9797] - 11.07.2024/10.07.2034 (10 Yıl). Koyu yeşil sentetik kapak, menteşeli güncellenmiş polikarbonat veri sayfası, tek renkli beyaz dikiş ipliği, lazer kazıma gri tonlamalı portre, şeffaf OVD elemanı, O.V.I., konumlandırılmış filigran ve çok renkli UV floresan korumalı adli altın standart referans belge kaydı.',
        N'/Uploads/References/9797/vis.jpg',
        N'/Uploads/References/9797/uv.jpg',
        N'/Uploads/References/9797/ir.jpg',
        N'/Uploads/References/9797/watermark.jpg',
        N'/Uploads/References/9797/microprint.jpg',
        GETDATE(),
        N'Naşit DAYAN',
        N'313258',
        N'ANTALYA GAZİPAŞA HAVA LİMANI',
        N'GateOnly'
    );
    SET IDENTITY_INSERT ReferenceDocuments OFF;
    PRINT N'ReferenceDocuments: 9797 nolu Azerbaycan Pasaportu başarıyla eklendi.';
END
ELSE
BEGIN
    UPDATE ReferenceDocuments SET
        Country = N'Azerbaycan',
        DocumentType = N'Ulusal Biyometrik Pasaport',
        Description = N'Azerbaycan Ulusal Biyometrik Pasaportu (Model 2024 - 50 Sayfa) [EdisonTD Ref: 558.NAP.006.S.0 - No: 9797] - 11.07.2024/10.07.2034 (10 Yıl). Koyu yeşil sentetik kapak, menteşeli güncellenmiş polikarbonat veri sayfası, tek renkli beyaz dikiş ipliği, lazer kazıma gri tonlamalı portre, şeffaf OVD elemanı, O.V.I., konumlandırılmış filigran ve çok renkli UV floresan korumalı adli altın standart referans belge kaydı.',
        VisibleImagePath = N'/Uploads/References/9797/vis.jpg',
        UvImagePath = N'/Uploads/References/9797/uv.jpg',
        IrImagePath = N'/Uploads/References/9797/ir.jpg',
        WatermarkImagePath = N'/Uploads/References/9797/watermark.jpg',
        MicroPrintImagePath = N'/Uploads/References/9797/microprint.jpg',
        SharingScope = N'GateOnly'
    WHERE Id = 9797;
    PRINT N'ReferenceDocuments: 9797 nolu Azerbaycan Pasaportu güncellendi.';
END

-- 2. Adli İnceleme Bölgelerini (DocumentRegions) Yenile
DELETE FROM DocumentRegions WHERE ReferenceDocumentId = 9797;

INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9797, 0, N'Biyometrik Hamili Fotoğrafı (Lazer Kazıma Gri Tonlamalı Baskı)', 130, 360, 520, 710);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9797, 1, N'Pasaport Numarası (Sağ Üst ve Lazer Delikli Güvenlik)', 1360, 130, 570, 120);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9797, 2, N'Doğum Tarihi Alanı (Date of Birth)', 710, 640, 500, 80);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9797, 3, N'Son Geçerlilik Tarihi (10.07.2034 - 10 Yıl)', 710, 980, 500, 80);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9797, 4, N'Tek Renkli Beyaz Cilt Dikiş İpliği ve Polikarbonat Menteşe', 10, 20, 80, 1450);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9797, 5, N'ICAO 9303 TD3 2-Satırlı Makine Okunabilir Alan (MRZ Bandı)', 70, 1180, 1940, 270);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9797, 7, N'Optik Değişken Mürekkep (O.V.I. - Değişken Renk Efekti)', 1460, 580, 460, 340);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9797, 7, N'Şeffaf OVD Difraktif Fotoğraf Güvenlik Cihazı', 470, 370, 460, 440);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9797, 7, N'Çok Tonlu Vize Sayfaları Filigranı (Sayfa 3-50)', 700, 250, 700, 600);

PRINT N'DocumentRegions: 9 adet adli güvenlik bölgesi başarıyla kaydedildi.';
