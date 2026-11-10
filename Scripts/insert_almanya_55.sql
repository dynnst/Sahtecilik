SET NOCOUNT ON;

-- Doc #9952 (Almanya - Pasaport)
BEGIN
    DECLARE @docId_9952 INT;
    SELECT @docId_9952 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 9952]%' OR Id = 9952;

    IF @docId_9952 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Pasaport', N'Almanya', N'Almanya Pasaport (016 - Model 2024 (48 pages)) [EdisonTD: 536.NAP.016.S.0 - No: 9952]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/9952/vis.jpg', N'/Uploads/References/9952/uv.jpg', NULL, N'/Uploads/References/9952/watermark.jpg', N'/Uploads/References/9952/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_9952 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Pasaport',
            Country = N'Almanya',
            Description = N'Almanya Pasaport (016 - Model 2024 (48 pages)) [EdisonTD: 536.NAP.016.S.0 - No: 9952]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/9952/vis.jpg',
            UvImagePath = N'/Uploads/References/9952/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/9952/watermark.jpg',
            MicroPrintImagePath = N'/Uploads/References/9952/microprint.jpg'
        WHERE Id = @docId_9952;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_9952;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9952, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9952, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9952, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9952, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9952, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_9952;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9952, 12, N'Pasaport Dış Kapağı', N'/Uploads/References/9952/extra_1_Cover.jpg', N'Dış kapak, kabartma baskı ve altın/gümüş varak devlet arması', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9952, 99, N'Personalisation', N'/Uploads/References/9952/extra_2_Other.jpg', N'Almanya Pasaport adli detay görseli (Personalisation)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9952, 99, N'Geçerlilik / Vize Sayfası', N'/Uploads/References/9952/extra_3_Other.jpg', N'Yetkili makam, vize sayfaları numaralandırması ve arka plan güvenlik zemin deseni', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9952, 14, N'Cilt Dikiş İpliği', N'/Uploads/References/9952/extra_4_Binding.jpg', N'Özel bükümlü floresan emniyet dikiş ipliği ve menteşe yapısı', NULL, 9, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9952, 99, N'Details', N'/Uploads/References/9952/extra_5_Other.jpg', N'Almanya Pasaport adli detay görseli (Details)', NULL, 10, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9952, 99, N'Image security (1)', N'/Uploads/References/9952/extra_6_Other.jpg', N'Almanya Pasaport adli detay görseli (Image security (1))', NULL, 11, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9952, 1, N'İkincil UV Emisyonu (365 nm)', N'/Uploads/References/9952/extra_7_Uv365.jpg', N'UV-A 365 nm altında floresan güvenlik lifleri ve görünmez baskı detayları', N'365 nm', 12, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9952, 1, N'İkincil UV Emisyonu (365 nm)', N'/Uploads/References/9952/extra_8_Uv365.jpg', N'UV-A 365 nm altında floresan güvenlik lifleri ve görünmez baskı detayları', N'365 nm', 13, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9952, 99, N'Security feature (1)', N'/Uploads/References/9952/extra_9_Other.jpg', N'Almanya Pasaport adli detay görseli (Security feature (1))', NULL, 14, GETDATE());
END;

-- Doc #9889 (Almanya - Pasaport)
BEGIN
    DECLARE @docId_9889 INT;
    SELECT @docId_9889 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 9889]%' OR Id = 9889;

    IF @docId_9889 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Pasaport', N'Almanya', N'Almanya Pasaport (015 - Model 2024 (32 pages)) [EdisonTD: 536.NAP.015.S.0 - No: 9889]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/9889/vis.jpg', N'/Uploads/References/9889/uv.jpg', NULL, N'/Uploads/References/9889/watermark.jpg', N'/Uploads/References/9889/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_9889 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Pasaport',
            Country = N'Almanya',
            Description = N'Almanya Pasaport (015 - Model 2024 (32 pages)) [EdisonTD: 536.NAP.015.S.0 - No: 9889]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/9889/vis.jpg',
            UvImagePath = N'/Uploads/References/9889/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/9889/watermark.jpg',
            MicroPrintImagePath = N'/Uploads/References/9889/microprint.jpg'
        WHERE Id = @docId_9889;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_9889;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9889, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9889, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9889, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9889, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9889, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_9889;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9889, 12, N'Pasaport Dış Kapağı', N'/Uploads/References/9889/extra_1_Cover.jpg', N'Dış kapak, kabartma baskı ve altın/gümüş varak devlet arması', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9889, 99, N'Personalisation', N'/Uploads/References/9889/extra_2_Other.jpg', N'Almanya Pasaport adli detay görseli (Personalisation)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9889, 14, N'Cilt Dikiş İpliği', N'/Uploads/References/9889/extra_3_Binding.jpg', N'Özel bükümlü floresan emniyet dikiş ipliği ve menteşe yapısı', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9889, 99, N'Details', N'/Uploads/References/9889/extra_4_Other.jpg', N'Almanya Pasaport adli detay görseli (Details)', NULL, 9, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9889, 99, N'Image security (1)', N'/Uploads/References/9889/extra_5_Other.jpg', N'Almanya Pasaport adli detay görseli (Image security (1))', NULL, 10, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9889, 1, N'İkincil UV Emisyonu (365 nm)', N'/Uploads/References/9889/extra_6_Uv365.jpg', N'UV-A 365 nm altında floresan güvenlik lifleri ve görünmez baskı detayları', N'365 nm', 11, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9889, 1, N'İkincil UV Emisyonu (365 nm)', N'/Uploads/References/9889/extra_7_Uv365.jpg', N'UV-A 365 nm altında floresan güvenlik lifleri ve görünmez baskı detayları', N'365 nm', 12, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9889, 99, N'Security feature (1)', N'/Uploads/References/9889/extra_8_Other.jpg', N'Almanya Pasaport adli detay görseli (Security feature (1))', NULL, 13, GETDATE());
END;

-- Doc #8317 (Almanya - Pasaport)
BEGIN
    DECLARE @docId_8317 INT;
    SELECT @docId_8317 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 8317]%' OR Id = 8317;

    IF @docId_8317 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Pasaport', N'Almanya', N'Almanya Pasaport (014 - e-Passport model 2017 (48 pages)) [EdisonTD: 536.NAP.014.S.0 - No: 8317]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/8317/vis.jpg', N'/Uploads/References/8317/uv.jpg', NULL, N'/Uploads/References/8317/watermark.jpg', N'/Uploads/References/8317/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_8317 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Pasaport',
            Country = N'Almanya',
            Description = N'Almanya Pasaport (014 - e-Passport model 2017 (48 pages)) [EdisonTD: 536.NAP.014.S.0 - No: 8317]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/8317/vis.jpg',
            UvImagePath = N'/Uploads/References/8317/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/8317/watermark.jpg',
            MicroPrintImagePath = N'/Uploads/References/8317/microprint.jpg'
        WHERE Id = @docId_8317;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_8317;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8317, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8317, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8317, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8317, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8317, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_8317;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8317, 12, N'Pasaport Dış Kapağı', N'/Uploads/References/8317/extra_1_Cover.jpg', N'Dış kapak, kabartma baskı ve altın/gümüş varak devlet arması', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8317, 99, N'Personalisation', N'/Uploads/References/8317/extra_2_Other.jpg', N'Almanya Pasaport adli detay görseli (Personalisation)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8317, 99, N'Personalisation', N'/Uploads/References/8317/extra_3_Other.jpg', N'Almanya Pasaport adli detay görseli (Personalisation)', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8317, 14, N'Cilt Dikiş İpliği', N'/Uploads/References/8317/extra_4_Binding.jpg', N'Özel bükümlü floresan emniyet dikiş ipliği ve menteşe yapısı', NULL, 9, GETDATE());
END;

-- Doc #8307 (Almanya - Pasaport)
BEGIN
    DECLARE @docId_8307 INT;
    SELECT @docId_8307 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 8307]%' OR Id = 8307;

    IF @docId_8307 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Pasaport', N'Almanya', N'Almanya Pasaport (013 - e-Passport model 2017 (32 pages)) [EdisonTD: 536.NAP.013.S.0 - No: 8307]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/8307/vis.jpg', N'/Uploads/References/8307/uv.jpg', NULL, N'/Uploads/References/8307/watermark.jpg', N'/Uploads/References/8307/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_8307 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Pasaport',
            Country = N'Almanya',
            Description = N'Almanya Pasaport (013 - e-Passport model 2017 (32 pages)) [EdisonTD: 536.NAP.013.S.0 - No: 8307]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/8307/vis.jpg',
            UvImagePath = N'/Uploads/References/8307/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/8307/watermark.jpg',
            MicroPrintImagePath = N'/Uploads/References/8307/microprint.jpg'
        WHERE Id = @docId_8307;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_8307;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8307, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8307, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8307, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8307, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8307, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_8307;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8307, 12, N'Pasaport Dış Kapağı', N'/Uploads/References/8307/extra_1_Cover.jpg', N'Dış kapak, kabartma baskı ve altın/gümüş varak devlet arması', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8307, 99, N'Personalisation', N'/Uploads/References/8307/extra_2_Other.jpg', N'Almanya Pasaport adli detay görseli (Personalisation)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8307, 14, N'Cilt Dikiş İpliği', N'/Uploads/References/8307/extra_3_Binding.jpg', N'Özel bükümlü floresan emniyet dikiş ipliği ve menteşe yapısı', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8307, 5, N'İkincil Emniyet Filigranı', N'/Uploads/References/8307/extra_4_Watermark.jpg', N'Kağıt hamuruna gömülü çok tonlu emniyet filigranı ve güvenlik şeridi', N'İletilen Işık', 9, GETDATE());
END;

-- Doc #9742 (Almanya - Kimlik Kartı)
BEGIN
    DECLARE @docId_9742 INT;
    SELECT @docId_9742 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 9742]%' OR Id = 9742;

    IF @docId_9742 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Kimlik Kartı', N'Almanya', N'Almanya Kimlik Kartı (013 - Model 2021) [EdisonTD: 536.IDC.013.S.0 - No: 9742]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/9742/vis.jpg', N'/Uploads/References/9742/uv.jpg', NULL, NULL, N'/Uploads/References/9742/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_9742 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Kimlik Kartı',
            Country = N'Almanya',
            Description = N'Almanya Kimlik Kartı (013 - Model 2021) [EdisonTD: 536.IDC.013.S.0 - No: 9742]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/9742/vis.jpg',
            UvImagePath = N'/Uploads/References/9742/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = NULL,
            MicroPrintImagePath = N'/Uploads/References/9742/microprint.jpg'
        WHERE Id = @docId_9742;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_9742;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9742, 1, N'Biyometrik Vesikalık Portre', 45, 75, 220, 280);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9742, 2, N'ICAO TD1 3-Satırlı MRZ Bandı', 30, 390, 740, 110);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9742, 3, N'Seri / Belge Numarası', 480, 55, 280, 45);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9742, 4, N'Hamili Kimlik ve Doğum Bilgileri', 290, 110, 470, 190);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9742, 6, N'Optik Değişken Eleman / Kinegram', 200, 180, 140, 140);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_9742;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9742, 13, N'Belge Arka Yüz (Back / MRZ)', N'/Uploads/References/9742/extra_1_Back.jpg', N'Belge arka yüzeyi, makine okunabilir ICAO MRZ bandı veya optik unsurlar', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9742, 99, N'Personalisation', N'/Uploads/References/9742/extra_2_Other.jpg', N'Almanya Kimlik Kartı adli detay görseli (Personalisation)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9742, 99, N'Geçerlilik / Vize Sayfası', N'/Uploads/References/9742/extra_3_Other.jpg', N'Yetkili makam, vize sayfaları numaralandırması ve arka plan güvenlik zemin deseni', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9742, 99, N'Substrate security polymer (1)', N'/Uploads/References/9742/extra_4_Other.jpg', N'Almanya Kimlik Kartı adli detay görseli (Substrate security polymer (1))', NULL, 9, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9742, 99, N'Image security (1)', N'/Uploads/References/9742/extra_5_Other.jpg', N'Almanya Kimlik Kartı adli detay görseli (Image security (1))', NULL, 10, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9742, 13, N'Belge Arka Yüz (Back / MRZ)', N'/Uploads/References/9742/extra_6_Back.jpg', N'Belge arka yüzeyi, makine okunabilir ICAO MRZ bandı veya optik unsurlar', NULL, 11, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9742, 99, N'Security feature front (1)', N'/Uploads/References/9742/extra_7_Other.jpg', N'Almanya Kimlik Kartı adli detay görseli (Security feature front (1))', NULL, 12, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9742, 99, N'Security feature front (2)', N'/Uploads/References/9742/extra_8_Other.jpg', N'Almanya Kimlik Kartı adli detay görseli (Security feature front (2))', NULL, 13, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9742, 13, N'Belge Arka Yüz (Back / MRZ)', N'/Uploads/References/9742/extra_9_Back.jpg', N'Belge arka yüzeyi, makine okunabilir ICAO MRZ bandı veya optik unsurlar', NULL, 14, GETDATE());
END;

-- Doc #8273 (Almanya - Kimlik Kartı)
BEGIN
    DECLARE @docId_8273 INT;
    SELECT @docId_8273 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 8273]%' OR Id = 8273;

    IF @docId_8273 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Kimlik Kartı', N'Almanya', N'Almanya Kimlik Kartı (012 - ANKUNFTSNACHWEIS (proof of arrival for asylum seekers)) [EdisonTD: 536.IDC.012.S.0 - No: 8273]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/8273/vis.jpg', N'/Uploads/References/8273/uv.jpg', NULL, N'/Uploads/References/8273/watermark.jpg', N'/Uploads/References/8273/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_8273 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Kimlik Kartı',
            Country = N'Almanya',
            Description = N'Almanya Kimlik Kartı (012 - ANKUNFTSNACHWEIS (proof of arrival for asylum seekers)) [EdisonTD: 536.IDC.012.S.0 - No: 8273]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/8273/vis.jpg',
            UvImagePath = N'/Uploads/References/8273/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/8273/watermark.jpg',
            MicroPrintImagePath = N'/Uploads/References/8273/microprint.jpg'
        WHERE Id = @docId_8273;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_8273;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8273, 1, N'Biyometrik Vesikalık Portre', 45, 75, 220, 280);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8273, 2, N'ICAO TD1 3-Satırlı MRZ Bandı', 30, 390, 740, 110);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8273, 3, N'Seri / Belge Numarası', 480, 55, 280, 45);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8273, 4, N'Hamili Kimlik ve Doğum Bilgileri', 290, 110, 470, 190);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8273, 6, N'Optik Değişken Eleman / Kinegram', 200, 180, 140, 140);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_8273;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8273, 99, N'Format of appearance', N'/Uploads/References/8273/extra_1_Other.jpg', N'Almanya Kimlik Kartı adli detay görseli (Format of appearance)', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8273, 99, N'Format of appearance', N'/Uploads/References/8273/extra_2_Other.jpg', N'Almanya Kimlik Kartı adli detay görseli (Format of appearance)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8273, 99, N'Personalisation', N'/Uploads/References/8273/extra_3_Other.jpg', N'Almanya Kimlik Kartı adli detay görseli (Personalisation)', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8273, 99, N'Additional security feature (1)', N'/Uploads/References/8273/extra_4_Other.jpg', N'Almanya Kimlik Kartı adli detay görseli (Additional security feature (1))', NULL, 9, GETDATE());
END;

-- Doc #7751 (Almanya - Kimlik Kartı)
BEGIN
    DECLARE @docId_7751 INT;
    SELECT @docId_7751 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 7751]%' OR Id = 7751;

    IF @docId_7751 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Kimlik Kartı', N'Almanya', N'Almanya Kimlik Kartı (011 - ERSATZ-PERSONALAUSWEIS (ID card does not permit the holder to leave Germany.)) [EdisonTD: 536.IDC.011.S.0 - No: 7751]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/7751/vis.jpg', N'/Uploads/References/7751/uv.jpg', NULL, N'/Uploads/References/7751/watermark.jpg', N'/Uploads/References/7751/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_7751 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Kimlik Kartı',
            Country = N'Almanya',
            Description = N'Almanya Kimlik Kartı (011 - ERSATZ-PERSONALAUSWEIS (ID card does not permit the holder to leave Germany.)) [EdisonTD: 536.IDC.011.S.0 - No: 7751]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/7751/vis.jpg',
            UvImagePath = N'/Uploads/References/7751/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/7751/watermark.jpg',
            MicroPrintImagePath = N'/Uploads/References/7751/microprint.jpg'
        WHERE Id = @docId_7751;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_7751;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_7751, 1, N'Biyometrik Vesikalık Portre', 45, 75, 220, 280);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_7751, 2, N'ICAO TD1 3-Satırlı MRZ Bandı', 30, 390, 740, 110);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_7751, 3, N'Seri / Belge Numarası', 480, 55, 280, 45);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_7751, 4, N'Hamili Kimlik ve Doğum Bilgileri', 290, 110, 470, 190);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_7751, 6, N'Optik Değişken Eleman / Kinegram', 200, 180, 140, 140);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_7751;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_7751, 13, N'Belge Arka Yüz (Back / MRZ)', N'/Uploads/References/7751/extra_1_Back.jpg', N'Belge arka yüzeyi, makine okunabilir ICAO MRZ bandı veya optik unsurlar', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_7751, 99, N'Biographical data', N'/Uploads/References/7751/extra_2_Other.jpg', N'Almanya Kimlik Kartı adli detay görseli (Biographical data)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_7751, 99, N'Hamili Fotoğrafı ve Biyometri Alanı', N'/Uploads/References/7751/extra_3_Other.jpg', N'Lazer kazıma portre, gölgeli ikincil fotoğraf ve optik güvenlik elemanı', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_7751, 99, N'Security features', N'/Uploads/References/7751/extra_4_Other.jpg', N'Almanya Kimlik Kartı adli detay görseli (Security features)', NULL, 9, GETDATE());
END;

-- Doc #6637 (Almanya - Kimlik Kartı)
BEGIN
    DECLARE @docId_6637 INT;
    SELECT @docId_6637 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 6637]%' OR Id = 6637;

    IF @docId_6637 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Kimlik Kartı', N'Almanya', N'Almanya Kimlik Kartı (010 - Temporary identity document with integrated photograph. Model 11/10.) [EdisonTD: 536.IDC.010.S.0 - No: 6637]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, adli referans belge kaydı.', N'/Uploads/References/6637/vis.jpg', N'/Uploads/References/6637/uv.jpg', NULL, N'/Uploads/References/6637/watermark.jpg', NULL, N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_6637 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Kimlik Kartı',
            Country = N'Almanya',
            Description = N'Almanya Kimlik Kartı (010 - Temporary identity document with integrated photograph. Model 11/10.) [EdisonTD: 536.IDC.010.S.0 - No: 6637]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/6637/vis.jpg',
            UvImagePath = N'/Uploads/References/6637/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/6637/watermark.jpg',
            MicroPrintImagePath = NULL
        WHERE Id = @docId_6637;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_6637;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6637, 1, N'Biyometrik Vesikalık Portre', 45, 75, 220, 280);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6637, 2, N'ICAO TD1 3-Satırlı MRZ Bandı', 30, 390, 740, 110);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6637, 3, N'Seri / Belge Numarası', 480, 55, 280, 45);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6637, 4, N'Hamili Kimlik ve Doğum Bilgileri', 290, 110, 470, 190);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6637, 6, N'Optik Değişken Eleman / Kinegram', 200, 180, 140, 140);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_6637;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6637, 13, N'Belge Arka Yüz (Back / MRZ)', N'/Uploads/References/6637/extra_1_Back.jpg', N'Belge arka yüzeyi, makine okunabilir ICAO MRZ bandı veya optik unsurlar', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6637, 99, N'Biographical data', N'/Uploads/References/6637/extra_2_Other.jpg', N'Almanya Kimlik Kartı adli detay görseli (Biographical data)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6637, 99, N'Geçerlilik / Vize Sayfası', N'/Uploads/References/6637/extra_3_Other.jpg', N'Yetkili makam, vize sayfaları numaralandırması ve arka plan güvenlik zemin deseni', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6637, 99, N'Hamili Fotoğrafı ve Biyometri Alanı', N'/Uploads/References/6637/extra_4_Other.jpg', N'Lazer kazıma portre, gölgeli ikincil fotoğraf ve optik güvenlik elemanı', NULL, 9, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6637, 1, N'İkincil UV Emisyonu (365 nm)', N'/Uploads/References/6637/extra_5_Uv365.jpg', N'UV-A 365 nm altında floresan güvenlik lifleri ve görünmez baskı detayları', N'365 nm', 10, GETDATE());
END;

-- Doc #6570 (Almanya - Kimlik Kartı)
BEGIN
    DECLARE @docId_6570 INT;
    SELECT @docId_6570 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 6570]%' OR Id = 6570;

    IF @docId_6570 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Kimlik Kartı', N'Almanya', N'Almanya Kimlik Kartı (007 - Temporary identity document with integrated photograph.) [EdisonTD: 536.IDC.007.S.0 - No: 6570]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, adli referans belge kaydı.', N'/Uploads/References/6570/vis.jpg', N'/Uploads/References/6570/uv.jpg', NULL, N'/Uploads/References/6570/watermark.jpg', NULL, N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_6570 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Kimlik Kartı',
            Country = N'Almanya',
            Description = N'Almanya Kimlik Kartı (007 - Temporary identity document with integrated photograph.) [EdisonTD: 536.IDC.007.S.0 - No: 6570]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/6570/vis.jpg',
            UvImagePath = N'/Uploads/References/6570/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/6570/watermark.jpg',
            MicroPrintImagePath = NULL
        WHERE Id = @docId_6570;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_6570;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6570, 1, N'Biyometrik Vesikalık Portre', 45, 75, 220, 280);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6570, 2, N'ICAO TD1 3-Satırlı MRZ Bandı', 30, 390, 740, 110);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6570, 3, N'Seri / Belge Numarası', 480, 55, 280, 45);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6570, 4, N'Hamili Kimlik ve Doğum Bilgileri', 290, 110, 470, 190);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6570, 6, N'Optik Değişken Eleman / Kinegram', 200, 180, 140, 140);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_6570;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6570, 13, N'Belge Arka Yüz (Back / MRZ)', N'/Uploads/References/6570/extra_1_Back.jpg', N'Belge arka yüzeyi, makine okunabilir ICAO MRZ bandı veya optik unsurlar', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6570, 99, N'Biographical data', N'/Uploads/References/6570/extra_2_Other.jpg', N'Almanya Kimlik Kartı adli detay görseli (Biographical data)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6570, 99, N'Hamili Fotoğrafı ve Biyometri Alanı', N'/Uploads/References/6570/extra_3_Other.jpg', N'Lazer kazıma portre, gölgeli ikincil fotoğraf ve optik güvenlik elemanı', NULL, 8, GETDATE());
END;

-- Doc #6673 (Almanya - Kimlik Kartı)
BEGIN
    DECLARE @docId_6673 INT;
    SELECT @docId_6673 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 6673]%' OR Id = 6673;

    IF @docId_6673 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Kimlik Kartı', N'Almanya', N'Almanya Kimlik Kartı (009 - Model 2010.) [EdisonTD: 536.IDC.009.S.0 - No: 6673]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, adli referans belge kaydı.', N'/Uploads/References/6673/vis.jpg', N'/Uploads/References/6673/uv.jpg', NULL, NULL, NULL, N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_6673 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Kimlik Kartı',
            Country = N'Almanya',
            Description = N'Almanya Kimlik Kartı (009 - Model 2010.) [EdisonTD: 536.IDC.009.S.0 - No: 6673]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/6673/vis.jpg',
            UvImagePath = N'/Uploads/References/6673/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = NULL,
            MicroPrintImagePath = NULL
        WHERE Id = @docId_6673;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_6673;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6673, 1, N'Biyometrik Vesikalık Portre', 45, 75, 220, 280);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6673, 2, N'ICAO TD1 3-Satırlı MRZ Bandı', 30, 390, 740, 110);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6673, 3, N'Seri / Belge Numarası', 480, 55, 280, 45);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6673, 4, N'Hamili Kimlik ve Doğum Bilgileri', 290, 110, 470, 190);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6673, 6, N'Optik Değişken Eleman / Kinegram', 200, 180, 140, 140);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_6673;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6673, 13, N'Belge Arka Yüz (Back / MRZ)', N'/Uploads/References/6673/extra_1_Back.jpg', N'Belge arka yüzeyi, makine okunabilir ICAO MRZ bandı veya optik unsurlar', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6673, 99, N'Biographical data', N'/Uploads/References/6673/extra_2_Other.jpg', N'Almanya Kimlik Kartı adli detay görseli (Biographical data)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6673, 99, N'Geçerlilik / Vize Sayfası', N'/Uploads/References/6673/extra_3_Other.jpg', N'Yetkili makam, vize sayfaları numaralandırması ve arka plan güvenlik zemin deseni', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6673, 99, N'Hamili Fotoğrafı ve Biyometri Alanı', N'/Uploads/References/6673/extra_4_Other.jpg', N'Lazer kazıma portre, gölgeli ikincil fotoğraf ve optik güvenlik elemanı', NULL, 9, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6673, 99, N'Details', N'/Uploads/References/6673/extra_5_Other.jpg', N'Almanya Kimlik Kartı adli detay görseli (Details)', NULL, 10, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6673, 1, N'İkincil UV Emisyonu (365 nm)', N'/Uploads/References/6673/extra_6_Uv365.jpg', N'UV-A 365 nm altında floresan güvenlik lifleri ve görünmez baskı detayları', N'365 nm', 11, GETDATE());
END;

-- Doc #9958 (Almanya - Diplomatik Pasaport)
BEGIN
    DECLARE @docId_9958 INT;
    SELECT @docId_9958 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 9958]%' OR Id = 9958;

    IF @docId_9958 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Diplomatik Pasaport', N'Almanya', N'Almanya Diplomatik Pasaport (011 - model 2024) [EdisonTD: 536.DIP.011.S.0 - No: 9958]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/9958/vis.jpg', N'/Uploads/References/9958/uv.jpg', NULL, N'/Uploads/References/9958/watermark.jpg', N'/Uploads/References/9958/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_9958 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Diplomatik Pasaport',
            Country = N'Almanya',
            Description = N'Almanya Diplomatik Pasaport (011 - model 2024) [EdisonTD: 536.DIP.011.S.0 - No: 9958]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/9958/vis.jpg',
            UvImagePath = N'/Uploads/References/9958/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/9958/watermark.jpg',
            MicroPrintImagePath = N'/Uploads/References/9958/microprint.jpg'
        WHERE Id = @docId_9958;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_9958;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9958, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9958, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9958, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9958, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9958, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_9958;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9958, 12, N'Diplomatik Pasaport Dış Kapağı', N'/Uploads/References/9958/extra_1_Cover.jpg', N'Dış kapak, kabartma baskı ve altın/gümüş varak devlet arması', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9958, 12, N'Diplomatik Pasaport Dış Kapağı', N'/Uploads/References/9958/extra_2_Cover.jpg', N'Dış kapak, kabartma baskı ve altın/gümüş varak devlet arması', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9958, 99, N'Personalisation', N'/Uploads/References/9958/extra_3_Other.jpg', N'Almanya Diplomatik Pasaport adli detay görseli (Personalisation)', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9958, 99, N'Geçerlilik / Vize Sayfası', N'/Uploads/References/9958/extra_4_Other.jpg', N'Yetkili makam, vize sayfaları numaralandırması ve arka plan güvenlik zemin deseni', NULL, 9, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9958, 14, N'Cilt Dikiş İpliği', N'/Uploads/References/9958/extra_5_Binding.jpg', N'Özel bükümlü floresan emniyet dikiş ipliği ve menteşe yapısı', NULL, 10, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9958, 99, N'Details', N'/Uploads/References/9958/extra_6_Other.jpg', N'Almanya Diplomatik Pasaport adli detay görseli (Details)', NULL, 11, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9958, 99, N'Image security (1)', N'/Uploads/References/9958/extra_7_Other.jpg', N'Almanya Diplomatik Pasaport adli detay görseli (Image security (1))', NULL, 12, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9958, 99, N'Security feature (1)', N'/Uploads/References/9958/extra_8_Other.jpg', N'Almanya Diplomatik Pasaport adli detay görseli (Security feature (1))', NULL, 13, GETDATE());
END;

-- Doc #8322 (Almanya - Diplomatik Pasaport)
BEGIN
    DECLARE @docId_8322 INT;
    SELECT @docId_8322 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 8322]%' OR Id = 8322;

    IF @docId_8322 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Diplomatik Pasaport', N'Almanya', N'Almanya Diplomatik Pasaport (010 - Model 03/17) [EdisonTD: 536.DIP.010.S.0 - No: 8322]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/8322/vis.jpg', N'/Uploads/References/8322/uv.jpg', NULL, N'/Uploads/References/8322/watermark.jpg', N'/Uploads/References/8322/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_8322 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Diplomatik Pasaport',
            Country = N'Almanya',
            Description = N'Almanya Diplomatik Pasaport (010 - Model 03/17) [EdisonTD: 536.DIP.010.S.0 - No: 8322]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/8322/vis.jpg',
            UvImagePath = N'/Uploads/References/8322/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/8322/watermark.jpg',
            MicroPrintImagePath = N'/Uploads/References/8322/microprint.jpg'
        WHERE Id = @docId_8322;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_8322;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8322, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8322, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8322, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8322, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8322, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_8322;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8322, 12, N'Diplomatik Pasaport Dış Kapağı', N'/Uploads/References/8322/extra_1_Cover.jpg', N'Dış kapak, kabartma baskı ve altın/gümüş varak devlet arması', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8322, 99, N'Personalisation', N'/Uploads/References/8322/extra_2_Other.jpg', N'Almanya Diplomatik Pasaport adli detay görseli (Personalisation)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8322, 99, N'Geçerlilik / Vize Sayfası', N'/Uploads/References/8322/extra_3_Other.jpg', N'Yetkili makam, vize sayfaları numaralandırması ve arka plan güvenlik zemin deseni', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8322, 14, N'Cilt Dikiş İpliği', N'/Uploads/References/8322/extra_4_Binding.jpg', N'Özel bükümlü floresan emniyet dikiş ipliği ve menteşe yapısı', NULL, 9, GETDATE());
END;

-- Doc #6764 (Almanya - Diplomatik Pasaport)
BEGIN
    DECLARE @docId_6764 INT;
    SELECT @docId_6764 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 6764]%' OR Id = 6764;

    IF @docId_6764 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Diplomatik Pasaport', N'Almanya', N'Almanya Diplomatik Pasaport (009 - Sticker with bearer&#x27;s details on pages 2 and 3.) [EdisonTD: 536.DIP.009.S.0 - No: 6764]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, adli referans belge kaydı.', N'/Uploads/References/6764/vis.jpg', N'/Uploads/References/6764/uv.jpg', NULL, N'/Uploads/References/6764/watermark.jpg', NULL, N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_6764 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Diplomatik Pasaport',
            Country = N'Almanya',
            Description = N'Almanya Diplomatik Pasaport (009 - Sticker with bearer&#x27;s details on pages 2 and 3.) [EdisonTD: 536.DIP.009.S.0 - No: 6764]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/6764/vis.jpg',
            UvImagePath = N'/Uploads/References/6764/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/6764/watermark.jpg',
            MicroPrintImagePath = NULL
        WHERE Id = @docId_6764;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_6764;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6764, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6764, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6764, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6764, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6764, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_6764;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6764, 12, N'Diplomatik Pasaport Dış Kapağı', N'/Uploads/References/6764/extra_1_Cover.jpg', N'Dış kapak, kabartma baskı ve altın/gümüş varak devlet arması', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6764, 99, N'Biographical data', N'/Uploads/References/6764/extra_2_Other.jpg', N'Almanya Diplomatik Pasaport adli detay görseli (Biographical data)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6764, 99, N'Biographical data', N'/Uploads/References/6764/extra_3_Other.jpg', N'Almanya Diplomatik Pasaport adli detay görseli (Biographical data)', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6764, 14, N'Cilt Dikiş İpliği', N'/Uploads/References/6764/extra_4_Binding.jpg', N'Özel bükümlü floresan emniyet dikiş ipliği ve menteşe yapısı', NULL, 9, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6764, 99, N'Hamili Fotoğrafı ve Biyometri Alanı', N'/Uploads/References/6764/extra_5_Other.jpg', N'Lazer kazıma portre, gölgeli ikincil fotoğraf ve optik güvenlik elemanı', NULL, 10, GETDATE());
END;

-- Doc #10015 (Almanya - Seyahat Belgesi)
BEGIN
    DECLARE @docId_10015 INT;
    SELECT @docId_10015 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 10015]%' OR Id = 10015;

    IF @docId_10015 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Seyahat Belgesi', N'Almanya', N'Almanya Seyahat Belgesi (006 - Model 2024) [EdisonTD: 536.RFP.006.S.0 - No: 10015]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/10015/vis.jpg', N'/Uploads/References/10015/uv.jpg', NULL, N'/Uploads/References/10015/watermark.jpg', N'/Uploads/References/10015/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_10015 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Seyahat Belgesi',
            Country = N'Almanya',
            Description = N'Almanya Seyahat Belgesi (006 - Model 2024) [EdisonTD: 536.RFP.006.S.0 - No: 10015]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/10015/vis.jpg',
            UvImagePath = N'/Uploads/References/10015/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/10015/watermark.jpg',
            MicroPrintImagePath = N'/Uploads/References/10015/microprint.jpg'
        WHERE Id = @docId_10015;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_10015;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_10015, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_10015, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_10015, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_10015, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_10015, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_10015;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_10015, 12, N'Seyahat Belgesi Dış Kapağı', N'/Uploads/References/10015/extra_1_Cover.jpg', N'Dış kapak, kabartma baskı ve altın/gümüş varak devlet arması', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_10015, 12, N'Seyahat Belgesi Dış Kapağı', N'/Uploads/References/10015/extra_2_Cover.jpg', N'Dış kapak, kabartma baskı ve altın/gümüş varak devlet arması', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_10015, 99, N'Personalisation', N'/Uploads/References/10015/extra_3_Other.jpg', N'Almanya Seyahat Belgesi adli detay görseli (Personalisation)', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_10015, 99, N'Geçerlilik / Vize Sayfası', N'/Uploads/References/10015/extra_4_Other.jpg', N'Yetkili makam, vize sayfaları numaralandırması ve arka plan güvenlik zemin deseni', NULL, 9, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_10015, 14, N'Cilt Dikiş İpliği', N'/Uploads/References/10015/extra_5_Binding.jpg', N'Özel bükümlü floresan emniyet dikiş ipliği ve menteşe yapısı', NULL, 10, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_10015, 99, N'Details', N'/Uploads/References/10015/extra_6_Other.jpg', N'Almanya Seyahat Belgesi adli detay görseli (Details)', NULL, 11, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_10015, 99, N'Image security (1)', N'/Uploads/References/10015/extra_7_Other.jpg', N'Almanya Seyahat Belgesi adli detay görseli (Image security (1))', NULL, 12, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_10015, 99, N'Security feature (1)', N'/Uploads/References/10015/extra_8_Other.jpg', N'Almanya Seyahat Belgesi adli detay görseli (Security feature (1))', NULL, 13, GETDATE());
END;

-- Doc #8315 (Almanya - Seyahat Belgesi)
BEGIN
    DECLARE @docId_8315 INT;
    SELECT @docId_8315 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 8315]%' OR Id = 8315;

    IF @docId_8315 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Seyahat Belgesi', N'Almanya', N'Almanya Seyahat Belgesi (005 - Model 03/17) [EdisonTD: 536.RFP.005.S.0 - No: 8315]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/8315/vis.jpg', N'/Uploads/References/8315/uv.jpg', NULL, N'/Uploads/References/8315/watermark.jpg', N'/Uploads/References/8315/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_8315 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Seyahat Belgesi',
            Country = N'Almanya',
            Description = N'Almanya Seyahat Belgesi (005 - Model 03/17) [EdisonTD: 536.RFP.005.S.0 - No: 8315]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/8315/vis.jpg',
            UvImagePath = N'/Uploads/References/8315/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/8315/watermark.jpg',
            MicroPrintImagePath = N'/Uploads/References/8315/microprint.jpg'
        WHERE Id = @docId_8315;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_8315;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8315, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8315, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8315, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8315, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8315, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_8315;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8315, 12, N'Seyahat Belgesi Dış Kapağı', N'/Uploads/References/8315/extra_1_Cover.jpg', N'Dış kapak, kabartma baskı ve altın/gümüş varak devlet arması', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8315, 99, N'Personalisation', N'/Uploads/References/8315/extra_2_Other.jpg', N'Almanya Seyahat Belgesi adli detay görseli (Personalisation)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8315, 99, N'Geçerlilik / Vize Sayfası', N'/Uploads/References/8315/extra_3_Other.jpg', N'Yetkili makam, vize sayfaları numaralandırması ve arka plan güvenlik zemin deseni', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8315, 14, N'Cilt Dikiş İpliği', N'/Uploads/References/8315/extra_4_Binding.jpg', N'Özel bükümlü floresan emniyet dikiş ipliği ve menteşe yapısı', NULL, 9, GETDATE());
END;

-- Doc #5007 (Almanya - Seyahat Belgesi)
BEGIN
    DECLARE @docId_5007 INT;
    SELECT @docId_5007 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 5007]%' OR Id = 5007;

    IF @docId_5007 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Seyahat Belgesi', N'Almanya', N'Almanya Seyahat Belgesi (102 - A series.) [EdisonTD: 536.RFP.102.S.0 - No: 5007]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, adli referans belge kaydı.', N'/Uploads/References/5007/vis.jpg', N'/Uploads/References/5007/uv.jpg', NULL, N'/Uploads/References/5007/watermark.jpg', NULL, N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_5007 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Seyahat Belgesi',
            Country = N'Almanya',
            Description = N'Almanya Seyahat Belgesi (102 - A series.) [EdisonTD: 536.RFP.102.S.0 - No: 5007]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/5007/vis.jpg',
            UvImagePath = N'/Uploads/References/5007/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/5007/watermark.jpg',
            MicroPrintImagePath = NULL
        WHERE Id = @docId_5007;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_5007;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5007, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5007, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5007, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5007, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5007, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_5007;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5007, 12, N'Seyahat Belgesi Dış Kapağı', N'/Uploads/References/5007/extra_1_Cover.jpg', N'Dış kapak, kabartma baskı ve altın/gümüş varak devlet arması', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5007, 99, N'Biographical data', N'/Uploads/References/5007/extra_2_Other.jpg', N'Almanya Seyahat Belgesi adli detay görseli (Biographical data)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5007, 14, N'Cilt Dikiş İpliği', N'/Uploads/References/5007/extra_3_Binding.jpg', N'Özel bükümlü floresan emniyet dikiş ipliği ve menteşe yapısı', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5007, 99, N'Hamili Fotoğrafı ve Biyometri Alanı', N'/Uploads/References/5007/extra_4_Other.jpg', N'Lazer kazıma portre, gölgeli ikincil fotoğraf ve optik güvenlik elemanı', NULL, 9, GETDATE());
END;

-- Doc #5751 (Almanya - Seyahat Belgesi)
BEGIN
    DECLARE @docId_5751 INT;
    SELECT @docId_5751 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 5751]%' OR Id = 5751;

    IF @docId_5751 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Seyahat Belgesi', N'Almanya', N'Almanya Seyahat Belgesi (004 - Z series e-Passport model 07/07 (endpaper at the back).) [EdisonTD: 536.RFP.004.S.0 - No: 5751]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, adli referans belge kaydı.', N'/Uploads/References/5751/vis.jpg', N'/Uploads/References/5751/uv.jpg', NULL, N'/Uploads/References/5751/watermark.jpg', NULL, N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_5751 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Seyahat Belgesi',
            Country = N'Almanya',
            Description = N'Almanya Seyahat Belgesi (004 - Z series e-Passport model 07/07 (endpaper at the back).) [EdisonTD: 536.RFP.004.S.0 - No: 5751]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/5751/vis.jpg',
            UvImagePath = N'/Uploads/References/5751/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/5751/watermark.jpg',
            MicroPrintImagePath = NULL
        WHERE Id = @docId_5751;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_5751;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5751, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5751, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5751, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5751, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5751, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_5751;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5751, 12, N'Seyahat Belgesi Dış Kapağı', N'/Uploads/References/5751/extra_1_Cover.jpg', N'Dış kapak, kabartma baskı ve altın/gümüş varak devlet arması', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5751, 99, N'Biographical data', N'/Uploads/References/5751/extra_2_Other.jpg', N'Almanya Seyahat Belgesi adli detay görseli (Biographical data)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5751, 14, N'Cilt Dikiş İpliği', N'/Uploads/References/5751/extra_3_Binding.jpg', N'Özel bükümlü floresan emniyet dikiş ipliği ve menteşe yapısı', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5751, 5, N'İkincil Emniyet Filigranı', N'/Uploads/References/5751/extra_4_Watermark.jpg', N'Kağıt hamuruna gömülü çok tonlu emniyet filigranı ve güvenlik şeridi', N'İletilen Işık', 9, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5751, 99, N'Hamili Fotoğrafı ve Biyometri Alanı', N'/Uploads/References/5751/extra_5_Other.jpg', N'Lazer kazıma portre, gölgeli ikincil fotoğraf ve optik güvenlik elemanı', NULL, 10, GETDATE());
END;

-- Doc #9954 (Almanya - Yabancılar Pasaportu)
BEGIN
    DECLARE @docId_9954 INT;
    SELECT @docId_9954 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 9954]%' OR Id = 9954;

    IF @docId_9954 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Yabancılar Pasaportu', N'Almanya', N'Almanya Yabancılar Pasaportu (012 - Model 2024) [EdisonTD: 536.ALP.012.S.0 - No: 9954]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/9954/vis.jpg', N'/Uploads/References/9954/uv.jpg', NULL, N'/Uploads/References/9954/watermark.jpg', N'/Uploads/References/9954/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_9954 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Yabancılar Pasaportu',
            Country = N'Almanya',
            Description = N'Almanya Yabancılar Pasaportu (012 - Model 2024) [EdisonTD: 536.ALP.012.S.0 - No: 9954]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/9954/vis.jpg',
            UvImagePath = N'/Uploads/References/9954/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/9954/watermark.jpg',
            MicroPrintImagePath = N'/Uploads/References/9954/microprint.jpg'
        WHERE Id = @docId_9954;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_9954;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9954, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9954, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9954, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9954, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9954, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_9954;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9954, 12, N'Yabancılar Pasaportu Dış Kapağı', N'/Uploads/References/9954/extra_1_Cover.jpg', N'Dış kapak, kabartma baskı ve altın/gümüş varak devlet arması', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9954, 12, N'Yabancılar Pasaportu Dış Kapağı', N'/Uploads/References/9954/extra_2_Cover.jpg', N'Dış kapak, kabartma baskı ve altın/gümüş varak devlet arması', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9954, 99, N'Personalisation', N'/Uploads/References/9954/extra_3_Other.jpg', N'Almanya Yabancılar Pasaportu adli detay görseli (Personalisation)', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9954, 99, N'Geçerlilik / Vize Sayfası', N'/Uploads/References/9954/extra_4_Other.jpg', N'Yetkili makam, vize sayfaları numaralandırması ve arka plan güvenlik zemin deseni', NULL, 9, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9954, 14, N'Cilt Dikiş İpliği', N'/Uploads/References/9954/extra_5_Binding.jpg', N'Özel bükümlü floresan emniyet dikiş ipliği ve menteşe yapısı', NULL, 10, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9954, 99, N'Details', N'/Uploads/References/9954/extra_6_Other.jpg', N'Almanya Yabancılar Pasaportu adli detay görseli (Details)', NULL, 11, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9954, 99, N'Image security (1)', N'/Uploads/References/9954/extra_7_Other.jpg', N'Almanya Yabancılar Pasaportu adli detay görseli (Image security (1))', NULL, 12, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9954, 99, N'Security feature (1)', N'/Uploads/References/9954/extra_8_Other.jpg', N'Almanya Yabancılar Pasaportu adli detay görseli (Security feature (1))', NULL, 13, GETDATE());
END;

-- Doc #9953 (Almanya - Yabancılar Pasaportu)
BEGIN
    DECLARE @docId_9953 INT;
    SELECT @docId_9953 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 9953]%' OR Id = 9953;

    IF @docId_9953 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Yabancılar Pasaportu', N'Almanya', N'Almanya Yabancılar Pasaportu (011 - Model 2024) [EdisonTD: 536.ALP.011.S.0 - No: 9953]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/9953/vis.jpg', N'/Uploads/References/9953/uv.jpg', NULL, N'/Uploads/References/9953/watermark.jpg', N'/Uploads/References/9953/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_9953 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Yabancılar Pasaportu',
            Country = N'Almanya',
            Description = N'Almanya Yabancılar Pasaportu (011 - Model 2024) [EdisonTD: 536.ALP.011.S.0 - No: 9953]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/9953/vis.jpg',
            UvImagePath = N'/Uploads/References/9953/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/9953/watermark.jpg',
            MicroPrintImagePath = N'/Uploads/References/9953/microprint.jpg'
        WHERE Id = @docId_9953;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_9953;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9953, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9953, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9953, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9953, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9953, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_9953;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9953, 12, N'Yabancılar Pasaportu Dış Kapağı', N'/Uploads/References/9953/extra_1_Cover.jpg', N'Dış kapak, kabartma baskı ve altın/gümüş varak devlet arması', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9953, 12, N'Yabancılar Pasaportu Dış Kapağı', N'/Uploads/References/9953/extra_2_Cover.jpg', N'Dış kapak, kabartma baskı ve altın/gümüş varak devlet arması', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9953, 99, N'Personalisation', N'/Uploads/References/9953/extra_3_Other.jpg', N'Almanya Yabancılar Pasaportu adli detay görseli (Personalisation)', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9953, 14, N'Cilt Dikiş İpliği', N'/Uploads/References/9953/extra_4_Binding.jpg', N'Özel bükümlü floresan emniyet dikiş ipliği ve menteşe yapısı', NULL, 9, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9953, 99, N'Details', N'/Uploads/References/9953/extra_5_Other.jpg', N'Almanya Yabancılar Pasaportu adli detay görseli (Details)', NULL, 10, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9953, 99, N'Details', N'/Uploads/References/9953/extra_6_Other.jpg', N'Almanya Yabancılar Pasaportu adli detay görseli (Details)', NULL, 11, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9953, 99, N'Image security (1)', N'/Uploads/References/9953/extra_7_Other.jpg', N'Almanya Yabancılar Pasaportu adli detay görseli (Image security (1))', NULL, 12, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9953, 99, N'Security feature (1)', N'/Uploads/References/9953/extra_8_Other.jpg', N'Almanya Yabancılar Pasaportu adli detay görseli (Security feature (1))', NULL, 13, GETDATE());
END;

-- Doc #8324 (Almanya - Yabancılar Pasaportu)
BEGIN
    DECLARE @docId_8324 INT;
    SELECT @docId_8324 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 8324]%' OR Id = 8324;

    IF @docId_8324 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Yabancılar Pasaportu', N'Almanya', N'Almanya Yabancılar Pasaportu (009 - Z series (Model 03/17)) [EdisonTD: 536.ALP.009.S.0 - No: 8324]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/8324/vis.jpg', N'/Uploads/References/8324/uv.jpg', NULL, N'/Uploads/References/8324/watermark.jpg', N'/Uploads/References/8324/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_8324 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Yabancılar Pasaportu',
            Country = N'Almanya',
            Description = N'Almanya Yabancılar Pasaportu (009 - Z series (Model 03/17)) [EdisonTD: 536.ALP.009.S.0 - No: 8324]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/8324/vis.jpg',
            UvImagePath = N'/Uploads/References/8324/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/8324/watermark.jpg',
            MicroPrintImagePath = N'/Uploads/References/8324/microprint.jpg'
        WHERE Id = @docId_8324;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_8324;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8324, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8324, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8324, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8324, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8324, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_8324;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8324, 12, N'Yabancılar Pasaportu Dış Kapağı', N'/Uploads/References/8324/extra_1_Cover.jpg', N'Dış kapak, kabartma baskı ve altın/gümüş varak devlet arması', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8324, 99, N'Personalisation', N'/Uploads/References/8324/extra_2_Other.jpg', N'Almanya Yabancılar Pasaportu adli detay görseli (Personalisation)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8324, 99, N'Geçerlilik / Vize Sayfası', N'/Uploads/References/8324/extra_3_Other.jpg', N'Yetkili makam, vize sayfaları numaralandırması ve arka plan güvenlik zemin deseni', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8324, 14, N'Cilt Dikiş İpliği', N'/Uploads/References/8324/extra_4_Binding.jpg', N'Özel bükümlü floresan emniyet dikiş ipliği ve menteşe yapısı', NULL, 9, GETDATE());
END;

-- Doc #8313 (Almanya - Yabancılar Pasaportu)
BEGIN
    DECLARE @docId_8313 INT;
    SELECT @docId_8313 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 8313]%' OR Id = 8313;

    IF @docId_8313 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Yabancılar Pasaportu', N'Almanya', N'Almanya Yabancılar Pasaportu (008 - Z series (Model 03/17)) [EdisonTD: 536.ALP.008.S.0 - No: 8313]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/8313/vis.jpg', N'/Uploads/References/8313/uv.jpg', NULL, N'/Uploads/References/8313/watermark.jpg', N'/Uploads/References/8313/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_8313 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Yabancılar Pasaportu',
            Country = N'Almanya',
            Description = N'Almanya Yabancılar Pasaportu (008 - Z series (Model 03/17)) [EdisonTD: 536.ALP.008.S.0 - No: 8313]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/8313/vis.jpg',
            UvImagePath = N'/Uploads/References/8313/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/8313/watermark.jpg',
            MicroPrintImagePath = N'/Uploads/References/8313/microprint.jpg'
        WHERE Id = @docId_8313;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_8313;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8313, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8313, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8313, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8313, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8313, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_8313;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8313, 12, N'Yabancılar Pasaportu Dış Kapağı', N'/Uploads/References/8313/extra_1_Cover.jpg', N'Dış kapak, kabartma baskı ve altın/gümüş varak devlet arması', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8313, 99, N'Personalisation', N'/Uploads/References/8313/extra_2_Other.jpg', N'Almanya Yabancılar Pasaportu adli detay görseli (Personalisation)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8313, 99, N'Geçerlilik / Vize Sayfası', N'/Uploads/References/8313/extra_3_Other.jpg', N'Yetkili makam, vize sayfaları numaralandırması ve arka plan güvenlik zemin deseni', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8313, 14, N'Cilt Dikiş İpliği', N'/Uploads/References/8313/extra_4_Binding.jpg', N'Özel bükümlü floresan emniyet dikiş ipliği ve menteşe yapısı', NULL, 9, GETDATE());
END;

-- Doc #7647 (Almanya - Yabancılar Pasaportu)
BEGIN
    DECLARE @docId_7647 INT;
    SELECT @docId_7647 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 7647]%' OR Id = 7647;

    IF @docId_7647 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Yabancılar Pasaportu', N'Almanya', N'Almanya Yabancılar Pasaportu (007 - Z series e-Passport model 07/07 (Rear endpaper). Grey cover.) [EdisonTD: 536.ALP.007.S.0 - No: 7647]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/7647/vis.jpg', N'/Uploads/References/7647/uv.jpg', NULL, N'/Uploads/References/7647/watermark.jpg', N'/Uploads/References/7647/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_7647 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Yabancılar Pasaportu',
            Country = N'Almanya',
            Description = N'Almanya Yabancılar Pasaportu (007 - Z series e-Passport model 07/07 (Rear endpaper). Grey cover.) [EdisonTD: 536.ALP.007.S.0 - No: 7647]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/7647/vis.jpg',
            UvImagePath = N'/Uploads/References/7647/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/7647/watermark.jpg',
            MicroPrintImagePath = N'/Uploads/References/7647/microprint.jpg'
        WHERE Id = @docId_7647;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_7647;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_7647, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_7647, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_7647, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_7647, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_7647, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_7647;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_7647, 12, N'Yabancılar Pasaportu Dış Kapağı', N'/Uploads/References/7647/extra_1_Cover.jpg', N'Dış kapak, kabartma baskı ve altın/gümüş varak devlet arması', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_7647, 99, N'Biographical data', N'/Uploads/References/7647/extra_2_Other.jpg', N'Almanya Yabancılar Pasaportu adli detay görseli (Biographical data)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_7647, 14, N'Cilt Dikiş İpliği', N'/Uploads/References/7647/extra_3_Binding.jpg', N'Özel bükümlü floresan emniyet dikiş ipliği ve menteşe yapısı', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_7647, 99, N'Hamili Fotoğrafı ve Biyometri Alanı', N'/Uploads/References/7647/extra_4_Other.jpg', N'Lazer kazıma portre, gölgeli ikincil fotoğraf ve optik güvenlik elemanı', NULL, 9, GETDATE());
END;

-- Doc #5790 (Almanya - Yabancılar Pasaportu)
BEGIN
    DECLARE @docId_5790 INT;
    SELECT @docId_5790 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 5790]%' OR Id = 5790;

    IF @docId_5790 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Yabancılar Pasaportu', N'Almanya', N'Almanya Yabancılar Pasaportu (006 - Z series e-Passport model 07/07 (Rear endpaper). Blue cover.) [EdisonTD: 536.ALP.006.S.0 - No: 5790]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, adli referans belge kaydı.', N'/Uploads/References/5790/vis.jpg', N'/Uploads/References/5790/uv.jpg', NULL, N'/Uploads/References/5790/watermark.jpg', NULL, N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_5790 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Yabancılar Pasaportu',
            Country = N'Almanya',
            Description = N'Almanya Yabancılar Pasaportu (006 - Z series e-Passport model 07/07 (Rear endpaper). Blue cover.) [EdisonTD: 536.ALP.006.S.0 - No: 5790]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/5790/vis.jpg',
            UvImagePath = N'/Uploads/References/5790/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/5790/watermark.jpg',
            MicroPrintImagePath = NULL
        WHERE Id = @docId_5790;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_5790;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5790, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5790, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5790, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5790, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5790, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_5790;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5790, 12, N'Yabancılar Pasaportu Dış Kapağı', N'/Uploads/References/5790/extra_1_Cover.jpg', N'Dış kapak, kabartma baskı ve altın/gümüş varak devlet arması', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5790, 99, N'Biographical data', N'/Uploads/References/5790/extra_2_Other.jpg', N'Almanya Yabancılar Pasaportu adli detay görseli (Biographical data)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5790, 14, N'Cilt Dikiş İpliği', N'/Uploads/References/5790/extra_3_Binding.jpg', N'Özel bükümlü floresan emniyet dikiş ipliği ve menteşe yapısı', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5790, 5, N'İkincil Emniyet Filigranı', N'/Uploads/References/5790/extra_4_Watermark.jpg', N'Kağıt hamuruna gömülü çok tonlu emniyet filigranı ve güvenlik şeridi', N'İletilen Işık', 9, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5790, 99, N'Hamili Fotoğrafı ve Biyometri Alanı', N'/Uploads/References/5790/extra_5_Other.jpg', N'Lazer kazıma portre, gölgeli ikincil fotoğraf ve optik güvenlik elemanı', NULL, 10, GETDATE());
END;

-- Doc #9955 (Almanya - Resmi Pasaport)
BEGIN
    DECLARE @docId_9955 INT;
    SELECT @docId_9955 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 9955]%' OR Id = 9955;

    IF @docId_9955 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Resmi Pasaport', N'Almanya', N'Almanya Resmi Pasaport (011 - model 2024) [EdisonTD: 536.OFP.011.S.0 - No: 9955]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/9955/vis.jpg', N'/Uploads/References/9955/uv.jpg', NULL, N'/Uploads/References/9955/watermark.jpg', N'/Uploads/References/9955/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_9955 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Resmi Pasaport',
            Country = N'Almanya',
            Description = N'Almanya Resmi Pasaport (011 - model 2024) [EdisonTD: 536.OFP.011.S.0 - No: 9955]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/9955/vis.jpg',
            UvImagePath = N'/Uploads/References/9955/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/9955/watermark.jpg',
            MicroPrintImagePath = N'/Uploads/References/9955/microprint.jpg'
        WHERE Id = @docId_9955;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_9955;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9955, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9955, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9955, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9955, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9955, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_9955;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9955, 12, N'Resmi Pasaport Dış Kapağı', N'/Uploads/References/9955/extra_1_Cover.jpg', N'Dış kapak, kabartma baskı ve altın/gümüş varak devlet arması', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9955, 12, N'Resmi Pasaport Dış Kapağı', N'/Uploads/References/9955/extra_2_Cover.jpg', N'Dış kapak, kabartma baskı ve altın/gümüş varak devlet arması', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9955, 99, N'Personalisation', N'/Uploads/References/9955/extra_3_Other.jpg', N'Almanya Resmi Pasaport adli detay görseli (Personalisation)', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9955, 99, N'Geçerlilik / Vize Sayfası', N'/Uploads/References/9955/extra_4_Other.jpg', N'Yetkili makam, vize sayfaları numaralandırması ve arka plan güvenlik zemin deseni', NULL, 9, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9955, 14, N'Cilt Dikiş İpliği', N'/Uploads/References/9955/extra_5_Binding.jpg', N'Özel bükümlü floresan emniyet dikiş ipliği ve menteşe yapısı', NULL, 10, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9955, 99, N'Details', N'/Uploads/References/9955/extra_6_Other.jpg', N'Almanya Resmi Pasaport adli detay görseli (Details)', NULL, 11, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9955, 99, N'Image security (1)', N'/Uploads/References/9955/extra_7_Other.jpg', N'Almanya Resmi Pasaport adli detay görseli (Image security (1))', NULL, 12, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9955, 99, N'Security feature (1)', N'/Uploads/References/9955/extra_8_Other.jpg', N'Almanya Resmi Pasaport adli detay görseli (Security feature (1))', NULL, 13, GETDATE());
END;

-- Doc #8323 (Almanya - Resmi Pasaport)
BEGIN
    DECLARE @docId_8323 INT;
    SELECT @docId_8323 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 8323]%' OR Id = 8323;

    IF @docId_8323 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Resmi Pasaport', N'Almanya', N'Almanya Resmi Pasaport (010 - Model 03/17) [EdisonTD: 536.OFP.010.S.0 - No: 8323]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/8323/vis.jpg', N'/Uploads/References/8323/uv.jpg', NULL, N'/Uploads/References/8323/watermark.jpg', N'/Uploads/References/8323/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_8323 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Resmi Pasaport',
            Country = N'Almanya',
            Description = N'Almanya Resmi Pasaport (010 - Model 03/17) [EdisonTD: 536.OFP.010.S.0 - No: 8323]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/8323/vis.jpg',
            UvImagePath = N'/Uploads/References/8323/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/8323/watermark.jpg',
            MicroPrintImagePath = N'/Uploads/References/8323/microprint.jpg'
        WHERE Id = @docId_8323;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_8323;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8323, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8323, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8323, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8323, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8323, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_8323;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8323, 12, N'Resmi Pasaport Dış Kapağı', N'/Uploads/References/8323/extra_1_Cover.jpg', N'Dış kapak, kabartma baskı ve altın/gümüş varak devlet arması', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8323, 99, N'Personalisation', N'/Uploads/References/8323/extra_2_Other.jpg', N'Almanya Resmi Pasaport adli detay görseli (Personalisation)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8323, 99, N'Geçerlilik / Vize Sayfası', N'/Uploads/References/8323/extra_3_Other.jpg', N'Yetkili makam, vize sayfaları numaralandırması ve arka plan güvenlik zemin deseni', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8323, 14, N'Cilt Dikiş İpliği', N'/Uploads/References/8323/extra_4_Binding.jpg', N'Özel bükümlü floresan emniyet dikiş ipliği ve menteşe yapısı', NULL, 9, GETDATE());
END;

-- Doc #6767 (Almanya - Resmi Pasaport)
BEGIN
    DECLARE @docId_6767 INT;
    SELECT @docId_6767 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 6767]%' OR Id = 6767;

    IF @docId_6767 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Resmi Pasaport', N'Almanya', N'Almanya Resmi Pasaport (009 - Sticker with bearer&#x27;s details on pages 2/3. Model 11/10) [EdisonTD: 536.OFP.009.S.0 - No: 6767]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, adli referans belge kaydı.', N'/Uploads/References/6767/vis.jpg', N'/Uploads/References/6767/uv.jpg', NULL, N'/Uploads/References/6767/watermark.jpg', NULL, N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_6767 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Resmi Pasaport',
            Country = N'Almanya',
            Description = N'Almanya Resmi Pasaport (009 - Sticker with bearer&#x27;s details on pages 2/3. Model 11/10) [EdisonTD: 536.OFP.009.S.0 - No: 6767]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/6767/vis.jpg',
            UvImagePath = N'/Uploads/References/6767/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/6767/watermark.jpg',
            MicroPrintImagePath = NULL
        WHERE Id = @docId_6767;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_6767;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6767, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6767, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6767, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6767, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6767, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_6767;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6767, 12, N'Resmi Pasaport Dış Kapağı', N'/Uploads/References/6767/extra_1_Cover.jpg', N'Dış kapak, kabartma baskı ve altın/gümüş varak devlet arması', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6767, 13, N'Arka Kapak İçi (Rear Endpaper)', N'/Uploads/References/6767/extra_2_Back.jpg', N'Arka kapak içi emniyet zemini ve giyos desenleri', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6767, 99, N'Biographical data', N'/Uploads/References/6767/extra_3_Other.jpg', N'Almanya Resmi Pasaport adli detay görseli (Biographical data)', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6767, 14, N'Cilt Dikiş İpliği', N'/Uploads/References/6767/extra_4_Binding.jpg', N'Özel bükümlü floresan emniyet dikiş ipliği ve menteşe yapısı', NULL, 9, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6767, 99, N'Hamili Fotoğrafı ve Biyometri Alanı', N'/Uploads/References/6767/extra_5_Other.jpg', N'Lazer kazıma portre, gölgeli ikincil fotoğraf ve optik güvenlik elemanı', NULL, 10, GETDATE());
END;

-- Doc #6841 (Almanya - Resmi Pasaport)
BEGIN
    DECLARE @docId_6841 INT;
    SELECT @docId_6841 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 6841]%' OR Id = 6841;

    IF @docId_6841 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Resmi Pasaport', N'Almanya', N'Almanya Resmi Pasaport (008 - Sticker with bearer details affixed to pages 2/3. Model 11/07) [EdisonTD: 536.OFP.008.S.0 - No: 6841]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, adli referans belge kaydı.', N'/Uploads/References/6841/vis.jpg', N'/Uploads/References/6841/uv.jpg', NULL, N'/Uploads/References/6841/watermark.jpg', NULL, N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_6841 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Resmi Pasaport',
            Country = N'Almanya',
            Description = N'Almanya Resmi Pasaport (008 - Sticker with bearer details affixed to pages 2/3. Model 11/07) [EdisonTD: 536.OFP.008.S.0 - No: 6841]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/6841/vis.jpg',
            UvImagePath = N'/Uploads/References/6841/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/6841/watermark.jpg',
            MicroPrintImagePath = NULL
        WHERE Id = @docId_6841;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_6841;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6841, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6841, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6841, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6841, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6841, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_6841;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6841, 12, N'Resmi Pasaport Dış Kapağı', N'/Uploads/References/6841/extra_1_Cover.jpg', N'Dış kapak, kabartma baskı ve altın/gümüş varak devlet arması', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6841, 99, N'Biographical data', N'/Uploads/References/6841/extra_2_Other.jpg', N'Almanya Resmi Pasaport adli detay görseli (Biographical data)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6841, 99, N'Geçerlilik / Vize Sayfası', N'/Uploads/References/6841/extra_3_Other.jpg', N'Yetkili makam, vize sayfaları numaralandırması ve arka plan güvenlik zemin deseni', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6841, 14, N'Cilt Dikiş İpliği', N'/Uploads/References/6841/extra_4_Binding.jpg', N'Özel bükümlü floresan emniyet dikiş ipliği ve menteşe yapısı', NULL, 9, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6841, 99, N'Hamili Fotoğrafı ve Biyometri Alanı', N'/Uploads/References/6841/extra_5_Other.jpg', N'Lazer kazıma portre, gölgeli ikincil fotoğraf ve optik güvenlik elemanı', NULL, 10, GETDATE());
END;

-- Doc #5643 (Almanya - Sticker accompanying children)
BEGIN
    DECLARE @docId_5643 INT;
    SELECT @docId_5643 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 5643]%' OR Id = 5643;

    IF @docId_5643 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Sticker accompanying children', N'Almanya', N'Almanya Sticker accompanying children (002 - Sticker for entering children into the passport.) [EdisonTD: 536.SAC.002.S.0 - No: 5643]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/5643/vis.jpg', N'/Uploads/References/5643/uv.jpg', NULL, NULL, N'/Uploads/References/5643/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_5643 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Sticker accompanying children',
            Country = N'Almanya',
            Description = N'Almanya Sticker accompanying children (002 - Sticker for entering children into the passport.) [EdisonTD: 536.SAC.002.S.0 - No: 5643]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/5643/vis.jpg',
            UvImagePath = N'/Uploads/References/5643/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = NULL,
            MicroPrintImagePath = N'/Uploads/References/5643/microprint.jpg'
        WHERE Id = @docId_5643;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_5643;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5643, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5643, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5643, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5643, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5643, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_5643;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5643, 99, N'Biographical data', N'/Uploads/References/5643/extra_1_Other.jpg', N'Almanya Sticker accompanying children adli detay görseli (Biographical data)', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5643, 99, N'Hamili Fotoğrafı ve Biyometri Alanı', N'/Uploads/References/5643/extra_2_Other.jpg', N'Lazer kazıma portre, gölgeli ikincil fotoğraf ve optik güvenlik elemanı', NULL, 7, GETDATE());
END;

-- Doc #5015 (Almanya - Sticker accompanying children)
BEGIN
    DECLARE @docId_5015 INT;
    SELECT @docId_5015 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 5015]%' OR Id = 5015;

    IF @docId_5015 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Sticker accompanying children', N'Almanya', N'Almanya Sticker accompanying children (001 - Sticker for entering children&#x27;s details.) [EdisonTD: 536.SAC.001.S.0 - No: 5015]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/5015/vis.jpg', N'/Uploads/References/5015/uv.jpg', NULL, NULL, N'/Uploads/References/5015/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_5015 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Sticker accompanying children',
            Country = N'Almanya',
            Description = N'Almanya Sticker accompanying children (001 - Sticker for entering children&#x27;s details.) [EdisonTD: 536.SAC.001.S.0 - No: 5015]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/5015/vis.jpg',
            UvImagePath = N'/Uploads/References/5015/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = NULL,
            MicroPrintImagePath = N'/Uploads/References/5015/microprint.jpg'
        WHERE Id = @docId_5015;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_5015;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5015, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5015, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5015, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5015, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5015, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_5015;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5015, 99, N'Biographical data', N'/Uploads/References/5015/extra_1_Other.jpg', N'Almanya Sticker accompanying children adli detay görseli (Biographical data)', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5015, 99, N'Hamili Fotoğrafı ve Biyometri Alanı', N'/Uploads/References/5015/extra_2_Other.jpg', N'Lazer kazıma portre, gölgeli ikincil fotoğraf ve optik güvenlik elemanı', NULL, 7, GETDATE());
END;

-- Doc #5081 (Almanya - Pasaport)
BEGIN
    DECLARE @docId_5081 INT;
    SELECT @docId_5081 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 5081]%' OR Id = 5081;

    IF @docId_5081 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Pasaport', N'Almanya', N'Almanya Pasaport (002 - Seaman&#x27;s book with watermark consisting of lines.) [EdisonTD: 536.SIB.002.S.0 - No: 5081]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, adli referans belge kaydı.', N'/Uploads/References/5081/vis.jpg', N'/Uploads/References/5081/uv.jpg', NULL, N'/Uploads/References/5081/watermark.jpg', NULL, N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_5081 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Pasaport',
            Country = N'Almanya',
            Description = N'Almanya Pasaport (002 - Seaman&#x27;s book with watermark consisting of lines.) [EdisonTD: 536.SIB.002.S.0 - No: 5081]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/5081/vis.jpg',
            UvImagePath = N'/Uploads/References/5081/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/5081/watermark.jpg',
            MicroPrintImagePath = NULL
        WHERE Id = @docId_5081;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_5081;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5081, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5081, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5081, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5081, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5081, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_5081;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5081, 12, N'Pasaport Dış Kapağı', N'/Uploads/References/5081/extra_1_Cover.jpg', N'Dış kapak, kabartma baskı ve altın/gümüş varak devlet arması', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5081, 99, N'Biographical data', N'/Uploads/References/5081/extra_2_Other.jpg', N'Almanya Pasaport adli detay görseli (Biographical data)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5081, 14, N'Cilt Dikiş İpliği', N'/Uploads/References/5081/extra_3_Binding.jpg', N'Özel bükümlü floresan emniyet dikiş ipliği ve menteşe yapısı', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5081, 99, N'Hamili Fotoğrafı ve Biyometri Alanı', N'/Uploads/References/5081/extra_4_Other.jpg', N'Lazer kazıma portre, gölgeli ikincil fotoğraf ve optik güvenlik elemanı', NULL, 9, GETDATE());
END;

-- Doc #3611 (Almanya - Pasaport)
BEGIN
    DECLARE @docId_3611 INT;
    SELECT @docId_3611 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 3611]%' OR Id = 3611;

    IF @docId_3611 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Pasaport', N'Almanya', N'Almanya Pasaport (001 - Watermark is repeating braided pattern) [EdisonTD: 536.SIB.001.S.0 - No: 3611]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, adli referans belge kaydı.', N'/Uploads/References/3611/vis.jpg', N'/Uploads/References/3611/uv.jpg', NULL, N'/Uploads/References/3611/watermark.jpg', NULL, N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_3611 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Pasaport',
            Country = N'Almanya',
            Description = N'Almanya Pasaport (001 - Watermark is repeating braided pattern) [EdisonTD: 536.SIB.001.S.0 - No: 3611]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/3611/vis.jpg',
            UvImagePath = N'/Uploads/References/3611/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/3611/watermark.jpg',
            MicroPrintImagePath = NULL
        WHERE Id = @docId_3611;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_3611;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_3611, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_3611, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_3611, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_3611, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_3611, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_3611;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_3611, 12, N'Pasaport Dış Kapağı', N'/Uploads/References/3611/extra_1_Cover.jpg', N'Dış kapak, kabartma baskı ve altın/gümüş varak devlet arması', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_3611, 99, N'Biographical data', N'/Uploads/References/3611/extra_2_Other.jpg', N'Almanya Pasaport adli detay görseli (Biographical data)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_3611, 14, N'Cilt Dikiş İpliği', N'/Uploads/References/3611/extra_3_Binding.jpg', N'Özel bükümlü floresan emniyet dikiş ipliği ve menteşe yapısı', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_3611, 99, N'Hamili Fotoğrafı ve Biyometri Alanı', N'/Uploads/References/3611/extra_4_Other.jpg', N'Lazer kazıma portre, gölgeli ikincil fotoğraf ve optik güvenlik elemanı', NULL, 9, GETDATE());
END;

-- Doc #5305 (Almanya - Vize)
BEGIN
    DECLARE @docId_5305 INT;
    SELECT @docId_5305 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 5305]%' OR Id = 5305;

    IF @docId_5305 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Vize', N'Almanya', N'Almanya Vize (001 - Form for affixing the visa) [EdisonTD: 536.DIV.001.S.0 - No: 5305]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, adli referans belge kaydı.', N'/Uploads/References/5305/vis.jpg', N'/Uploads/References/5305/uv.jpg', NULL, N'/Uploads/References/5305/watermark.jpg', NULL, N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_5305 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Vize',
            Country = N'Almanya',
            Description = N'Almanya Vize (001 - Form for affixing the visa) [EdisonTD: 536.DIV.001.S.0 - No: 5305]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/5305/vis.jpg',
            UvImagePath = N'/Uploads/References/5305/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/5305/watermark.jpg',
            MicroPrintImagePath = NULL
        WHERE Id = @docId_5305;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_5305;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5305, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5305, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5305, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5305, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5305, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_5305;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5305, 13, N'Belge Arka Yüz (Back / MRZ)', N'/Uploads/References/5305/extra_1_Back.jpg', N'Belge arka yüzeyi, makine okunabilir ICAO MRZ bandı veya optik unsurlar', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5305, 99, N'Biographical data', N'/Uploads/References/5305/extra_2_Other.jpg', N'Almanya Vize adli detay görseli (Biographical data)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5305, 99, N'Geçerlilik / Vize Sayfası', N'/Uploads/References/5305/extra_3_Other.jpg', N'Yetkili makam, vize sayfaları numaralandırması ve arka plan güvenlik zemin deseni', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5305, 99, N'Hamili Fotoğrafı ve Biyometri Alanı', N'/Uploads/References/5305/extra_4_Other.jpg', N'Lazer kazıma portre, gölgeli ikincil fotoğraf ve optik güvenlik elemanı', NULL, 9, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5305, 1, N'İkincil UV Emisyonu (365 nm)', N'/Uploads/References/5305/extra_5_Uv365.jpg', N'UV-A 365 nm altında floresan güvenlik lifleri ve görünmez baskı detayları', N'365 nm', 10, GETDATE());
END;

-- Doc #4301 (Almanya - Pasaport)
BEGIN
    DECLARE @docId_4301 INT;
    SELECT @docId_4301 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 4301]%' OR Id = 4301;

    IF @docId_4301 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Pasaport', N'Almanya', N'Almanya Pasaport (002 - Small model passport) [EdisonTD: 536.MSP.002.S.0 - No: 4301]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, adli referans belge kaydı.', N'/Uploads/References/4301/vis.jpg', N'/Uploads/References/4301/uv.jpg', NULL, N'/Uploads/References/4301/watermark.jpg', NULL, N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_4301 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Pasaport',
            Country = N'Almanya',
            Description = N'Almanya Pasaport (002 - Small model passport) [EdisonTD: 536.MSP.002.S.0 - No: 4301]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/4301/vis.jpg',
            UvImagePath = N'/Uploads/References/4301/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/4301/watermark.jpg',
            MicroPrintImagePath = NULL
        WHERE Id = @docId_4301;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_4301;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_4301, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_4301, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_4301, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_4301, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_4301, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_4301;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_4301, 12, N'Pasaport Dış Kapağı', N'/Uploads/References/4301/extra_1_Cover.jpg', N'Dış kapak, kabartma baskı ve altın/gümüş varak devlet arması', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_4301, 99, N'Biographical data', N'/Uploads/References/4301/extra_2_Other.jpg', N'Almanya Pasaport adli detay görseli (Biographical data)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_4301, 14, N'Cilt Dikiş İpliği', N'/Uploads/References/4301/extra_3_Binding.jpg', N'Özel bükümlü floresan emniyet dikiş ipliği ve menteşe yapısı', NULL, 8, GETDATE());
END;

-- Doc #6838 (Almanya - Pasaport)
BEGIN
    DECLARE @docId_6838 INT;
    SELECT @docId_6838 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 6838]%' OR Id = 6838;

    IF @docId_6838 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Pasaport', N'Almanya', N'Almanya Pasaport (003 - Sticker with bearer details affixed to pages 2/3 and 4/5.) [EdisonTD: 536.YOP.003.S.0 - No: 6838]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, adli referans belge kaydı.', N'/Uploads/References/6838/vis.jpg', N'/Uploads/References/6838/uv.jpg', NULL, N'/Uploads/References/6838/watermark.jpg', NULL, N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_6838 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Pasaport',
            Country = N'Almanya',
            Description = N'Almanya Pasaport (003 - Sticker with bearer details affixed to pages 2/3 and 4/5.) [EdisonTD: 536.YOP.003.S.0 - No: 6838]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/6838/vis.jpg',
            UvImagePath = N'/Uploads/References/6838/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/6838/watermark.jpg',
            MicroPrintImagePath = NULL
        WHERE Id = @docId_6838;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_6838;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6838, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6838, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6838, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6838, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6838, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_6838;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6838, 12, N'Pasaport Dış Kapağı', N'/Uploads/References/6838/extra_1_Cover.jpg', N'Dış kapak, kabartma baskı ve altın/gümüş varak devlet arması', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6838, 99, N'Biographical data', N'/Uploads/References/6838/extra_2_Other.jpg', N'Almanya Pasaport adli detay görseli (Biographical data)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6838, 99, N'Geçerlilik / Vize Sayfası', N'/Uploads/References/6838/extra_3_Other.jpg', N'Yetkili makam, vize sayfaları numaralandırması ve arka plan güvenlik zemin deseni', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6838, 14, N'Cilt Dikiş İpliği', N'/Uploads/References/6838/extra_4_Binding.jpg', N'Özel bükümlü floresan emniyet dikiş ipliği ve menteşe yapısı', NULL, 9, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6838, 99, N'Hamili Fotoğrafı ve Biyometri Alanı', N'/Uploads/References/6838/extra_5_Other.jpg', N'Lazer kazıma portre, gölgeli ikincil fotoğraf ve optik güvenlik elemanı', NULL, 10, GETDATE());
END;

-- Doc #6762 (Almanya - Seyahat Belgesi)
BEGIN
    DECLARE @docId_6762 INT;
    SELECT @docId_6762 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 6762]%' OR Id = 6762;

    IF @docId_6762 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Seyahat Belgesi', N'Almanya', N'Almanya Seyahat Belgesi (003 - Sticker with bearer&#x27;s details on pages 2 and 3.) [EdisonTD: 536.TTD.003.S.0 - No: 6762]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, adli referans belge kaydı.', N'/Uploads/References/6762/vis.jpg', N'/Uploads/References/6762/uv.jpg', NULL, N'/Uploads/References/6762/watermark.jpg', NULL, N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_6762 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Seyahat Belgesi',
            Country = N'Almanya',
            Description = N'Almanya Seyahat Belgesi (003 - Sticker with bearer&#x27;s details on pages 2 and 3.) [EdisonTD: 536.TTD.003.S.0 - No: 6762]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/6762/vis.jpg',
            UvImagePath = N'/Uploads/References/6762/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/6762/watermark.jpg',
            MicroPrintImagePath = NULL
        WHERE Id = @docId_6762;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_6762;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6762, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6762, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6762, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6762, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6762, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_6762;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6762, 12, N'Seyahat Belgesi Dış Kapağı', N'/Uploads/References/6762/extra_1_Cover.jpg', N'Dış kapak, kabartma baskı ve altın/gümüş varak devlet arması', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6762, 99, N'Biographical data', N'/Uploads/References/6762/extra_2_Other.jpg', N'Almanya Seyahat Belgesi adli detay görseli (Biographical data)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6762, 99, N'Details', N'/Uploads/References/6762/extra_3_Other.jpg', N'Almanya Seyahat Belgesi adli detay görseli (Details)', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6762, 14, N'Cilt Dikiş İpliği', N'/Uploads/References/6762/extra_4_Binding.jpg', N'Özel bükümlü floresan emniyet dikiş ipliği ve menteşe yapısı', NULL, 9, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6762, 99, N'Hamili Fotoğrafı ve Biyometri Alanı', N'/Uploads/References/6762/extra_5_Other.jpg', N'Lazer kazıma portre, gölgeli ikincil fotoğraf ve optik güvenlik elemanı', NULL, 10, GETDATE());
END;

-- Doc #4975 (Almanya - Seyahat Belgesi)
BEGIN
    DECLARE @docId_4975 INT;
    SELECT @docId_4975 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 4975]%' OR Id = 4975;

    IF @docId_4975 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Seyahat Belgesi', N'Almanya', N'Almanya Seyahat Belgesi (002 - Temporary passport A series.) [EdisonTD: 536.TTD.002.S.0 - No: 4975]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/4975/vis.jpg', N'/Uploads/References/4975/uv.jpg', NULL, N'/Uploads/References/4975/watermark.jpg', N'/Uploads/References/4975/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_4975 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Seyahat Belgesi',
            Country = N'Almanya',
            Description = N'Almanya Seyahat Belgesi (002 - Temporary passport A series.) [EdisonTD: 536.TTD.002.S.0 - No: 4975]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/4975/vis.jpg',
            UvImagePath = N'/Uploads/References/4975/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/4975/watermark.jpg',
            MicroPrintImagePath = N'/Uploads/References/4975/microprint.jpg'
        WHERE Id = @docId_4975;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_4975;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_4975, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_4975, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_4975, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_4975, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_4975, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_4975;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_4975, 12, N'Seyahat Belgesi Dış Kapağı', N'/Uploads/References/4975/extra_1_Cover.jpg', N'Dış kapak, kabartma baskı ve altın/gümüş varak devlet arması', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_4975, 99, N'Biographical data', N'/Uploads/References/4975/extra_2_Other.jpg', N'Almanya Seyahat Belgesi adli detay görseli (Biographical data)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_4975, 14, N'Cilt Dikiş İpliği', N'/Uploads/References/4975/extra_3_Binding.jpg', N'Özel bükümlü floresan emniyet dikiş ipliği ve menteşe yapısı', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_4975, 99, N'Hamili Fotoğrafı ve Biyometri Alanı', N'/Uploads/References/4975/extra_4_Other.jpg', N'Lazer kazıma portre, gölgeli ikincil fotoğraf ve optik güvenlik elemanı', NULL, 9, GETDATE());
END;

-- Doc #5482 (Almanya - Pasaport)
BEGIN
    DECLARE @docId_5482 INT;
    SELECT @docId_5482 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 5482]%' OR Id = 5482;

    IF @docId_5482 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Pasaport', N'Almanya', N'Almanya Pasaport (001 - Collective document for school trips within the EU.) [EdisonTD: 536.CLP.001.S.0 - No: 5482]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, adli referans belge kaydı.', N'/Uploads/References/5482/vis.jpg', N'/Uploads/References/5482/uv.jpg', NULL, N'/Uploads/References/5482/watermark.jpg', NULL, N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_5482 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Pasaport',
            Country = N'Almanya',
            Description = N'Almanya Pasaport (001 - Collective document for school trips within the EU.) [EdisonTD: 536.CLP.001.S.0 - No: 5482]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/5482/vis.jpg',
            UvImagePath = N'/Uploads/References/5482/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/5482/watermark.jpg',
            MicroPrintImagePath = NULL
        WHERE Id = @docId_5482;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_5482;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5482, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5482, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5482, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5482, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5482, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_5482;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5482, 13, N'Belge Arka Yüz (Back / MRZ)', N'/Uploads/References/5482/extra_1_Back.jpg', N'Belge arka yüzeyi, makine okunabilir ICAO MRZ bandı veya optik unsurlar', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5482, 99, N'Biographical data', N'/Uploads/References/5482/extra_2_Other.jpg', N'Almanya Pasaport adli detay görseli (Biographical data)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5482, 99, N'Hamili Fotoğrafı ve Biyometri Alanı', N'/Uploads/References/5482/extra_3_Other.jpg', N'Lazer kazıma portre, gölgeli ikincil fotoğraf ve optik güvenlik elemanı', NULL, 8, GETDATE());
END;

-- Doc #6961 (Almanya - İkamet İzni Kartı)
BEGIN
    DECLARE @docId_6961 INT;
    SELECT @docId_6961 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 6961]%' OR Id = 6961;

    IF @docId_6961 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'İkamet İzni Kartı', N'Almanya', N'Almanya İkamet İzni Kartı (006 - ZUSATSBLATT. Belongs to the Aufenthaltstitel, Aufenthaltskarte and Aufenthaltserlaubnis.) [EdisonTD: 536.PRP.006.S.0 - No: 6961]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, adli referans belge kaydı.', N'/Uploads/References/6961/vis.jpg', N'/Uploads/References/6961/uv.jpg', NULL, N'/Uploads/References/6961/watermark.jpg', NULL, N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_6961 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'İkamet İzni Kartı',
            Country = N'Almanya',
            Description = N'Almanya İkamet İzni Kartı (006 - ZUSATSBLATT. Belongs to the Aufenthaltstitel, Aufenthaltskarte and Aufenthaltserlaubnis.) [EdisonTD: 536.PRP.006.S.0 - No: 6961]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/6961/vis.jpg',
            UvImagePath = N'/Uploads/References/6961/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/6961/watermark.jpg',
            MicroPrintImagePath = NULL
        WHERE Id = @docId_6961;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_6961;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6961, 1, N'Biyometrik Vesikalık Portre', 45, 75, 220, 280);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6961, 2, N'ICAO TD1 3-Satırlı MRZ Bandı', 30, 390, 740, 110);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6961, 3, N'Seri / Belge Numarası', 480, 55, 280, 45);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6961, 4, N'Hamili Kimlik ve Doğum Bilgileri', 290, 110, 470, 190);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6961, 6, N'Optik Değişken Eleman / Kinegram', 200, 180, 140, 140);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_6961;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6961, 13, N'Belge Arka Yüz (Back / MRZ)', N'/Uploads/References/6961/extra_1_Back.jpg', N'Belge arka yüzeyi, makine okunabilir ICAO MRZ bandı veya optik unsurlar', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6961, 99, N'Biographical data', N'/Uploads/References/6961/extra_2_Other.jpg', N'Almanya İkamet İzni Kartı adli detay görseli (Biographical data)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6961, 99, N'Geçerlilik / Vize Sayfası', N'/Uploads/References/6961/extra_3_Other.jpg', N'Yetkili makam, vize sayfaları numaralandırması ve arka plan güvenlik zemin deseni', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6961, 99, N'Details', N'/Uploads/References/6961/extra_4_Other.jpg', N'Almanya İkamet İzni Kartı adli detay görseli (Details)', NULL, 9, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6961, 99, N'Hamili Fotoğrafı ve Biyometri Alanı', N'/Uploads/References/6961/extra_5_Other.jpg', N'Lazer kazıma portre, gölgeli ikincil fotoğraf ve optik güvenlik elemanı', NULL, 10, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6961, 1, N'İkincil UV Emisyonu (365 nm)', N'/Uploads/References/6961/extra_6_Uv365.jpg', N'UV-A 365 nm altında floresan güvenlik lifleri ve görünmez baskı detayları', N'365 nm', 11, GETDATE());
END;

-- Doc #6893 (Almanya - İkamet İzni Kartı)
BEGIN
    DECLARE @docId_6893 INT;
    SELECT @docId_6893 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 6893]%' OR Id = 6893;

    IF @docId_6893 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'İkamet İzni Kartı', N'Almanya', N'Almanya İkamet İzni Kartı (005 - Model 2011.  The corresponding &quot;Zusatsblatt&quot; is included separately in EdisonTD. Permanent residence permit model 006.) [EdisonTD: 536.PRP.005.S.0 - No: 6893]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, adli referans belge kaydı.', N'/Uploads/References/6893/vis.jpg', N'/Uploads/References/6893/uv.jpg', NULL, NULL, NULL, N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_6893 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'İkamet İzni Kartı',
            Country = N'Almanya',
            Description = N'Almanya İkamet İzni Kartı (005 - Model 2011.  The corresponding &quot;Zusatsblatt&quot; is included separately in EdisonTD. Permanent residence permit model 006.) [EdisonTD: 536.PRP.005.S.0 - No: 6893]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/6893/vis.jpg',
            UvImagePath = N'/Uploads/References/6893/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = NULL,
            MicroPrintImagePath = NULL
        WHERE Id = @docId_6893;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_6893;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6893, 1, N'Biyometrik Vesikalık Portre', 45, 75, 220, 280);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6893, 2, N'ICAO TD1 3-Satırlı MRZ Bandı', 30, 390, 740, 110);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6893, 3, N'Seri / Belge Numarası', 480, 55, 280, 45);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6893, 4, N'Hamili Kimlik ve Doğum Bilgileri', 290, 110, 470, 190);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6893, 6, N'Optik Değişken Eleman / Kinegram', 200, 180, 140, 140);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_6893;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6893, 13, N'Belge Arka Yüz (Back / MRZ)', N'/Uploads/References/6893/extra_1_Back.jpg', N'Belge arka yüzeyi, makine okunabilir ICAO MRZ bandı veya optik unsurlar', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6893, 99, N'Biographical data', N'/Uploads/References/6893/extra_2_Other.jpg', N'Almanya İkamet İzni Kartı adli detay görseli (Biographical data)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6893, 99, N'Geçerlilik / Vize Sayfası', N'/Uploads/References/6893/extra_3_Other.jpg', N'Yetkili makam, vize sayfaları numaralandırması ve arka plan güvenlik zemin deseni', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6893, 99, N'Substrate', N'/Uploads/References/6893/extra_4_Other.jpg', N'Almanya İkamet İzni Kartı adli detay görseli (Substrate)', NULL, 9, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6893, 99, N'Hamili Fotoğrafı ve Biyometri Alanı', N'/Uploads/References/6893/extra_5_Other.jpg', N'Lazer kazıma portre, gölgeli ikincil fotoğraf ve optik güvenlik elemanı', NULL, 10, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6893, 99, N'Details', N'/Uploads/References/6893/extra_6_Other.jpg', N'Almanya İkamet İzni Kartı adli detay görseli (Details)', NULL, 11, GETDATE());
END;

-- Doc #5030 (Almanya - İkamet İzni Kartı)
BEGIN
    DECLARE @docId_5030 INT;
    SELECT @docId_5030 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 5030]%' OR Id = 5030;

    IF @docId_5030 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'İkamet İzni Kartı', N'Almanya', N'Almanya İkamet İzni Kartı (004 - Aufenthaltserlaubnis, uniform format of residence permit with photograph of bearer.) [EdisonTD: 536.PRP.004.S.0 - No: 5030]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/5030/vis.jpg', N'/Uploads/References/5030/uv.jpg', NULL, NULL, N'/Uploads/References/5030/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_5030 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'İkamet İzni Kartı',
            Country = N'Almanya',
            Description = N'Almanya İkamet İzni Kartı (004 - Aufenthaltserlaubnis, uniform format of residence permit with photograph of bearer.) [EdisonTD: 536.PRP.004.S.0 - No: 5030]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/5030/vis.jpg',
            UvImagePath = N'/Uploads/References/5030/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = NULL,
            MicroPrintImagePath = N'/Uploads/References/5030/microprint.jpg'
        WHERE Id = @docId_5030;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_5030;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5030, 1, N'Biyometrik Vesikalık Portre', 45, 75, 220, 280);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5030, 2, N'ICAO TD1 3-Satırlı MRZ Bandı', 30, 390, 740, 110);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5030, 3, N'Seri / Belge Numarası', 480, 55, 280, 45);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5030, 4, N'Hamili Kimlik ve Doğum Bilgileri', 290, 110, 470, 190);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5030, 6, N'Optik Değişken Eleman / Kinegram', 200, 180, 140, 140);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_5030;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5030, 99, N'Biographical data', N'/Uploads/References/5030/extra_1_Other.jpg', N'Almanya İkamet İzni Kartı adli detay görseli (Biographical data)', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5030, 99, N'Hamili Fotoğrafı ve Biyometri Alanı', N'/Uploads/References/5030/extra_2_Other.jpg', N'Lazer kazıma portre, gölgeli ikincil fotoğraf ve optik güvenlik elemanı', NULL, 7, GETDATE());
END;

-- Doc #6444 (Almanya - İkamet İzni Kartı)
BEGIN
    DECLARE @docId_6444 INT;
    SELECT @docId_6444 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 6444]%' OR Id = 6444;

    IF @docId_6444 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'İkamet İzni Kartı', N'Almanya', N'Almanya İkamet İzni Kartı (003 - Niederlassungserlaubnis, uniform format AUFENTHALTSTITEL) [EdisonTD: 536.PRP.003.S.0 - No: 6444]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/6444/vis.jpg', N'/Uploads/References/6444/uv.jpg', NULL, NULL, N'/Uploads/References/6444/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_6444 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'İkamet İzni Kartı',
            Country = N'Almanya',
            Description = N'Almanya İkamet İzni Kartı (003 - Niederlassungserlaubnis, uniform format AUFENTHALTSTITEL) [EdisonTD: 536.PRP.003.S.0 - No: 6444]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/6444/vis.jpg',
            UvImagePath = N'/Uploads/References/6444/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = NULL,
            MicroPrintImagePath = N'/Uploads/References/6444/microprint.jpg'
        WHERE Id = @docId_6444;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_6444;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6444, 1, N'Biyometrik Vesikalık Portre', 45, 75, 220, 280);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6444, 2, N'ICAO TD1 3-Satırlı MRZ Bandı', 30, 390, 740, 110);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6444, 3, N'Seri / Belge Numarası', 480, 55, 280, 45);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6444, 4, N'Hamili Kimlik ve Doğum Bilgileri', 290, 110, 470, 190);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6444, 6, N'Optik Değişken Eleman / Kinegram', 200, 180, 140, 140);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_6444;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6444, 99, N'Biographical data', N'/Uploads/References/6444/extra_1_Other.jpg', N'Almanya İkamet İzni Kartı adli detay görseli (Biographical data)', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6444, 99, N'Geçerlilik / Vize Sayfası', N'/Uploads/References/6444/extra_2_Other.jpg', N'Yetkili makam, vize sayfaları numaralandırması ve arka plan güvenlik zemin deseni', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6444, 99, N'Hamili Fotoğrafı ve Biyometri Alanı', N'/Uploads/References/6444/extra_3_Other.jpg', N'Lazer kazıma portre, gölgeli ikincil fotoğraf ve optik güvenlik elemanı', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6444, 13, N'Belge Arka Yüz (Back / MRZ)', N'/Uploads/References/6444/extra_4_Back.jpg', N'Belge arka yüzeyi, makine okunabilir ICAO MRZ bandı veya optik unsurlar', NULL, 9, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6444, 99, N'Security features', N'/Uploads/References/6444/extra_5_Other.jpg', N'Almanya İkamet İzni Kartı adli detay görseli (Security features)', NULL, 10, GETDATE());
END;

-- Doc #5009 (Almanya - İkamet İzni Kartı)
BEGIN
    DECLARE @docId_5009 INT;
    SELECT @docId_5009 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 5009]%' OR Id = 5009;

    IF @docId_5009 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'İkamet İzni Kartı', N'Almanya', N'Almanya İkamet İzni Kartı (002 - Permanent Residence Permit, triptych, Z series.) [EdisonTD: 536.PRP.002.S.0 - No: 5009]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, adli referans belge kaydı.', N'/Uploads/References/5009/vis.jpg', N'/Uploads/References/5009/uv.jpg', NULL, N'/Uploads/References/5009/watermark.jpg', NULL, N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_5009 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'İkamet İzni Kartı',
            Country = N'Almanya',
            Description = N'Almanya İkamet İzni Kartı (002 - Permanent Residence Permit, triptych, Z series.) [EdisonTD: 536.PRP.002.S.0 - No: 5009]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/5009/vis.jpg',
            UvImagePath = N'/Uploads/References/5009/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/5009/watermark.jpg',
            MicroPrintImagePath = NULL
        WHERE Id = @docId_5009;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_5009;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5009, 1, N'Biyometrik Vesikalık Portre', 45, 75, 220, 280);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5009, 2, N'ICAO TD1 3-Satırlı MRZ Bandı', 30, 390, 740, 110);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5009, 3, N'Seri / Belge Numarası', 480, 55, 280, 45);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5009, 4, N'Hamili Kimlik ve Doğum Bilgileri', 290, 110, 470, 190);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5009, 6, N'Optik Değişken Eleman / Kinegram', 200, 180, 140, 140);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_5009;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5009, 13, N'Belge Arka Yüz (Back / MRZ)', N'/Uploads/References/5009/extra_1_Back.jpg', N'Belge arka yüzeyi, makine okunabilir ICAO MRZ bandı veya optik unsurlar', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5009, 99, N'Format of appearance', N'/Uploads/References/5009/extra_2_Other.jpg', N'Almanya İkamet İzni Kartı adli detay görseli (Format of appearance)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5009, 99, N'Format of appearance', N'/Uploads/References/5009/extra_3_Other.jpg', N'Almanya İkamet İzni Kartı adli detay görseli (Format of appearance)', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5009, 99, N'Biographical data', N'/Uploads/References/5009/extra_4_Other.jpg', N'Almanya İkamet İzni Kartı adli detay görseli (Biographical data)', NULL, 9, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5009, 99, N'Hamili Fotoğrafı ve Biyometri Alanı', N'/Uploads/References/5009/extra_5_Other.jpg', N'Lazer kazıma portre, gölgeli ikincil fotoğraf ve optik güvenlik elemanı', NULL, 10, GETDATE());
END;

-- Doc #5006 (Almanya - İkamet İzni Kartı)
BEGIN
    DECLARE @docId_5006 INT;
    SELECT @docId_5006 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 5006]%' OR Id = 5006;

    IF @docId_5006 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'İkamet İzni Kartı', N'Almanya', N'Almanya İkamet İzni Kartı (001 - Permanent Residence Permit, triptych, W series.) [EdisonTD: 536.PRP.001.S.0 - No: 5006]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, adli referans belge kaydı.', N'/Uploads/References/5006/vis.jpg', N'/Uploads/References/5006/uv.jpg', NULL, N'/Uploads/References/5006/watermark.jpg', NULL, N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_5006 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'İkamet İzni Kartı',
            Country = N'Almanya',
            Description = N'Almanya İkamet İzni Kartı (001 - Permanent Residence Permit, triptych, W series.) [EdisonTD: 536.PRP.001.S.0 - No: 5006]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/5006/vis.jpg',
            UvImagePath = N'/Uploads/References/5006/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/5006/watermark.jpg',
            MicroPrintImagePath = NULL
        WHERE Id = @docId_5006;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_5006;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5006, 1, N'Biyometrik Vesikalık Portre', 45, 75, 220, 280);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5006, 2, N'ICAO TD1 3-Satırlı MRZ Bandı', 30, 390, 740, 110);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5006, 3, N'Seri / Belge Numarası', 480, 55, 280, 45);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5006, 4, N'Hamili Kimlik ve Doğum Bilgileri', 290, 110, 470, 190);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5006, 6, N'Optik Değişken Eleman / Kinegram', 200, 180, 140, 140);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_5006;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5006, 13, N'Belge Arka Yüz (Back / MRZ)', N'/Uploads/References/5006/extra_1_Back.jpg', N'Belge arka yüzeyi, makine okunabilir ICAO MRZ bandı veya optik unsurlar', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5006, 99, N'Format of appearance', N'/Uploads/References/5006/extra_2_Other.jpg', N'Almanya İkamet İzni Kartı adli detay görseli (Format of appearance)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5006, 99, N'Format of appearance', N'/Uploads/References/5006/extra_3_Other.jpg', N'Almanya İkamet İzni Kartı adli detay görseli (Format of appearance)', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5006, 99, N'Biographical data', N'/Uploads/References/5006/extra_4_Other.jpg', N'Almanya İkamet İzni Kartı adli detay görseli (Biographical data)', NULL, 9, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5006, 99, N'Hamili Fotoğrafı ve Biyometri Alanı', N'/Uploads/References/5006/extra_5_Other.jpg', N'Lazer kazıma portre, gölgeli ikincil fotoğraf ve optik güvenlik elemanı', NULL, 10, GETDATE());
END;

-- Doc #5012 (Almanya - Temporary Resident Permit)
BEGIN
    DECLARE @docId_5012 INT;
    SELECT @docId_5012 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 5012]%' OR Id = 5012;

    IF @docId_5012 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Temporary Resident Permit', N'Almanya', N'Almanya Temporary Resident Permit (006 - Aufenthaltsberechtigung, uniform format residence permit with photograph of bearer.) [EdisonTD: 536.TRP.006.S.0 - No: 5012]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/5012/vis.jpg', N'/Uploads/References/5012/uv.jpg', NULL, NULL, N'/Uploads/References/5012/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_5012 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Temporary Resident Permit',
            Country = N'Almanya',
            Description = N'Almanya Temporary Resident Permit (006 - Aufenthaltsberechtigung, uniform format residence permit with photograph of bearer.) [EdisonTD: 536.TRP.006.S.0 - No: 5012]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/5012/vis.jpg',
            UvImagePath = N'/Uploads/References/5012/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = NULL,
            MicroPrintImagePath = N'/Uploads/References/5012/microprint.jpg'
        WHERE Id = @docId_5012;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_5012;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5012, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5012, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5012, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5012, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5012, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_5012;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5012, 99, N'Biographical data', N'/Uploads/References/5012/extra_1_Other.jpg', N'Almanya Temporary Resident Permit adli detay görseli (Biographical data)', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5012, 99, N'Hamili Fotoğrafı ve Biyometri Alanı', N'/Uploads/References/5012/extra_2_Other.jpg', N'Lazer kazıma portre, gölgeli ikincil fotoğraf ve optik güvenlik elemanı', NULL, 7, GETDATE());
END;

-- Doc #5011 (Almanya - Temporary Resident Permit)
BEGIN
    DECLARE @docId_5011 INT;
    SELECT @docId_5011 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 5011]%' OR Id = 5011;

    IF @docId_5011 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Temporary Resident Permit', N'Almanya', N'Almanya Temporary Resident Permit (005 - Aufenthaltsbefugnis; uniform format residence document with photograph of bearer) [EdisonTD: 536.TRP.005.S.0 - No: 5011]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/5011/vis.jpg', N'/Uploads/References/5011/uv.jpg', NULL, NULL, N'/Uploads/References/5011/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_5011 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Temporary Resident Permit',
            Country = N'Almanya',
            Description = N'Almanya Temporary Resident Permit (005 - Aufenthaltsbefugnis; uniform format residence document with photograph of bearer) [EdisonTD: 536.TRP.005.S.0 - No: 5011]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/5011/vis.jpg',
            UvImagePath = N'/Uploads/References/5011/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = NULL,
            MicroPrintImagePath = N'/Uploads/References/5011/microprint.jpg'
        WHERE Id = @docId_5011;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_5011;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5011, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5011, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5011, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5011, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5011, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_5011;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5011, 99, N'Biographical data', N'/Uploads/References/5011/extra_1_Other.jpg', N'Almanya Temporary Resident Permit adli detay görseli (Biographical data)', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5011, 99, N'Hamili Fotoğrafı ve Biyometri Alanı', N'/Uploads/References/5011/extra_2_Other.jpg', N'Lazer kazıma portre, gölgeli ikincil fotoğraf ve optik güvenlik elemanı', NULL, 7, GETDATE());
END;

-- Doc #5010 (Almanya - Temporary Resident Permit)
BEGIN
    DECLARE @docId_5010 INT;
    SELECT @docId_5010 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 5010]%' OR Id = 5010;

    IF @docId_5010 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Temporary Resident Permit', N'Almanya', N'Almanya Temporary Resident Permit (004 - Aufenthaltsbewilligung; uniform format residence document with photograph of bearer.) [EdisonTD: 536.TRP.004.S.0 - No: 5010]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/5010/vis.jpg', N'/Uploads/References/5010/uv.jpg', NULL, NULL, N'/Uploads/References/5010/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_5010 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Temporary Resident Permit',
            Country = N'Almanya',
            Description = N'Almanya Temporary Resident Permit (004 - Aufenthaltsbewilligung; uniform format residence document with photograph of bearer.) [EdisonTD: 536.TRP.004.S.0 - No: 5010]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/5010/vis.jpg',
            UvImagePath = N'/Uploads/References/5010/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = NULL,
            MicroPrintImagePath = N'/Uploads/References/5010/microprint.jpg'
        WHERE Id = @docId_5010;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_5010;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5010, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5010, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5010, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5010, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5010, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_5010;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5010, 99, N'Biographical data', N'/Uploads/References/5010/extra_1_Other.jpg', N'Almanya Temporary Resident Permit adli detay görseli (Biographical data)', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5010, 99, N'Hamili Fotoğrafı ve Biyometri Alanı', N'/Uploads/References/5010/extra_2_Other.jpg', N'Lazer kazıma portre, gölgeli ikincil fotoğraf ve optik güvenlik elemanı', NULL, 7, GETDATE());
END;

-- Doc #4092 (Almanya - Temporary Resident Permit)
BEGIN
    DECLARE @docId_4092 INT;
    SELECT @docId_4092 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 4092]%' OR Id = 4092;

    IF @docId_4092 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Temporary Resident Permit', N'Almanya', N'Almanya Temporary Resident Permit (003 - Uniform-format residence-permit) [EdisonTD: 536.TRP.003.S.0 - No: 4092]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/4092/vis.jpg', N'/Uploads/References/4092/uv.jpg', NULL, NULL, N'/Uploads/References/4092/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_4092 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Temporary Resident Permit',
            Country = N'Almanya',
            Description = N'Almanya Temporary Resident Permit (003 - Uniform-format residence-permit) [EdisonTD: 536.TRP.003.S.0 - No: 4092]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/4092/vis.jpg',
            UvImagePath = N'/Uploads/References/4092/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = NULL,
            MicroPrintImagePath = N'/Uploads/References/4092/microprint.jpg'
        WHERE Id = @docId_4092;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_4092;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_4092, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_4092, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_4092, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_4092, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_4092, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_4092;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_4092, 99, N'Biographical data', N'/Uploads/References/4092/extra_1_Other.jpg', N'Almanya Temporary Resident Permit adli detay görseli (Biographical data)', NULL, 6, GETDATE());
END;

-- Doc #8654 (Almanya - Vize)
BEGIN
    DECLARE @docId_8654 INT;
    SELECT @docId_8654 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 8654]%' OR Id = 8654;

    IF @docId_8654 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Vize', N'Almanya', N'Almanya Vize (005 - EU format (Model 2018)) [EdisonTD: 536.VSA.005.S.0 - No: 8654]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/8654/vis.jpg', N'/Uploads/References/8654/uv.jpg', NULL, NULL, N'/Uploads/References/8654/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_8654 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Vize',
            Country = N'Almanya',
            Description = N'Almanya Vize (005 - EU format (Model 2018)) [EdisonTD: 536.VSA.005.S.0 - No: 8654]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/8654/vis.jpg',
            UvImagePath = N'/Uploads/References/8654/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = NULL,
            MicroPrintImagePath = N'/Uploads/References/8654/microprint.jpg'
        WHERE Id = @docId_8654;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_8654;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8654, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8654, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8654, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8654, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8654, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_8654;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8654, 99, N'Personalisation', N'/Uploads/References/8654/extra_1_Other.jpg', N'Almanya Vize adli detay görseli (Personalisation)', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8654, 99, N'Substrate security paper (1)', N'/Uploads/References/8654/extra_2_Other.jpg', N'Almanya Vize adli detay görseli (Substrate security paper (1))', NULL, 7, GETDATE());
END;

-- Doc #7231 (Almanya - Vize)
BEGIN
    DECLARE @docId_7231 INT;
    SELECT @docId_7231 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 7231]%' OR Id = 7231;

    IF @docId_7231 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Vize', N'Almanya', N'Almanya Vize (004 - DEUTSCHLAND printed in the MRZ) [EdisonTD: 536.VSA.004.S.0 - No: 7231]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/7231/vis.jpg', N'/Uploads/References/7231/uv.jpg', NULL, NULL, N'/Uploads/References/7231/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_7231 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Vize',
            Country = N'Almanya',
            Description = N'Almanya Vize (004 - DEUTSCHLAND printed in the MRZ) [EdisonTD: 536.VSA.004.S.0 - No: 7231]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/7231/vis.jpg',
            UvImagePath = N'/Uploads/References/7231/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = NULL,
            MicroPrintImagePath = N'/Uploads/References/7231/microprint.jpg'
        WHERE Id = @docId_7231;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_7231;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_7231, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_7231, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_7231, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_7231, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_7231, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_7231;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_7231, 99, N'Biographical data', N'/Uploads/References/7231/extra_1_Other.jpg', N'Almanya Vize adli detay görseli (Biographical data)', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_7231, 99, N'Hamili Fotoğrafı ve Biyometri Alanı', N'/Uploads/References/7231/extra_2_Other.jpg', N'Lazer kazıma portre, gölgeli ikincil fotoğraf ve optik güvenlik elemanı', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_7231, 13, N'Belge Arka Yüz (Back / MRZ)', N'/Uploads/References/7231/extra_3_Back.jpg', N'Belge arka yüzeyi, makine okunabilir ICAO MRZ bandı veya optik unsurlar', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_7231, 13, N'Belge Arka Yüz (Back / MRZ)', N'/Uploads/References/7231/extra_4_Back.jpg', N'Belge arka yüzeyi, makine okunabilir ICAO MRZ bandı veya optik unsurlar', NULL, 9, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_7231, 99, N'Security features', N'/Uploads/References/7231/extra_5_Other.jpg', N'Almanya Vize adli detay görseli (Security features)', NULL, 10, GETDATE());
END;

-- Doc #8968 (Almanya - Yabancılar Pasaportu)
BEGIN
    DECLARE @docId_8968 INT;
    SELECT @docId_8968 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 8968]%' OR Id = 8968;

    IF @docId_8968 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Yabancılar Pasaportu', N'Almanya', N'Almanya Yabancılar Pasaportu (003 - Protokollausweis für Diplomaten (model 2019)) [EdisonTD: 536.AIC.003.S.0 - No: 8968]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/8968/vis.jpg', N'/Uploads/References/8968/uv.jpg', NULL, NULL, N'/Uploads/References/8968/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_8968 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Yabancılar Pasaportu',
            Country = N'Almanya',
            Description = N'Almanya Yabancılar Pasaportu (003 - Protokollausweis für Diplomaten (model 2019)) [EdisonTD: 536.AIC.003.S.0 - No: 8968]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/8968/vis.jpg',
            UvImagePath = N'/Uploads/References/8968/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = NULL,
            MicroPrintImagePath = N'/Uploads/References/8968/microprint.jpg'
        WHERE Id = @docId_8968;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_8968;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8968, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8968, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8968, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8968, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8968, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_8968;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8968, 13, N'Belge Arka Yüz (Back / MRZ)', N'/Uploads/References/8968/extra_1_Back.jpg', N'Belge arka yüzeyi, makine okunabilir ICAO MRZ bandı veya optik unsurlar', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8968, 99, N'Personalisation', N'/Uploads/References/8968/extra_2_Other.jpg', N'Almanya Yabancılar Pasaportu adli detay görseli (Personalisation)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8968, 99, N'Authorization method', N'/Uploads/References/8968/extra_3_Other.jpg', N'Almanya Yabancılar Pasaportu adli detay görseli (Authorization method)', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8968, 99, N'Image security (1)', N'/Uploads/References/8968/extra_4_Other.jpg', N'Almanya Yabancılar Pasaportu adli detay görseli (Image security (1))', NULL, 9, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8968, 1, N'İkincil UV Emisyonu (365 nm)', N'/Uploads/References/8968/extra_5_Uv365.jpg', N'UV-A 365 nm altında floresan güvenlik lifleri ve görünmez baskı detayları', N'365 nm', 10, GETDATE());
END;

-- Doc #3333 (Almanya - Yabancılar Pasaportu)
BEGIN
    DECLARE @docId_3333 INT;
    SELECT @docId_3333 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 3333]%' OR Id = 3333;

    IF @docId_3333 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Yabancılar Pasaportu', N'Almanya', N'Almanya Yabancılar Pasaportu (002 - Identity card for priviliged persons) [EdisonTD: 536.AIC.002.S.0 - No: 3333]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/3333/vis.jpg', N'/Uploads/References/3333/uv.jpg', NULL, N'/Uploads/References/3333/watermark.jpg', N'/Uploads/References/3333/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_3333 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Yabancılar Pasaportu',
            Country = N'Almanya',
            Description = N'Almanya Yabancılar Pasaportu (002 - Identity card for priviliged persons) [EdisonTD: 536.AIC.002.S.0 - No: 3333]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/3333/vis.jpg',
            UvImagePath = N'/Uploads/References/3333/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/3333/watermark.jpg',
            MicroPrintImagePath = N'/Uploads/References/3333/microprint.jpg'
        WHERE Id = @docId_3333;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_3333;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_3333, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_3333, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_3333, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_3333, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_3333, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_3333;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_3333, 13, N'Belge Arka Yüz (Back / MRZ)', N'/Uploads/References/3333/extra_1_Back.jpg', N'Belge arka yüzeyi, makine okunabilir ICAO MRZ bandı veya optik unsurlar', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_3333, 99, N'Biographical data', N'/Uploads/References/3333/extra_2_Other.jpg', N'Almanya Yabancılar Pasaportu adli detay görseli (Biographical data)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_3333, 99, N'Hamili Fotoğrafı ve Biyometri Alanı', N'/Uploads/References/3333/extra_3_Other.jpg', N'Lazer kazıma portre, gölgeli ikincil fotoğraf ve optik güvenlik elemanı', NULL, 8, GETDATE());
END;

-- Doc #8969 (Almanya - Yabancılar Pasaportu)
BEGIN
    DECLARE @docId_8969 INT;
    SELECT @docId_8969 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 8969]%' OR Id = 8969;

    IF @docId_8969 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Yabancılar Pasaportu', N'Almanya', N'Almanya Yabancılar Pasaportu (005 - Protokollausweis für Diplomaten (model 2019)) [EdisonTD: 536.ARP.005.S.0 - No: 8969]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/8969/vis.jpg', N'/Uploads/References/8969/uv.jpg', NULL, NULL, N'/Uploads/References/8969/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_8969 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Yabancılar Pasaportu',
            Country = N'Almanya',
            Description = N'Almanya Yabancılar Pasaportu (005 - Protokollausweis für Diplomaten (model 2019)) [EdisonTD: 536.ARP.005.S.0 - No: 8969]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/8969/vis.jpg',
            UvImagePath = N'/Uploads/References/8969/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = NULL,
            MicroPrintImagePath = N'/Uploads/References/8969/microprint.jpg'
        WHERE Id = @docId_8969;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_8969;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8969, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8969, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8969, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8969, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8969, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_8969;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8969, 13, N'Belge Arka Yüz (Back / MRZ)', N'/Uploads/References/8969/extra_1_Back.jpg', N'Belge arka yüzeyi, makine okunabilir ICAO MRZ bandı veya optik unsurlar', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8969, 99, N'Personalisation', N'/Uploads/References/8969/extra_2_Other.jpg', N'Almanya Yabancılar Pasaportu adli detay görseli (Personalisation)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8969, 99, N'Authorization method', N'/Uploads/References/8969/extra_3_Other.jpg', N'Almanya Yabancılar Pasaportu adli detay görseli (Authorization method)', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8969, 99, N'Image security (1)', N'/Uploads/References/8969/extra_4_Other.jpg', N'Almanya Yabancılar Pasaportu adli detay görseli (Image security (1))', NULL, 9, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8969, 1, N'İkincil UV Emisyonu (365 nm)', N'/Uploads/References/8969/extra_5_Uv365.jpg', N'UV-A 365 nm altında floresan güvenlik lifleri ve görünmez baskı detayları', N'365 nm', 10, GETDATE());
END;

-- Doc #8995 (Almanya - Yabancılar Pasaportu)
BEGIN
    DECLARE @docId_8995 INT;
    SELECT @docId_8995 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 8995]%' OR Id = 8995;

    IF @docId_8995 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Yabancılar Pasaportu', N'Almanya', N'Almanya Yabancılar Pasaportu (004 - Model 2019 (Elektronische Aufenthaltstitel)) [EdisonTD: 536.ARP.004.S.0 - No: 8995]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/8995/vis.jpg', N'/Uploads/References/8995/uv.jpg', NULL, NULL, N'/Uploads/References/8995/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_8995 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Yabancılar Pasaportu',
            Country = N'Almanya',
            Description = N'Almanya Yabancılar Pasaportu (004 - Model 2019 (Elektronische Aufenthaltstitel)) [EdisonTD: 536.ARP.004.S.0 - No: 8995]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/8995/vis.jpg',
            UvImagePath = N'/Uploads/References/8995/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = NULL,
            MicroPrintImagePath = N'/Uploads/References/8995/microprint.jpg'
        WHERE Id = @docId_8995;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_8995;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8995, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8995, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8995, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8995, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8995, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_8995;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8995, 13, N'Belge Arka Yüz (Back / MRZ)', N'/Uploads/References/8995/extra_1_Back.jpg', N'Belge arka yüzeyi, makine okunabilir ICAO MRZ bandı veya optik unsurlar', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8995, 99, N'Personalisation', N'/Uploads/References/8995/extra_2_Other.jpg', N'Almanya Yabancılar Pasaportu adli detay görseli (Personalisation)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8995, 99, N'Authorization method', N'/Uploads/References/8995/extra_3_Other.jpg', N'Almanya Yabancılar Pasaportu adli detay görseli (Authorization method)', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8995, 99, N'Substrate security polymer (1)', N'/Uploads/References/8995/extra_4_Other.jpg', N'Almanya Yabancılar Pasaportu adli detay görseli (Substrate security polymer (1))', NULL, 9, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8995, 13, N'Belge Arka Yüz (Back / MRZ)', N'/Uploads/References/8995/extra_5_Back.jpg', N'Belge arka yüzeyi, makine okunabilir ICAO MRZ bandı veya optik unsurlar', NULL, 10, GETDATE());
END;

-- Doc #6960 (Almanya - Yabancılar Pasaportu)
BEGIN
    DECLARE @docId_6960 INT;
    SELECT @docId_6960 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 6960]%' OR Id = 6960;

    IF @docId_6960 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Yabancılar Pasaportu', N'Almanya', N'Almanya Yabancılar Pasaportu (003 - ZUSATSBLATT. Belongs to the Aufenthaltstitel, Aufenthaltskarte and Aufenthaltserlaubnis.) [EdisonTD: 536.ARP.003.S.0 - No: 6960]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, adli referans belge kaydı.', N'/Uploads/References/6960/vis.jpg', N'/Uploads/References/6960/uv.jpg', NULL, N'/Uploads/References/6960/watermark.jpg', NULL, N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_6960 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Yabancılar Pasaportu',
            Country = N'Almanya',
            Description = N'Almanya Yabancılar Pasaportu (003 - ZUSATSBLATT. Belongs to the Aufenthaltstitel, Aufenthaltskarte and Aufenthaltserlaubnis.) [EdisonTD: 536.ARP.003.S.0 - No: 6960]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/6960/vis.jpg',
            UvImagePath = N'/Uploads/References/6960/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/6960/watermark.jpg',
            MicroPrintImagePath = NULL
        WHERE Id = @docId_6960;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_6960;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6960, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6960, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6960, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6960, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6960, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_6960;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6960, 13, N'Belge Arka Yüz (Back / MRZ)', N'/Uploads/References/6960/extra_1_Back.jpg', N'Belge arka yüzeyi, makine okunabilir ICAO MRZ bandı veya optik unsurlar', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6960, 99, N'Biographical data', N'/Uploads/References/6960/extra_2_Other.jpg', N'Almanya Yabancılar Pasaportu adli detay görseli (Biographical data)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6960, 99, N'Geçerlilik / Vize Sayfası', N'/Uploads/References/6960/extra_3_Other.jpg', N'Yetkili makam, vize sayfaları numaralandırması ve arka plan güvenlik zemin deseni', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6960, 99, N'Details', N'/Uploads/References/6960/extra_4_Other.jpg', N'Almanya Yabancılar Pasaportu adli detay görseli (Details)', NULL, 9, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6960, 99, N'Hamili Fotoğrafı ve Biyometri Alanı', N'/Uploads/References/6960/extra_5_Other.jpg', N'Lazer kazıma portre, gölgeli ikincil fotoğraf ve optik güvenlik elemanı', NULL, 10, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6960, 1, N'İkincil UV Emisyonu (365 nm)', N'/Uploads/References/6960/extra_6_Uv365.jpg', N'UV-A 365 nm altında floresan güvenlik lifleri ve görünmez baskı detayları', N'365 nm', 11, GETDATE());
END;

-- Doc #6953 (Almanya - Yabancılar Pasaportu)
BEGIN
    DECLARE @docId_6953 INT;
    SELECT @docId_6953 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 6953]%' OR Id = 6953;

    IF @docId_6953 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Yabancılar Pasaportu', N'Almanya', N'Almanya Yabancılar Pasaportu (002 - Niederlassungserlaubnis. The corresponding &quot;Zusatsblatt&quot; is included separately in EdisonTD. Residence/Aliens document model 003.) [EdisonTD: 536.ARP.002.S.0 - No: 6953]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, adli referans belge kaydı.', N'/Uploads/References/6953/vis.jpg', N'/Uploads/References/6953/uv.jpg', NULL, NULL, NULL, N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_6953 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Yabancılar Pasaportu',
            Country = N'Almanya',
            Description = N'Almanya Yabancılar Pasaportu (002 - Niederlassungserlaubnis. The corresponding &quot;Zusatsblatt&quot; is included separately in EdisonTD. Residence/Aliens document model 003.) [EdisonTD: 536.ARP.002.S.0 - No: 6953]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/6953/vis.jpg',
            UvImagePath = N'/Uploads/References/6953/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = NULL,
            MicroPrintImagePath = NULL
        WHERE Id = @docId_6953;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_6953;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6953, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6953, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6953, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6953, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6953, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_6953;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6953, 13, N'Belge Arka Yüz (Back / MRZ)', N'/Uploads/References/6953/extra_1_Back.jpg', N'Belge arka yüzeyi, makine okunabilir ICAO MRZ bandı veya optik unsurlar', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6953, 99, N'Biographical data', N'/Uploads/References/6953/extra_2_Other.jpg', N'Almanya Yabancılar Pasaportu adli detay görseli (Biographical data)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6953, 99, N'Biographical data', N'/Uploads/References/6953/extra_3_Other.jpg', N'Almanya Yabancılar Pasaportu adli detay görseli (Biographical data)', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6953, 99, N'Geçerlilik / Vize Sayfası', N'/Uploads/References/6953/extra_4_Other.jpg', N'Yetkili makam, vize sayfaları numaralandırması ve arka plan güvenlik zemin deseni', NULL, 9, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6953, 99, N'Hamili Fotoğrafı ve Biyometri Alanı', N'/Uploads/References/6953/extra_5_Other.jpg', N'Lazer kazıma portre, gölgeli ikincil fotoğraf ve optik güvenlik elemanı', NULL, 10, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6953, 99, N'Details', N'/Uploads/References/6953/extra_6_Other.jpg', N'Almanya Yabancılar Pasaportu adli detay görseli (Details)', NULL, 11, GETDATE());
END;
