SET NOCOUNT ON;

-- Doc #9211 (Güney Kıbrıs - Kimlik Kartı)
BEGIN
    DECLARE @docId_9211 INT;
    SELECT @docId_9211 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 9211]%' OR Id = 9211;

    IF @docId_9211 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Kimlik Kartı', N'Güney Kıbrıs', N'Güney Kıbrıs Kimlik Kartı (007 - e-ID CARD Model 2020) [EdisonTD: 506.IDC.007.S.0 - No: 9211]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/9211/vis.jpg', N'/Uploads/References/9211/uv.jpg', NULL, NULL, N'/Uploads/References/9211/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_9211 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Kimlik Kartı',
            Country = N'Güney Kıbrıs',
            Description = N'Güney Kıbrıs Kimlik Kartı (007 - e-ID CARD Model 2020) [EdisonTD: 506.IDC.007.S.0 - No: 9211]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/9211/vis.jpg',
            UvImagePath = N'/Uploads/References/9211/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = NULL,
            MicroPrintImagePath = N'/Uploads/References/9211/microprint.jpg'
        WHERE Id = @docId_9211;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_9211;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9211, 1, N'Biyometrik Vesikalık Portre', 45, 75, 220, 280);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9211, 2, N'ICAO TD1 3-Satırlı MRZ Bandı', 30, 390, 740, 110);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9211, 3, N'Seri / Belge Numarası', 480, 55, 280, 45);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9211, 4, N'Hamili Kimlik ve Doğum Bilgileri', 290, 110, 470, 190);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9211, 6, N'Optik Değişken Eleman / Kinegram', 200, 180, 140, 140);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_9211;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9211, 13, N'Belge Arka Yüz (Back / MRZ)', N'/Uploads/References/9211/extra_1_Back.jpg', N'Belge arka yüzeyi, makine okunabilir ICAO MRZ bandı veya optik unsurlar', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9211, 99, N'Personalisation', N'/Uploads/References/9211/extra_2_Other.jpg', N'Güney Kıbrıs Kimlik Kartı adli detay görseli (Personalisation)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9211, 99, N'Geçerlilik / Vize Sayfası', N'/Uploads/References/9211/extra_3_Other.jpg', N'Yetkili makam, vize sayfaları numaralandırması ve arka plan güvenlik zemin deseni', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9211, 99, N'Substrate security polymer (1)', N'/Uploads/References/9211/extra_4_Other.jpg', N'Güney Kıbrıs Kimlik Kartı adli detay görseli (Substrate security polymer (1))', NULL, 9, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9211, 13, N'Belge Arka Yüz (Back / MRZ)', N'/Uploads/References/9211/extra_5_Back.jpg', N'Belge arka yüzeyi, makine okunabilir ICAO MRZ bandı veya optik unsurlar', NULL, 10, GETDATE());
END;

-- Doc #5031 (Güney Kıbrıs - Kimlik Kartı)
BEGIN
    DECLARE @docId_5031 INT;
    SELECT @docId_5031 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 5031]%' OR Id = 5031;

    IF @docId_5031 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Kimlik Kartı', N'Güney Kıbrıs', N'Güney Kıbrıs Kimlik Kartı (001 - B series) [EdisonTD: 506.IDC.001.S.0 - No: 5031]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, adli referans belge kaydı.', N'/Uploads/References/5031/vis.jpg', N'/Uploads/References/5031/uv.jpg', NULL, N'/Uploads/References/5031/watermark.jpg', NULL, N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_5031 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Kimlik Kartı',
            Country = N'Güney Kıbrıs',
            Description = N'Güney Kıbrıs Kimlik Kartı (001 - B series) [EdisonTD: 506.IDC.001.S.0 - No: 5031]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/5031/vis.jpg',
            UvImagePath = N'/Uploads/References/5031/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/5031/watermark.jpg',
            MicroPrintImagePath = NULL
        WHERE Id = @docId_5031;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_5031;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5031, 1, N'Biyometrik Vesikalık Portre', 45, 75, 220, 280);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5031, 2, N'ICAO TD1 3-Satırlı MRZ Bandı', 30, 390, 740, 110);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5031, 3, N'Seri / Belge Numarası', 480, 55, 280, 45);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5031, 4, N'Hamili Kimlik ve Doğum Bilgileri', 290, 110, 470, 190);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5031, 6, N'Optik Değişken Eleman / Kinegram', 200, 180, 140, 140);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_5031;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5031, 13, N'Belge Arka Yüz (Back / MRZ)', N'/Uploads/References/5031/extra_1_Back.jpg', N'Belge arka yüzeyi, makine okunabilir ICAO MRZ bandı veya optik unsurlar', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5031, 99, N'Biographical data', N'/Uploads/References/5031/extra_2_Other.jpg', N'Güney Kıbrıs Kimlik Kartı adli detay görseli (Biographical data)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5031, 99, N'Hamili Fotoğrafı ve Biyometri Alanı', N'/Uploads/References/5031/extra_3_Other.jpg', N'Lazer kazıma portre, gölgeli ikincil fotoğraf ve optik güvenlik elemanı', NULL, 8, GETDATE());
END;

-- Doc #9201 (Güney Kıbrıs - Diplomatik Pasaport)
BEGIN
    DECLARE @docId_9201 INT;
    SELECT @docId_9201 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 9201]%' OR Id = 9201;

    IF @docId_9201 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Diplomatik Pasaport', N'Güney Kıbrıs', N'Güney Kıbrıs Diplomatik Pasaport (004 - F-series 2020) [EdisonTD: 506.DIP.004.S.0 - No: 9201]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/9201/vis.jpg', N'/Uploads/References/9201/uv.jpg', NULL, N'/Uploads/References/9201/watermark.jpg', N'/Uploads/References/9201/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_9201 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Diplomatik Pasaport',
            Country = N'Güney Kıbrıs',
            Description = N'Güney Kıbrıs Diplomatik Pasaport (004 - F-series 2020) [EdisonTD: 506.DIP.004.S.0 - No: 9201]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/9201/vis.jpg',
            UvImagePath = N'/Uploads/References/9201/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/9201/watermark.jpg',
            MicroPrintImagePath = N'/Uploads/References/9201/microprint.jpg'
        WHERE Id = @docId_9201;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_9201;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9201, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9201, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9201, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9201, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9201, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_9201;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9201, 12, N'Diplomatik Pasaport Dış Kapağı', N'/Uploads/References/9201/extra_1_Cover.jpg', N'Dış kapak, kabartma baskı ve altın/gümüş varak devlet arması', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9201, 99, N'Personalisation', N'/Uploads/References/9201/extra_2_Other.jpg', N'Güney Kıbrıs Diplomatik Pasaport adli detay görseli (Personalisation)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9201, 14, N'Cilt Dikiş İpliği', N'/Uploads/References/9201/extra_3_Binding.jpg', N'Özel bükümlü floresan emniyet dikiş ipliği ve menteşe yapısı', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9201, 99, N'Hamili Fotoğrafı ve Biyometri Alanı', N'/Uploads/References/9201/extra_4_Other.jpg', N'Lazer kazıma portre, gölgeli ikincil fotoğraf ve optik güvenlik elemanı', NULL, 9, GETDATE());
END;

-- Doc #9204 (Güney Kıbrıs - Seyahat Belgesi)
BEGIN
    DECLARE @docId_9204 INT;
    SELECT @docId_9204 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 9204]%' OR Id = 9204;

    IF @docId_9204 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Seyahat Belgesi', N'Güney Kıbrıs', N'Güney Kıbrıs Seyahat Belgesi (002 - P-series 2020) [EdisonTD: 506.RFP.002.S.0 - No: 9204]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/9204/vis.jpg', N'/Uploads/References/9204/uv.jpg', NULL, N'/Uploads/References/9204/watermark.jpg', N'/Uploads/References/9204/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_9204 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Seyahat Belgesi',
            Country = N'Güney Kıbrıs',
            Description = N'Güney Kıbrıs Seyahat Belgesi (002 - P-series 2020) [EdisonTD: 506.RFP.002.S.0 - No: 9204]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/9204/vis.jpg',
            UvImagePath = N'/Uploads/References/9204/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/9204/watermark.jpg',
            MicroPrintImagePath = N'/Uploads/References/9204/microprint.jpg'
        WHERE Id = @docId_9204;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_9204;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9204, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9204, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9204, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9204, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9204, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_9204;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9204, 12, N'Seyahat Belgesi Dış Kapağı', N'/Uploads/References/9204/extra_1_Cover.jpg', N'Dış kapak, kabartma baskı ve altın/gümüş varak devlet arması', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9204, 99, N'Personalisation', N'/Uploads/References/9204/extra_2_Other.jpg', N'Güney Kıbrıs Seyahat Belgesi adli detay görseli (Personalisation)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9204, 14, N'Cilt Dikiş İpliği', N'/Uploads/References/9204/extra_3_Binding.jpg', N'Özel bükümlü floresan emniyet dikiş ipliği ve menteşe yapısı', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9204, 99, N'Hamili Fotoğrafı ve Biyometri Alanı', N'/Uploads/References/9204/extra_4_Other.jpg', N'Lazer kazıma portre, gölgeli ikincil fotoğraf ve optik güvenlik elemanı', NULL, 9, GETDATE());
END;

-- Doc #3376 (Güney Kıbrıs - Certificate of Identity)
BEGIN
    DECLARE @docId_3376 INT;
    SELECT @docId_3376 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 3376]%' OR Id = 3376;

    IF @docId_3376 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Certificate of Identity', N'Güney Kıbrıs', N'Güney Kıbrıs Certificate of Identity (001 - Certificate has a light blue colour) [EdisonTD: 506.COI.001.S.0 - No: 3376]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/3376/vis.jpg', N'/Uploads/References/3376/uv.jpg', NULL, N'/Uploads/References/3376/watermark.jpg', N'/Uploads/References/3376/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_3376 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Certificate of Identity',
            Country = N'Güney Kıbrıs',
            Description = N'Güney Kıbrıs Certificate of Identity (001 - Certificate has a light blue colour) [EdisonTD: 506.COI.001.S.0 - No: 3376]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/3376/vis.jpg',
            UvImagePath = N'/Uploads/References/3376/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/3376/watermark.jpg',
            MicroPrintImagePath = N'/Uploads/References/3376/microprint.jpg'
        WHERE Id = @docId_3376;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_3376;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_3376, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_3376, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_3376, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_3376, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_3376, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_3376;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_3376, 13, N'Belge Arka Yüz (Back / MRZ)', N'/Uploads/References/3376/extra_1_Back.jpg', N'Belge arka yüzeyi, makine okunabilir ICAO MRZ bandı veya optik unsurlar', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_3376, 99, N'Biographical data', N'/Uploads/References/3376/extra_2_Other.jpg', N'Güney Kıbrıs Certificate of Identity adli detay görseli (Biographical data)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_3376, 99, N'Hamili Fotoğrafı ve Biyometri Alanı', N'/Uploads/References/3376/extra_3_Other.jpg', N'Lazer kazıma portre, gölgeli ikincil fotoğraf ve optik güvenlik elemanı', NULL, 8, GETDATE());
END;

-- Doc #9203 (Güney Kıbrıs - Yabancılar Pasaportu)
BEGIN
    DECLARE @docId_9203 INT;
    SELECT @docId_9203 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 9203]%' OR Id = 9203;

    IF @docId_9203 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Yabancılar Pasaportu', N'Güney Kıbrıs', N'Güney Kıbrıs Yabancılar Pasaportu (001 - A-series 2020) [EdisonTD: 506.ALP.001.S.0 - No: 9203]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/9203/vis.jpg', N'/Uploads/References/9203/uv.jpg', NULL, N'/Uploads/References/9203/watermark.jpg', N'/Uploads/References/9203/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_9203 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Yabancılar Pasaportu',
            Country = N'Güney Kıbrıs',
            Description = N'Güney Kıbrıs Yabancılar Pasaportu (001 - A-series 2020) [EdisonTD: 506.ALP.001.S.0 - No: 9203]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/9203/vis.jpg',
            UvImagePath = N'/Uploads/References/9203/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/9203/watermark.jpg',
            MicroPrintImagePath = N'/Uploads/References/9203/microprint.jpg'
        WHERE Id = @docId_9203;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_9203;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9203, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9203, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9203, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9203, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9203, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_9203;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9203, 12, N'Yabancılar Pasaportu Dış Kapağı', N'/Uploads/References/9203/extra_1_Cover.jpg', N'Dış kapak, kabartma baskı ve altın/gümüş varak devlet arması', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9203, 99, N'Personalisation', N'/Uploads/References/9203/extra_2_Other.jpg', N'Güney Kıbrıs Yabancılar Pasaportu adli detay görseli (Personalisation)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9203, 14, N'Cilt Dikiş İpliği', N'/Uploads/References/9203/extra_3_Binding.jpg', N'Özel bükümlü floresan emniyet dikiş ipliği ve menteşe yapısı', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9203, 99, N'Hamili Fotoğrafı ve Biyometri Alanı', N'/Uploads/References/9203/extra_4_Other.jpg', N'Lazer kazıma portre, gölgeli ikincil fotoğraf ve optik güvenlik elemanı', NULL, 9, GETDATE());
END;

-- Doc #4916 (Güney Kıbrıs - Pasaport)
BEGIN
    DECLARE @docId_4916 INT;
    SELECT @docId_4916 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 4916]%' OR Id = 4916;

    IF @docId_4916 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Pasaport', N'Güney Kıbrıs', N'Güney Kıbrıs Pasaport (003 - J series.) [EdisonTD: 506.BUP.003.S.0 - No: 4916]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/4916/vis.jpg', N'/Uploads/References/4916/uv.jpg', NULL, N'/Uploads/References/4916/watermark.jpg', N'/Uploads/References/4916/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_4916 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Pasaport',
            Country = N'Güney Kıbrıs',
            Description = N'Güney Kıbrıs Pasaport (003 - J series.) [EdisonTD: 506.BUP.003.S.0 - No: 4916]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/4916/vis.jpg',
            UvImagePath = N'/Uploads/References/4916/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/4916/watermark.jpg',
            MicroPrintImagePath = N'/Uploads/References/4916/microprint.jpg'
        WHERE Id = @docId_4916;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_4916;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_4916, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_4916, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_4916, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_4916, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_4916, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_4916;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_4916, 12, N'Pasaport Dış Kapağı', N'/Uploads/References/4916/extra_1_Cover.jpg', N'Dış kapak, kabartma baskı ve altın/gümüş varak devlet arması', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_4916, 99, N'Biographical data', N'/Uploads/References/4916/extra_2_Other.jpg', N'Güney Kıbrıs Pasaport adli detay görseli (Biographical data)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_4916, 14, N'Cilt Dikiş İpliği', N'/Uploads/References/4916/extra_3_Binding.jpg', N'Özel bükümlü floresan emniyet dikiş ipliği ve menteşe yapısı', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_4916, 99, N'Hamili Fotoğrafı ve Biyometri Alanı', N'/Uploads/References/4916/extra_4_Other.jpg', N'Lazer kazıma portre, gölgeli ikincil fotoğraf ve optik güvenlik elemanı', NULL, 9, GETDATE());
END;

-- Doc #9202 (Güney Kıbrıs - Hizmet Pasaportu)
BEGIN
    DECLARE @docId_9202 INT;
    SELECT @docId_9202 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 9202]%' OR Id = 9202;

    IF @docId_9202 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Hizmet Pasaportu', N'Güney Kıbrıs', N'Güney Kıbrıs Hizmet Pasaportu (004 - Y-series 2020) [EdisonTD: 506.SEP.004.S.0 - No: 9202]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/9202/vis.jpg', N'/Uploads/References/9202/uv.jpg', NULL, N'/Uploads/References/9202/watermark.jpg', N'/Uploads/References/9202/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_9202 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Hizmet Pasaportu',
            Country = N'Güney Kıbrıs',
            Description = N'Güney Kıbrıs Hizmet Pasaportu (004 - Y-series 2020) [EdisonTD: 506.SEP.004.S.0 - No: 9202]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/9202/vis.jpg',
            UvImagePath = N'/Uploads/References/9202/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/9202/watermark.jpg',
            MicroPrintImagePath = N'/Uploads/References/9202/microprint.jpg'
        WHERE Id = @docId_9202;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_9202;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9202, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9202, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9202, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9202, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9202, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_9202;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9202, 12, N'Hizmet Pasaportu Dış Kapağı', N'/Uploads/References/9202/extra_1_Cover.jpg', N'Dış kapak, kabartma baskı ve altın/gümüş varak devlet arması', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9202, 99, N'Personalisation', N'/Uploads/References/9202/extra_2_Other.jpg', N'Güney Kıbrıs Hizmet Pasaportu adli detay görseli (Personalisation)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9202, 14, N'Cilt Dikiş İpliği', N'/Uploads/References/9202/extra_3_Binding.jpg', N'Özel bükümlü floresan emniyet dikiş ipliği ve menteşe yapısı', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9202, 99, N'Hamili Fotoğrafı ve Biyometri Alanı', N'/Uploads/References/9202/extra_4_Other.jpg', N'Lazer kazıma portre, gölgeli ikincil fotoğraf ve optik güvenlik elemanı', NULL, 9, GETDATE());
END;

-- Doc #5941 (Güney Kıbrıs - Pasaport)
BEGIN
    DECLARE @docId_5941 INT;
    SELECT @docId_5941 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 5941]%' OR Id = 5941;

    IF @docId_5941 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Pasaport', N'Güney Kıbrıs', N'Güney Kıbrıs Pasaport (002 - Blue cover - 32 pages) [EdisonTD: 506.SIB.002.S.0 - No: 5941]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, adli referans belge kaydı.', N'/Uploads/References/5941/vis.jpg', N'/Uploads/References/5941/uv.jpg', NULL, N'/Uploads/References/5941/watermark.jpg', NULL, N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_5941 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Pasaport',
            Country = N'Güney Kıbrıs',
            Description = N'Güney Kıbrıs Pasaport (002 - Blue cover - 32 pages) [EdisonTD: 506.SIB.002.S.0 - No: 5941]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/5941/vis.jpg',
            UvImagePath = N'/Uploads/References/5941/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/5941/watermark.jpg',
            MicroPrintImagePath = NULL
        WHERE Id = @docId_5941;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_5941;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5941, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5941, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5941, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5941, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5941, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_5941;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5941, 12, N'Pasaport Dış Kapağı', N'/Uploads/References/5941/extra_1_Cover.jpg', N'Dış kapak, kabartma baskı ve altın/gümüş varak devlet arması', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5941, 99, N'Biographical data', N'/Uploads/References/5941/extra_2_Other.jpg', N'Güney Kıbrıs Pasaport adli detay görseli (Biographical data)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5941, 99, N'Geçerlilik / Vize Sayfası', N'/Uploads/References/5941/extra_3_Other.jpg', N'Yetkili makam, vize sayfaları numaralandırması ve arka plan güvenlik zemin deseni', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5941, 14, N'Cilt Dikiş İpliği', N'/Uploads/References/5941/extra_4_Binding.jpg', N'Özel bükümlü floresan emniyet dikiş ipliği ve menteşe yapısı', NULL, 9, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5941, 99, N'Hamili Fotoğrafı ve Biyometri Alanı', N'/Uploads/References/5941/extra_5_Other.jpg', N'Lazer kazıma portre, gölgeli ikincil fotoğraf ve optik güvenlik elemanı', NULL, 10, GETDATE());
END;

-- Doc #4977 (Güney Kıbrıs - Seyahat Belgesi)
BEGIN
    DECLARE @docId_4977 INT;
    SELECT @docId_4977 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 4977]%' OR Id = 4977;

    IF @docId_4977 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Seyahat Belgesi', N'Güney Kıbrıs', N'Güney Kıbrıs Seyahat Belgesi (001 - A4-sized document.) [EdisonTD: 506.TTD.001.S.0 - No: 4977]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, adli referans belge kaydı.', N'/Uploads/References/4977/vis.jpg', N'/Uploads/References/4977/uv.jpg', NULL, N'/Uploads/References/4977/watermark.jpg', NULL, N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_4977 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Seyahat Belgesi',
            Country = N'Güney Kıbrıs',
            Description = N'Güney Kıbrıs Seyahat Belgesi (001 - A4-sized document.) [EdisonTD: 506.TTD.001.S.0 - No: 4977]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/4977/vis.jpg',
            UvImagePath = N'/Uploads/References/4977/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/4977/watermark.jpg',
            MicroPrintImagePath = NULL
        WHERE Id = @docId_4977;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_4977;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_4977, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_4977, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_4977, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_4977, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_4977, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_4977;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_4977, 13, N'Belge Arka Yüz (Back / MRZ)', N'/Uploads/References/4977/extra_1_Back.jpg', N'Belge arka yüzeyi, makine okunabilir ICAO MRZ bandı veya optik unsurlar', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_4977, 99, N'Biographical data', N'/Uploads/References/4977/extra_2_Other.jpg', N'Güney Kıbrıs Seyahat Belgesi adli detay görseli (Biographical data)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_4977, 99, N'Hamili Fotoğrafı ve Biyometri Alanı', N'/Uploads/References/4977/extra_3_Other.jpg', N'Lazer kazıma portre, gölgeli ikincil fotoğraf ve optik güvenlik elemanı', NULL, 8, GETDATE());
END;

-- Doc #6978 (Güney Kıbrıs - Temporary Resident Permit)
BEGIN
    DECLARE @docId_6978 INT;
    SELECT @docId_6978 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 6978]%' OR Id = 6978;

    IF @docId_6978 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Temporary Resident Permit', N'Güney Kıbrıs', N'Güney Kıbrıs Temporary Resident Permit (001 - Form M.62A) [EdisonTD: 506.TRP.001.S.0 - No: 6978]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, adli referans belge kaydı.', N'/Uploads/References/6978/vis.jpg', N'/Uploads/References/6978/uv.jpg', NULL, NULL, NULL, N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_6978 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Temporary Resident Permit',
            Country = N'Güney Kıbrıs',
            Description = N'Güney Kıbrıs Temporary Resident Permit (001 - Form M.62A) [EdisonTD: 506.TRP.001.S.0 - No: 6978]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/6978/vis.jpg',
            UvImagePath = N'/Uploads/References/6978/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = NULL,
            MicroPrintImagePath = NULL
        WHERE Id = @docId_6978;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_6978;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6978, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6978, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6978, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6978, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6978, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_6978;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6978, 13, N'Belge Arka Yüz (Back / MRZ)', N'/Uploads/References/6978/extra_1_Back.jpg', N'Belge arka yüzeyi, makine okunabilir ICAO MRZ bandı veya optik unsurlar', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6978, 99, N'Biographical data', N'/Uploads/References/6978/extra_2_Other.jpg', N'Güney Kıbrıs Temporary Resident Permit adli detay görseli (Biographical data)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6978, 99, N'Geçerlilik / Vize Sayfası', N'/Uploads/References/6978/extra_3_Other.jpg', N'Yetkili makam, vize sayfaları numaralandırması ve arka plan güvenlik zemin deseni', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6978, 99, N'Substrate', N'/Uploads/References/6978/extra_4_Other.jpg', N'Güney Kıbrıs Temporary Resident Permit adli detay görseli (Substrate)', NULL, 9, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6978, 99, N'Hamili Fotoğrafı ve Biyometri Alanı', N'/Uploads/References/6978/extra_5_Other.jpg', N'Lazer kazıma portre, gölgeli ikincil fotoğraf ve optik güvenlik elemanı', NULL, 10, GETDATE());
END;

-- Doc #9212 (Güney Kıbrıs - Yabancılar Pasaportu)
BEGIN
    DECLARE @docId_9212 INT;
    SELECT @docId_9212 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 9212]%' OR Id = 9212;

    IF @docId_9212 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Yabancılar Pasaportu', N'Güney Kıbrıs', N'Güney Kıbrıs Yabancılar Pasaportu (003 - e-Residence Permit Card Model 2020) [EdisonTD: 506.ARP.003.S.0 - No: 9212]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/9212/vis.jpg', N'/Uploads/References/9212/uv.jpg', NULL, NULL, N'/Uploads/References/9212/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_9212 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Yabancılar Pasaportu',
            Country = N'Güney Kıbrıs',
            Description = N'Güney Kıbrıs Yabancılar Pasaportu (003 - e-Residence Permit Card Model 2020) [EdisonTD: 506.ARP.003.S.0 - No: 9212]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/9212/vis.jpg',
            UvImagePath = N'/Uploads/References/9212/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = NULL,
            MicroPrintImagePath = N'/Uploads/References/9212/microprint.jpg'
        WHERE Id = @docId_9212;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_9212;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9212, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9212, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9212, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9212, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9212, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_9212;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9212, 13, N'Belge Arka Yüz (Back / MRZ)', N'/Uploads/References/9212/extra_1_Back.jpg', N'Belge arka yüzeyi, makine okunabilir ICAO MRZ bandı veya optik unsurlar', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9212, 99, N'Personalisation', N'/Uploads/References/9212/extra_2_Other.jpg', N'Güney Kıbrıs Yabancılar Pasaportu adli detay görseli (Personalisation)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9212, 99, N'Geçerlilik / Vize Sayfası', N'/Uploads/References/9212/extra_3_Other.jpg', N'Yetkili makam, vize sayfaları numaralandırması ve arka plan güvenlik zemin deseni', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9212, 99, N'Substrate security polymer (1)', N'/Uploads/References/9212/extra_4_Other.jpg', N'Güney Kıbrıs Yabancılar Pasaportu adli detay görseli (Substrate security polymer (1))', NULL, 9, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9212, 13, N'Belge Arka Yüz (Back / MRZ)', N'/Uploads/References/9212/extra_5_Back.jpg', N'Belge arka yüzeyi, makine okunabilir ICAO MRZ bandı veya optik unsurlar', NULL, 10, GETDATE());
END;

-- Doc #9200 (Güney Kıbrıs - Pasaport)
BEGIN
    DECLARE @docId_9200 INT;
    SELECT @docId_9200 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 9200]%' OR Id = 9200;

    IF @docId_9200 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Pasaport', N'Güney Kıbrıs', N'Güney Kıbrıs Pasaport (006 - L-series 2020) [EdisonTD: 506.NAP.006.S.0 - No: 9200]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/9200/vis.jpg', N'/Uploads/References/9200/uv.jpg', NULL, N'/Uploads/References/9200/watermark.jpg', N'/Uploads/References/9200/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_9200 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Pasaport',
            Country = N'Güney Kıbrıs',
            Description = N'Güney Kıbrıs Pasaport (006 - L-series 2020) [EdisonTD: 506.NAP.006.S.0 - No: 9200]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/9200/vis.jpg',
            UvImagePath = N'/Uploads/References/9200/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/9200/watermark.jpg',
            MicroPrintImagePath = N'/Uploads/References/9200/microprint.jpg'
        WHERE Id = @docId_9200;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_9200;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9200, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9200, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9200, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9200, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9200, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_9200;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9200, 12, N'Pasaport Dış Kapağı', N'/Uploads/References/9200/extra_1_Cover.jpg', N'Dış kapak, kabartma baskı ve altın/gümüş varak devlet arması', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9200, 99, N'Personalisation', N'/Uploads/References/9200/extra_2_Other.jpg', N'Güney Kıbrıs Pasaport adli detay görseli (Personalisation)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9200, 14, N'Cilt Dikiş İpliği', N'/Uploads/References/9200/extra_3_Binding.jpg', N'Özel bükümlü floresan emniyet dikiş ipliği ve menteşe yapısı', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9200, 99, N'Hamili Fotoğrafı ve Biyometri Alanı', N'/Uploads/References/9200/extra_4_Other.jpg', N'Lazer kazıma portre, gölgeli ikincil fotoğraf ve optik güvenlik elemanı', NULL, 9, GETDATE());
END;

-- Doc #6476 (Güney Kıbrıs - Pasaport)
BEGIN
    DECLARE @docId_6476 INT;
    SELECT @docId_6476 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 6476]%' OR Id = 6476;

    IF @docId_6476 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Pasaport', N'Güney Kıbrıs', N'Güney Kıbrıs Pasaport (005 - e-Passport. K-series) [EdisonTD: 506.NAP.005.S.0 - No: 6476]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/6476/vis.jpg', N'/Uploads/References/6476/uv.jpg', NULL, N'/Uploads/References/6476/watermark.jpg', N'/Uploads/References/6476/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_6476 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Pasaport',
            Country = N'Güney Kıbrıs',
            Description = N'Güney Kıbrıs Pasaport (005 - e-Passport. K-series) [EdisonTD: 506.NAP.005.S.0 - No: 6476]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/6476/vis.jpg',
            UvImagePath = N'/Uploads/References/6476/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/6476/watermark.jpg',
            MicroPrintImagePath = N'/Uploads/References/6476/microprint.jpg'
        WHERE Id = @docId_6476;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_6476;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6476, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6476, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6476, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6476, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6476, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_6476;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6476, 12, N'Pasaport Dış Kapağı', N'/Uploads/References/6476/extra_1_Cover.jpg', N'Dış kapak, kabartma baskı ve altın/gümüş varak devlet arması', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6476, 99, N'Biographical data', N'/Uploads/References/6476/extra_2_Other.jpg', N'Güney Kıbrıs Pasaport adli detay görseli (Biographical data)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6476, 14, N'Cilt Dikiş İpliği', N'/Uploads/References/6476/extra_3_Binding.jpg', N'Özel bükümlü floresan emniyet dikiş ipliği ve menteşe yapısı', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6476, 99, N'Hamili Fotoğrafı ve Biyometri Alanı', N'/Uploads/References/6476/extra_4_Other.jpg', N'Lazer kazıma portre, gölgeli ikincil fotoğraf ve optik güvenlik elemanı', NULL, 9, GETDATE());
END;
