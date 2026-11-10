SET NOCOUNT ON;

-- Doc #9746 (Letonya - Pasaport)
BEGIN
    DECLARE @docId_9746 INT;
    SELECT @docId_9746 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 9746]%' OR Id = 9746;

    IF @docId_9746 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Pasaport', N'Letonya', N'Letonya Pasaport (006 - Model 2024) [EdisonTD: 565.NAP.006.S.0 - No: 9746]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/9746/vis.jpg', N'/Uploads/References/9746/uv.jpg', NULL, N'/Uploads/References/9746/watermark.jpg', N'/Uploads/References/9746/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_9746 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Pasaport',
            Country = N'Letonya',
            Description = N'Letonya Pasaport (006 - Model 2024) [EdisonTD: 565.NAP.006.S.0 - No: 9746]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/9746/vis.jpg',
            UvImagePath = N'/Uploads/References/9746/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/9746/watermark.jpg',
            MicroPrintImagePath = N'/Uploads/References/9746/microprint.jpg'
        WHERE Id = @docId_9746;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_9746;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9746, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9746, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9746, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9746, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9746, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_9746;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9746, 12, N'Pasaport Dış Kapağı', N'/Uploads/References/9746/extra_1_Cover.jpg', N'Dış kapak, kabartma baskı ve altın/gümüş varak devlet arması', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9746, 12, N'Pasaport Dış Kapağı', N'/Uploads/References/9746/extra_2_Cover.jpg', N'Dış kapak, kabartma baskı ve altın/gümüş varak devlet arması', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9746, 99, N'Personalisation', N'/Uploads/References/9746/extra_3_Other.jpg', N'Letonya Pasaport adli detay görseli (Personalisation)', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9746, 99, N'Geçerlilik / Vize Sayfası', N'/Uploads/References/9746/extra_4_Other.jpg', N'Yetkili makam, vize sayfaları numaralandırması ve arka plan güvenlik zemin deseni', NULL, 9, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9746, 99, N'Authorization method', N'/Uploads/References/9746/extra_5_Other.jpg', N'Letonya Pasaport adli detay görseli (Authorization method)', NULL, 10, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9746, 14, N'Cilt Dikiş İpliği', N'/Uploads/References/9746/extra_6_Binding.jpg', N'Özel bükümlü floresan emniyet dikiş ipliği ve menteşe yapısı', NULL, 11, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9746, 99, N'Substrate security polymer (1)', N'/Uploads/References/9746/extra_7_Other.jpg', N'Letonya Pasaport adli detay görseli (Substrate security polymer (1))', NULL, 12, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9746, 99, N'Substrate security polymer (3)', N'/Uploads/References/9746/extra_8_Other.jpg', N'Letonya Pasaport adli detay görseli (Substrate security polymer (3))', NULL, 13, GETDATE());
END;

-- Doc #9408 (Letonya - Kimlik Kartı)
BEGIN
    DECLARE @docId_9408 INT;
    SELECT @docId_9408 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 9408]%' OR Id = 9408;

    IF @docId_9408 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Kimlik Kartı', N'Letonya', N'Letonya Kimlik Kartı (009 - Model 2021 eID Alien ID card) [EdisonTD: 565.IDC.009.S.0 - No: 9408]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/9408/vis.jpg', N'/Uploads/References/9408/uv.jpg', NULL, NULL, N'/Uploads/References/9408/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_9408 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Kimlik Kartı',
            Country = N'Letonya',
            Description = N'Letonya Kimlik Kartı (009 - Model 2021 eID Alien ID card) [EdisonTD: 565.IDC.009.S.0 - No: 9408]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/9408/vis.jpg',
            UvImagePath = N'/Uploads/References/9408/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = NULL,
            MicroPrintImagePath = N'/Uploads/References/9408/microprint.jpg'
        WHERE Id = @docId_9408;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_9408;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9408, 1, N'Biyometrik Vesikalık Portre', 45, 75, 220, 280);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9408, 2, N'ICAO TD1 3-Satırlı MRZ Bandı', 30, 390, 740, 110);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9408, 3, N'Seri / Belge Numarası', 480, 55, 280, 45);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9408, 4, N'Hamili Kimlik ve Doğum Bilgileri', 290, 110, 470, 190);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9408, 6, N'Optik Değişken Eleman / Kinegram', 200, 180, 140, 140);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_9408;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9408, 13, N'Belge Arka Yüz (Back / MRZ)', N'/Uploads/References/9408/extra_1_Back.jpg', N'Belge arka yüzeyi, makine okunabilir ICAO MRZ bandı veya optik unsurlar', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9408, 99, N'Personalisation', N'/Uploads/References/9408/extra_2_Other.jpg', N'Letonya Kimlik Kartı adli detay görseli (Personalisation)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9408, 99, N'Substrate security polymer (1)', N'/Uploads/References/9408/extra_3_Other.jpg', N'Letonya Kimlik Kartı adli detay görseli (Substrate security polymer (1))', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9408, 13, N'Belge Arka Yüz (Back / MRZ)', N'/Uploads/References/9408/extra_4_Back.jpg', N'Belge arka yüzeyi, makine okunabilir ICAO MRZ bandı veya optik unsurlar', NULL, 9, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9408, 99, N'Security feature front (1)', N'/Uploads/References/9408/extra_5_Other.jpg', N'Letonya Kimlik Kartı adli detay görseli (Security feature front (1))', NULL, 10, GETDATE());
END;

-- Doc #9403 (Letonya - Kimlik Kartı)
BEGIN
    DECLARE @docId_9403 INT;
    SELECT @docId_9403 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 9403]%' OR Id = 9403;

    IF @docId_9403 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Kimlik Kartı', N'Letonya', N'Letonya Kimlik Kartı (008 - Model 2021 eID Card for EU/EEA nationals) [EdisonTD: 565.IDC.008.S.0 - No: 9403]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/9403/vis.jpg', N'/Uploads/References/9403/uv.jpg', NULL, NULL, N'/Uploads/References/9403/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_9403 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Kimlik Kartı',
            Country = N'Letonya',
            Description = N'Letonya Kimlik Kartı (008 - Model 2021 eID Card for EU/EEA nationals) [EdisonTD: 565.IDC.008.S.0 - No: 9403]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/9403/vis.jpg',
            UvImagePath = N'/Uploads/References/9403/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = NULL,
            MicroPrintImagePath = N'/Uploads/References/9403/microprint.jpg'
        WHERE Id = @docId_9403;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_9403;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9403, 1, N'Biyometrik Vesikalık Portre', 45, 75, 220, 280);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9403, 2, N'ICAO TD1 3-Satırlı MRZ Bandı', 30, 390, 740, 110);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9403, 3, N'Seri / Belge Numarası', 480, 55, 280, 45);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9403, 4, N'Hamili Kimlik ve Doğum Bilgileri', 290, 110, 470, 190);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9403, 6, N'Optik Değişken Eleman / Kinegram', 200, 180, 140, 140);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_9403;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9403, 13, N'Belge Arka Yüz (Back / MRZ)', N'/Uploads/References/9403/extra_1_Back.jpg', N'Belge arka yüzeyi, makine okunabilir ICAO MRZ bandı veya optik unsurlar', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9403, 99, N'Personalisation', N'/Uploads/References/9403/extra_2_Other.jpg', N'Letonya Kimlik Kartı adli detay görseli (Personalisation)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9403, 99, N'Substrate security polymer (1)', N'/Uploads/References/9403/extra_3_Other.jpg', N'Letonya Kimlik Kartı adli detay görseli (Substrate security polymer (1))', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9403, 13, N'Belge Arka Yüz (Back / MRZ)', N'/Uploads/References/9403/extra_4_Back.jpg', N'Belge arka yüzeyi, makine okunabilir ICAO MRZ bandı veya optik unsurlar', NULL, 9, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9403, 99, N'Security feature front (1)', N'/Uploads/References/9403/extra_5_Other.jpg', N'Letonya Kimlik Kartı adli detay görseli (Security feature front (1))', NULL, 10, GETDATE());
END;

-- Doc #9383 (Letonya - Kimlik Kartı)
BEGIN
    DECLARE @docId_9383 INT;
    SELECT @docId_9383 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 9383]%' OR Id = 9383;

    IF @docId_9383 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Kimlik Kartı', N'Letonya', N'Letonya Kimlik Kartı (007 - Model 2021 eID Card for citizens) [EdisonTD: 565.IDC.007.S.0 - No: 9383]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/9383/vis.jpg', N'/Uploads/References/9383/uv.jpg', NULL, NULL, N'/Uploads/References/9383/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_9383 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Kimlik Kartı',
            Country = N'Letonya',
            Description = N'Letonya Kimlik Kartı (007 - Model 2021 eID Card for citizens) [EdisonTD: 565.IDC.007.S.0 - No: 9383]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/9383/vis.jpg',
            UvImagePath = N'/Uploads/References/9383/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = NULL,
            MicroPrintImagePath = N'/Uploads/References/9383/microprint.jpg'
        WHERE Id = @docId_9383;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_9383;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9383, 1, N'Biyometrik Vesikalık Portre', 45, 75, 220, 280);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9383, 2, N'ICAO TD1 3-Satırlı MRZ Bandı', 30, 390, 740, 110);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9383, 3, N'Seri / Belge Numarası', 480, 55, 280, 45);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9383, 4, N'Hamili Kimlik ve Doğum Bilgileri', 290, 110, 470, 190);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9383, 6, N'Optik Değişken Eleman / Kinegram', 200, 180, 140, 140);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_9383;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9383, 13, N'Belge Arka Yüz (Back / MRZ)', N'/Uploads/References/9383/extra_1_Back.jpg', N'Belge arka yüzeyi, makine okunabilir ICAO MRZ bandı veya optik unsurlar', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9383, 99, N'Personalisation', N'/Uploads/References/9383/extra_2_Other.jpg', N'Letonya Kimlik Kartı adli detay görseli (Personalisation)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9383, 99, N'Substrate security polymer (1)', N'/Uploads/References/9383/extra_3_Other.jpg', N'Letonya Kimlik Kartı adli detay görseli (Substrate security polymer (1))', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9383, 99, N'Image security (1)', N'/Uploads/References/9383/extra_4_Other.jpg', N'Letonya Kimlik Kartı adli detay görseli (Image security (1))', NULL, 9, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9383, 13, N'Belge Arka Yüz (Back / MRZ)', N'/Uploads/References/9383/extra_5_Back.jpg', N'Belge arka yüzeyi, makine okunabilir ICAO MRZ bandı veya optik unsurlar', NULL, 10, GETDATE());
END;

-- Doc #9774 (Letonya - Diplomatik Pasaport)
BEGIN
    DECLARE @docId_9774 INT;
    SELECT @docId_9774 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 9774]%' OR Id = 9774;

    IF @docId_9774 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Diplomatik Pasaport', N'Letonya', N'Letonya Diplomatik Pasaport (005 - LD-series (Model 2024)) [EdisonTD: 565.DIP.005.S.0 - No: 9774]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/9774/vis.jpg', N'/Uploads/References/9774/uv.jpg', NULL, N'/Uploads/References/9774/watermark.jpg', N'/Uploads/References/9774/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_9774 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Diplomatik Pasaport',
            Country = N'Letonya',
            Description = N'Letonya Diplomatik Pasaport (005 - LD-series (Model 2024)) [EdisonTD: 565.DIP.005.S.0 - No: 9774]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/9774/vis.jpg',
            UvImagePath = N'/Uploads/References/9774/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/9774/watermark.jpg',
            MicroPrintImagePath = N'/Uploads/References/9774/microprint.jpg'
        WHERE Id = @docId_9774;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_9774;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9774, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9774, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9774, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9774, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9774, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_9774;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9774, 12, N'Diplomatik Pasaport Dış Kapağı', N'/Uploads/References/9774/extra_1_Cover.jpg', N'Dış kapak, kabartma baskı ve altın/gümüş varak devlet arması', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9774, 12, N'Diplomatik Pasaport Dış Kapağı', N'/Uploads/References/9774/extra_2_Cover.jpg', N'Dış kapak, kabartma baskı ve altın/gümüş varak devlet arması', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9774, 99, N'Personalisation', N'/Uploads/References/9774/extra_3_Other.jpg', N'Letonya Diplomatik Pasaport adli detay görseli (Personalisation)', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9774, 99, N'Geçerlilik / Vize Sayfası', N'/Uploads/References/9774/extra_4_Other.jpg', N'Yetkili makam, vize sayfaları numaralandırması ve arka plan güvenlik zemin deseni', NULL, 9, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9774, 99, N'Authorization method', N'/Uploads/References/9774/extra_5_Other.jpg', N'Letonya Diplomatik Pasaport adli detay görseli (Authorization method)', NULL, 10, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9774, 14, N'Cilt Dikiş İpliği', N'/Uploads/References/9774/extra_6_Binding.jpg', N'Özel bükümlü floresan emniyet dikiş ipliği ve menteşe yapısı', NULL, 11, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9774, 99, N'Substrate security polymer (2)', N'/Uploads/References/9774/extra_7_Other.jpg', N'Letonya Diplomatik Pasaport adli detay görseli (Substrate security polymer (2))', NULL, 12, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9774, 99, N'Substrate security polymer (3)', N'/Uploads/References/9774/extra_8_Other.jpg', N'Letonya Diplomatik Pasaport adli detay görseli (Substrate security polymer (3))', NULL, 13, GETDATE());
END;

-- Doc #9775 (Letonya - Seyahat Belgesi)
BEGIN
    DECLARE @docId_9775 INT;
    SELECT @docId_9775 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 9775]%' OR Id = 9775;

    IF @docId_9775 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Seyahat Belgesi', N'Letonya', N'Letonya Seyahat Belgesi (002 - Model 2024) [EdisonTD: 565.RFP.002.S.0 - No: 9775]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/9775/vis.jpg', N'/Uploads/References/9775/uv.jpg', NULL, N'/Uploads/References/9775/watermark.jpg', N'/Uploads/References/9775/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_9775 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Seyahat Belgesi',
            Country = N'Letonya',
            Description = N'Letonya Seyahat Belgesi (002 - Model 2024) [EdisonTD: 565.RFP.002.S.0 - No: 9775]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/9775/vis.jpg',
            UvImagePath = N'/Uploads/References/9775/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/9775/watermark.jpg',
            MicroPrintImagePath = N'/Uploads/References/9775/microprint.jpg'
        WHERE Id = @docId_9775;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_9775;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9775, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9775, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9775, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9775, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9775, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_9775;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9775, 12, N'Seyahat Belgesi Dış Kapağı', N'/Uploads/References/9775/extra_1_Cover.jpg', N'Dış kapak, kabartma baskı ve altın/gümüş varak devlet arması', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9775, 12, N'Seyahat Belgesi Dış Kapağı', N'/Uploads/References/9775/extra_2_Cover.jpg', N'Dış kapak, kabartma baskı ve altın/gümüş varak devlet arması', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9775, 99, N'Personalisation', N'/Uploads/References/9775/extra_3_Other.jpg', N'Letonya Seyahat Belgesi adli detay görseli (Personalisation)', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9775, 99, N'Geçerlilik / Vize Sayfası', N'/Uploads/References/9775/extra_4_Other.jpg', N'Yetkili makam, vize sayfaları numaralandırması ve arka plan güvenlik zemin deseni', NULL, 9, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9775, 14, N'Cilt Dikiş İpliği', N'/Uploads/References/9775/extra_5_Binding.jpg', N'Özel bükümlü floresan emniyet dikiş ipliği ve menteşe yapısı', NULL, 10, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9775, 99, N'Substrate security polymer (2)', N'/Uploads/References/9775/extra_6_Other.jpg', N'Letonya Seyahat Belgesi adli detay görseli (Substrate security polymer (2))', NULL, 11, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9775, 99, N'Substrate security polymer (3)', N'/Uploads/References/9775/extra_7_Other.jpg', N'Letonya Seyahat Belgesi adli detay görseli (Substrate security polymer (3))', NULL, 12, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9775, 99, N'Security feature (7)', N'/Uploads/References/9775/extra_8_Other.jpg', N'Letonya Seyahat Belgesi adli detay görseli (Security feature (7))', NULL, 13, GETDATE());
END;

-- Doc #9777 (Letonya - Yabancılar Pasaportu)
BEGIN
    DECLARE @docId_9777 INT;
    SELECT @docId_9777 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 9777]%' OR Id = 9777;

    IF @docId_9777 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Yabancılar Pasaportu', N'Letonya', N'Letonya Yabancılar Pasaportu (010 - LZ series (Model 2024)) [EdisonTD: 565.ALP.010.S.0 - No: 9777]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/9777/vis.jpg', N'/Uploads/References/9777/uv.jpg', NULL, N'/Uploads/References/9777/watermark.jpg', N'/Uploads/References/9777/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_9777 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Yabancılar Pasaportu',
            Country = N'Letonya',
            Description = N'Letonya Yabancılar Pasaportu (010 - LZ series (Model 2024)) [EdisonTD: 565.ALP.010.S.0 - No: 9777]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/9777/vis.jpg',
            UvImagePath = N'/Uploads/References/9777/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/9777/watermark.jpg',
            MicroPrintImagePath = N'/Uploads/References/9777/microprint.jpg'
        WHERE Id = @docId_9777;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_9777;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9777, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9777, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9777, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9777, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9777, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_9777;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9777, 12, N'Yabancılar Pasaportu Dış Kapağı', N'/Uploads/References/9777/extra_1_Cover.jpg', N'Dış kapak, kabartma baskı ve altın/gümüş varak devlet arması', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9777, 12, N'Yabancılar Pasaportu Dış Kapağı', N'/Uploads/References/9777/extra_2_Cover.jpg', N'Dış kapak, kabartma baskı ve altın/gümüş varak devlet arması', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9777, 99, N'Personalisation', N'/Uploads/References/9777/extra_3_Other.jpg', N'Letonya Yabancılar Pasaportu adli detay görseli (Personalisation)', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9777, 99, N'Geçerlilik / Vize Sayfası', N'/Uploads/References/9777/extra_4_Other.jpg', N'Yetkili makam, vize sayfaları numaralandırması ve arka plan güvenlik zemin deseni', NULL, 9, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9777, 14, N'Cilt Dikiş İpliği', N'/Uploads/References/9777/extra_5_Binding.jpg', N'Özel bükümlü floresan emniyet dikiş ipliği ve menteşe yapısı', NULL, 10, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9777, 99, N'Substrate security polymer (2)', N'/Uploads/References/9777/extra_6_Other.jpg', N'Letonya Yabancılar Pasaportu adli detay görseli (Substrate security polymer (2))', NULL, 11, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9777, 99, N'Substrate security polymer (3)', N'/Uploads/References/9777/extra_7_Other.jpg', N'Letonya Yabancılar Pasaportu adli detay görseli (Substrate security polymer (3))', NULL, 12, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9777, 99, N'Security feature (7)', N'/Uploads/References/9777/extra_8_Other.jpg', N'Letonya Yabancılar Pasaportu adli detay görseli (Security feature (7))', NULL, 13, GETDATE());
END;

-- Doc #4879 (Letonya - Yabancılar Pasaportu)
BEGIN
    DECLARE @docId_4879 INT;
    SELECT @docId_4879 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 4879]%' OR Id = 4879;

    IF @docId_4879 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Yabancılar Pasaportu', N'Letonya', N'Letonya Yabancılar Pasaportu (103 - LZ series,purple cover, bio page on page3 with intergrated photograph.) [EdisonTD: 565.ALP.103.S.0 - No: 4879]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, adli referans belge kaydı.', N'/Uploads/References/4879/vis.jpg', N'/Uploads/References/4879/uv.jpg', NULL, N'/Uploads/References/4879/watermark.jpg', NULL, N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_4879 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Yabancılar Pasaportu',
            Country = N'Letonya',
            Description = N'Letonya Yabancılar Pasaportu (103 - LZ series,purple cover, bio page on page3 with intergrated photograph.) [EdisonTD: 565.ALP.103.S.0 - No: 4879]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/4879/vis.jpg',
            UvImagePath = N'/Uploads/References/4879/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/4879/watermark.jpg',
            MicroPrintImagePath = NULL
        WHERE Id = @docId_4879;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_4879;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_4879, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_4879, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_4879, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_4879, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_4879, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_4879;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_4879, 12, N'Yabancılar Pasaportu Dış Kapağı', N'/Uploads/References/4879/extra_1_Cover.jpg', N'Dış kapak, kabartma baskı ve altın/gümüş varak devlet arması', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_4879, 99, N'Biographical data', N'/Uploads/References/4879/extra_2_Other.jpg', N'Letonya Yabancılar Pasaportu adli detay görseli (Biographical data)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_4879, 99, N'Geçerlilik / Vize Sayfası', N'/Uploads/References/4879/extra_3_Other.jpg', N'Yetkili makam, vize sayfaları numaralandırması ve arka plan güvenlik zemin deseni', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_4879, 14, N'Cilt Dikiş İpliği', N'/Uploads/References/4879/extra_4_Binding.jpg', N'Özel bükümlü floresan emniyet dikiş ipliği ve menteşe yapısı', NULL, 9, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_4879, 99, N'Hamili Fotoğrafı ve Biyometri Alanı', N'/Uploads/References/4879/extra_5_Other.jpg', N'Lazer kazıma portre, gölgeli ikincil fotoğraf ve optik güvenlik elemanı', NULL, 10, GETDATE());
END;

-- Doc #4206 (Letonya - Yabancılar Pasaportu)
BEGIN
    DECLARE @docId_4206 INT;
    SELECT @docId_4206 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 4206]%' OR Id = 4206;

    IF @docId_4206 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Yabancılar Pasaportu', N'Letonya', N'Letonya Yabancılar Pasaportu (102 - &quot;R&quot; series. Passport has an integrated photo) [EdisonTD: 565.ALP.102.S.0 - No: 4206]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/4206/vis.jpg', N'/Uploads/References/4206/uv.jpg', NULL, N'/Uploads/References/4206/watermark.jpg', N'/Uploads/References/4206/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_4206 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Yabancılar Pasaportu',
            Country = N'Letonya',
            Description = N'Letonya Yabancılar Pasaportu (102 - &quot;R&quot; series. Passport has an integrated photo) [EdisonTD: 565.ALP.102.S.0 - No: 4206]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/4206/vis.jpg',
            UvImagePath = N'/Uploads/References/4206/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/4206/watermark.jpg',
            MicroPrintImagePath = N'/Uploads/References/4206/microprint.jpg'
        WHERE Id = @docId_4206;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_4206;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_4206, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_4206, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_4206, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_4206, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_4206, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_4206;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_4206, 12, N'Yabancılar Pasaportu Dış Kapağı', N'/Uploads/References/4206/extra_1_Cover.jpg', N'Dış kapak, kabartma baskı ve altın/gümüş varak devlet arması', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_4206, 99, N'Biographical data', N'/Uploads/References/4206/extra_2_Other.jpg', N'Letonya Yabancılar Pasaportu adli detay görseli (Biographical data)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_4206, 14, N'Cilt Dikiş İpliği', N'/Uploads/References/4206/extra_3_Binding.jpg', N'Özel bükümlü floresan emniyet dikiş ipliği ve menteşe yapısı', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_4206, 99, N'Hamili Fotoğrafı ve Biyometri Alanı', N'/Uploads/References/4206/extra_4_Other.jpg', N'Lazer kazıma portre, gölgeli ikincil fotoğraf ve optik güvenlik elemanı', NULL, 9, GETDATE());
END;

-- Doc #9779 (Letonya - Hizmet Pasaportu)
BEGIN
    DECLARE @docId_9779 INT;
    SELECT @docId_9779 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 9779]%' OR Id = 9779;

    IF @docId_9779 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Hizmet Pasaportu', N'Letonya', N'Letonya Hizmet Pasaportu (004 - LS-series (Model 2024)) [EdisonTD: 565.SEP.004.S.0 - No: 9779]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/9779/vis.jpg', N'/Uploads/References/9779/uv.jpg', NULL, NULL, N'/Uploads/References/9779/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_9779 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Hizmet Pasaportu',
            Country = N'Letonya',
            Description = N'Letonya Hizmet Pasaportu (004 - LS-series (Model 2024)) [EdisonTD: 565.SEP.004.S.0 - No: 9779]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/9779/vis.jpg',
            UvImagePath = N'/Uploads/References/9779/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = NULL,
            MicroPrintImagePath = N'/Uploads/References/9779/microprint.jpg'
        WHERE Id = @docId_9779;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_9779;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9779, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9779, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9779, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9779, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9779, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_9779;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9779, 12, N'Hizmet Pasaportu Dış Kapağı', N'/Uploads/References/9779/extra_1_Cover.jpg', N'Dış kapak, kabartma baskı ve altın/gümüş varak devlet arması', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9779, 12, N'Hizmet Pasaportu Dış Kapağı', N'/Uploads/References/9779/extra_2_Cover.jpg', N'Dış kapak, kabartma baskı ve altın/gümüş varak devlet arması', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9779, 99, N'Personalisation', N'/Uploads/References/9779/extra_3_Other.jpg', N'Letonya Hizmet Pasaportu adli detay görseli (Personalisation)', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9779, 99, N'Geçerlilik / Vize Sayfası', N'/Uploads/References/9779/extra_4_Other.jpg', N'Yetkili makam, vize sayfaları numaralandırması ve arka plan güvenlik zemin deseni', NULL, 9, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9779, 99, N'Authorization method', N'/Uploads/References/9779/extra_5_Other.jpg', N'Letonya Hizmet Pasaportu adli detay görseli (Authorization method)', NULL, 10, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9779, 14, N'Cilt Dikiş İpliği', N'/Uploads/References/9779/extra_6_Binding.jpg', N'Özel bükümlü floresan emniyet dikiş ipliği ve menteşe yapısı', NULL, 11, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9779, 99, N'Substrate 3', N'/Uploads/References/9779/extra_7_Other.jpg', N'Letonya Hizmet Pasaportu adli detay görseli (Substrate 3)', NULL, 12, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9779, 99, N'Substrate security polymer (1)', N'/Uploads/References/9779/extra_8_Other.jpg', N'Letonya Hizmet Pasaportu adli detay görseli (Substrate security polymer (1))', NULL, 13, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9779, 99, N'Substrate security polymer (3)', N'/Uploads/References/9779/extra_9_Other.jpg', N'Letonya Hizmet Pasaportu adli detay görseli (Substrate security polymer (3))', NULL, 14, GETDATE());
END;

-- Doc #4881 (Letonya - Pasaport)
BEGIN
    DECLARE @docId_4881 INT;
    SELECT @docId_4881 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 4881]%' OR Id = 4881;

    IF @docId_4881 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Pasaport', N'Letonya', N'Letonya Pasaport (002 - Blue cover with intergrated photograph on page 3) [EdisonTD: 565.SIB.002.S.0 - No: 4881]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, adli referans belge kaydı.', N'/Uploads/References/4881/vis.jpg', N'/Uploads/References/4881/uv.jpg', NULL, N'/Uploads/References/4881/watermark.jpg', NULL, N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_4881 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Pasaport',
            Country = N'Letonya',
            Description = N'Letonya Pasaport (002 - Blue cover with intergrated photograph on page 3) [EdisonTD: 565.SIB.002.S.0 - No: 4881]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/4881/vis.jpg',
            UvImagePath = N'/Uploads/References/4881/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/4881/watermark.jpg',
            MicroPrintImagePath = NULL
        WHERE Id = @docId_4881;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_4881;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_4881, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_4881, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_4881, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_4881, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_4881, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_4881;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_4881, 12, N'Pasaport Dış Kapağı', N'/Uploads/References/4881/extra_1_Cover.jpg', N'Dış kapak, kabartma baskı ve altın/gümüş varak devlet arması', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_4881, 99, N'Biographical data', N'/Uploads/References/4881/extra_2_Other.jpg', N'Letonya Pasaport adli detay görseli (Biographical data)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_4881, 99, N'Geçerlilik / Vize Sayfası', N'/Uploads/References/4881/extra_3_Other.jpg', N'Yetkili makam, vize sayfaları numaralandırması ve arka plan güvenlik zemin deseni', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_4881, 14, N'Cilt Dikiş İpliği', N'/Uploads/References/4881/extra_4_Binding.jpg', N'Özel bükümlü floresan emniyet dikiş ipliği ve menteşe yapısı', NULL, 9, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_4881, 99, N'Hamili Fotoğrafı ve Biyometri Alanı', N'/Uploads/References/4881/extra_5_Other.jpg', N'Lazer kazıma portre, gölgeli ikincil fotoğraf ve optik güvenlik elemanı', NULL, 10, GETDATE());
END;

-- Doc #5885 (Letonya - Permit to Re-enter)
BEGIN
    DECLARE @docId_5885 INT;
    SELECT @docId_5885 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 5885]%' OR Id = 5885;

    IF @docId_5885 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Permit to Re-enter', N'Letonya', N'Letonya Permit to Re-enter (003 - Folded document with OVD on page two. No printed text on page 6.) [EdisonTD: 565.PTR.003.S.0 - No: 5885]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, adli referans belge kaydı.', N'/Uploads/References/5885/vis.jpg', N'/Uploads/References/5885/uv.jpg', NULL, NULL, NULL, N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_5885 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Permit to Re-enter',
            Country = N'Letonya',
            Description = N'Letonya Permit to Re-enter (003 - Folded document with OVD on page two. No printed text on page 6.) [EdisonTD: 565.PTR.003.S.0 - No: 5885]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/5885/vis.jpg',
            UvImagePath = N'/Uploads/References/5885/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = NULL,
            MicroPrintImagePath = NULL
        WHERE Id = @docId_5885;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_5885;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5885, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5885, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5885, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5885, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5885, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_5885;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5885, 13, N'Belge Arka Yüz (Back / MRZ)', N'/Uploads/References/5885/extra_1_Back.jpg', N'Belge arka yüzeyi, makine okunabilir ICAO MRZ bandı veya optik unsurlar', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5885, 99, N'Format of appearance', N'/Uploads/References/5885/extra_2_Other.jpg', N'Letonya Permit to Re-enter adli detay görseli (Format of appearance)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5885, 99, N'Format of appearance', N'/Uploads/References/5885/extra_3_Other.jpg', N'Letonya Permit to Re-enter adli detay görseli (Format of appearance)', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5885, 99, N'Biographical data', N'/Uploads/References/5885/extra_4_Other.jpg', N'Letonya Permit to Re-enter adli detay görseli (Biographical data)', NULL, 9, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5885, 99, N'Substrate', N'/Uploads/References/5885/extra_5_Other.jpg', N'Letonya Permit to Re-enter adli detay görseli (Substrate)', NULL, 10, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5885, 99, N'Hamili Fotoğrafı ve Biyometri Alanı', N'/Uploads/References/5885/extra_6_Other.jpg', N'Lazer kazıma portre, gölgeli ikincil fotoğraf ve optik güvenlik elemanı', NULL, 11, GETDATE());
END;

-- Doc #8588 (Letonya - Seyahat Belgesi)
BEGIN
    DECLARE @docId_8588 INT;
    SELECT @docId_8588 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 8588]%' OR Id = 8588;

    IF @docId_8588 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Seyahat Belgesi', N'Letonya', N'Letonya Seyahat Belgesi (001 - A5 size document) [EdisonTD: 565.TTD.001.S.0 - No: 8588]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/8588/vis.jpg', N'/Uploads/References/8588/uv.jpg', NULL, N'/Uploads/References/8588/watermark.jpg', N'/Uploads/References/8588/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_8588 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Seyahat Belgesi',
            Country = N'Letonya',
            Description = N'Letonya Seyahat Belgesi (001 - A5 size document) [EdisonTD: 565.TTD.001.S.0 - No: 8588]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/8588/vis.jpg',
            UvImagePath = N'/Uploads/References/8588/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/8588/watermark.jpg',
            MicroPrintImagePath = N'/Uploads/References/8588/microprint.jpg'
        WHERE Id = @docId_8588;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_8588;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8588, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8588, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8588, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8588, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8588, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_8588;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8588, 13, N'Belge Arka Yüz (Back / MRZ)', N'/Uploads/References/8588/extra_1_Back.jpg', N'Belge arka yüzeyi, makine okunabilir ICAO MRZ bandı veya optik unsurlar', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8588, 99, N'Personalisation', N'/Uploads/References/8588/extra_2_Other.jpg', N'Letonya Seyahat Belgesi adli detay görseli (Personalisation)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8588, 99, N'Geçerlilik / Vize Sayfası', N'/Uploads/References/8588/extra_3_Other.jpg', N'Yetkili makam, vize sayfaları numaralandırması ve arka plan güvenlik zemin deseni', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8588, 99, N'Geçerlilik / Vize Sayfası', N'/Uploads/References/8588/extra_4_Other.jpg', N'Yetkili makam, vize sayfaları numaralandırması ve arka plan güvenlik zemin deseni', NULL, 9, GETDATE());
END;

-- Doc #8741 (Letonya - Vize)
BEGIN
    DECLARE @docId_8741 INT;
    SELECT @docId_8741 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 8741]%' OR Id = 8741;

    IF @docId_8741 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Vize', N'Letonya', N'Letonya Vize (006 - EU-visa (model 2017)) [EdisonTD: 565.VSA.006.S.0 - No: 8741]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/8741/vis.jpg', N'/Uploads/References/8741/uv.jpg', NULL, NULL, N'/Uploads/References/8741/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_8741 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Vize',
            Country = N'Letonya',
            Description = N'Letonya Vize (006 - EU-visa (model 2017)) [EdisonTD: 565.VSA.006.S.0 - No: 8741]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/8741/vis.jpg',
            UvImagePath = N'/Uploads/References/8741/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = NULL,
            MicroPrintImagePath = N'/Uploads/References/8741/microprint.jpg'
        WHERE Id = @docId_8741;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_8741;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8741, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8741, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8741, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8741, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8741, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_8741;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8741, 99, N'Personalisation', N'/Uploads/References/8741/extra_1_Other.jpg', N'Letonya Vize adli detay görseli (Personalisation)', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8741, 99, N'Geçerlilik / Vize Sayfası', N'/Uploads/References/8741/extra_2_Other.jpg', N'Yetkili makam, vize sayfaları numaralandırması ve arka plan güvenlik zemin deseni', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8741, 99, N'Security feature (1)', N'/Uploads/References/8741/extra_3_Other.jpg', N'Letonya Vize adli detay görseli (Security feature (1))', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8741, 99, N'Security feature (2)', N'/Uploads/References/8741/extra_4_Other.jpg', N'Letonya Vize adli detay görseli (Security feature (2))', NULL, 9, GETDATE());
END;

-- Doc #9386 (Letonya - Document)
BEGIN
    DECLARE @docId_9386 INT;
    SELECT @docId_9386 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 9386]%' OR Id = 9386;

    IF @docId_9386 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Document', N'Letonya', N'Letonya Document [EdisonTD: Kod Yok - No: 9386]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, adli referans belge kaydı.', NULL, NULL, NULL, NULL, NULL, N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_9386 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Document',
            Country = N'Letonya',
            Description = N'Letonya Document [EdisonTD: Kod Yok - No: 9386]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, adli referans belge kaydı.',
            VisibleImagePath = NULL,
            UvImagePath = NULL,
            IrImagePath = NULL,
            WatermarkImagePath = NULL,
            MicroPrintImagePath = NULL
        WHERE Id = @docId_9386;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_9386;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9386, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9386, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9386, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9386, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9386, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_9386;
END;

-- Doc #9778 (Letonya - Document)
BEGIN
    DECLARE @docId_9778 INT;
    SELECT @docId_9778 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 9778]%' OR Id = 9778;

    IF @docId_9778 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Document', N'Letonya', N'Letonya Document [EdisonTD: Kod Yok - No: 9778]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, adli referans belge kaydı.', NULL, NULL, NULL, NULL, NULL, N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_9778 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Document',
            Country = N'Letonya',
            Description = N'Letonya Document [EdisonTD: Kod Yok - No: 9778]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, adli referans belge kaydı.',
            VisibleImagePath = NULL,
            UvImagePath = NULL,
            IrImagePath = NULL,
            WatermarkImagePath = NULL,
            MicroPrintImagePath = NULL
        WHERE Id = @docId_9778;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_9778;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9778, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9778, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9778, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9778, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9778, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_9778;
END;
