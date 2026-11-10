SET NOCOUNT ON;

-- Doc #10052 (Kırgızistan - Pasaport)
BEGIN
    DECLARE @docId_10052 INT;
    SELECT @docId_10052 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 10052]%' OR Id = 10052;

    IF @docId_10052 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Pasaport', N'Kırgızistan', N'Kırgızistan Pasaport (007 - Model 2025) [EdisonTD: 621.NAP.007.S.0 - No: 10052]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/10052/vis.jpg', N'/Uploads/References/10052/uv.jpg', NULL, N'/Uploads/References/10052/watermark.jpg', N'/Uploads/References/10052/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_10052 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Pasaport',
            Country = N'Kırgızistan',
            Description = N'Kırgızistan Pasaport (007 - Model 2025) [EdisonTD: 621.NAP.007.S.0 - No: 10052]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/10052/vis.jpg',
            UvImagePath = N'/Uploads/References/10052/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/10052/watermark.jpg',
            MicroPrintImagePath = N'/Uploads/References/10052/microprint.jpg'
        WHERE Id = @docId_10052;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_10052;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_10052, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_10052, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_10052, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_10052, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_10052, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_10052;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_10052, 12, N'Pasaport Dış Kapağı', N'/Uploads/References/10052/extra_1_Cover.jpg', N'Dış kapak, kabartma baskı ve altın/gümüş varak devlet arması', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_10052, 13, N'Arka Kapak İçi (Rear Endpaper)', N'/Uploads/References/10052/extra_2_Back.jpg', N'Arka kapak içi emniyet zemini ve giyos desenleri', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_10052, 99, N'Personalisation', N'/Uploads/References/10052/extra_3_Other.jpg', N'Kırgızistan Pasaport adli detay görseli (Personalisation)', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_10052, 99, N'Geçerlilik / Vize Sayfası', N'/Uploads/References/10052/extra_4_Other.jpg', N'Yetkili makam, vize sayfaları numaralandırması ve arka plan güvenlik zemin deseni', NULL, 9, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_10052, 14, N'Cilt Dikiş İpliği', N'/Uploads/References/10052/extra_5_Binding.jpg', N'Özel bükümlü floresan emniyet dikiş ipliği ve menteşe yapısı', NULL, 10, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_10052, 99, N'Image security (1)', N'/Uploads/References/10052/extra_6_Other.jpg', N'Kırgızistan Pasaport adli detay görseli (Image security (1))', NULL, 11, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_10052, 99, N'Security feature (1)', N'/Uploads/References/10052/extra_7_Other.jpg', N'Kırgızistan Pasaport adli detay görseli (Security feature (1))', NULL, 12, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_10052, 99, N'Security feature (2)', N'/Uploads/References/10052/extra_8_Other.jpg', N'Kırgızistan Pasaport adli detay görseli (Security feature (2))', NULL, 13, GETDATE());
END;

-- Doc #9235 (Kırgızistan - Diplomatik Pasaport)
BEGIN
    DECLARE @docId_9235 INT;
    SELECT @docId_9235 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 9235]%' OR Id = 9235;

    IF @docId_9235 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Diplomatik Pasaport', N'Kırgızistan', N'Kırgızistan Diplomatik Pasaport (003 - Model 2020) [EdisonTD: 621.DIP.003.S.0 - No: 9235]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/9235/vis.jpg', N'/Uploads/References/9235/uv.jpg', NULL, N'/Uploads/References/9235/watermark.jpg', N'/Uploads/References/9235/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_9235 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Diplomatik Pasaport',
            Country = N'Kırgızistan',
            Description = N'Kırgızistan Diplomatik Pasaport (003 - Model 2020) [EdisonTD: 621.DIP.003.S.0 - No: 9235]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/9235/vis.jpg',
            UvImagePath = N'/Uploads/References/9235/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/9235/watermark.jpg',
            MicroPrintImagePath = N'/Uploads/References/9235/microprint.jpg'
        WHERE Id = @docId_9235;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_9235;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9235, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9235, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9235, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9235, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9235, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_9235;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9235, 12, N'Diplomatik Pasaport Dış Kapağı', N'/Uploads/References/9235/extra_1_Cover.jpg', N'Dış kapak, kabartma baskı ve altın/gümüş varak devlet arması', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9235, 99, N'Personalisation', N'/Uploads/References/9235/extra_2_Other.jpg', N'Kırgızistan Diplomatik Pasaport adli detay görseli (Personalisation)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9235, 14, N'Cilt Dikiş İpliği', N'/Uploads/References/9235/extra_3_Binding.jpg', N'Özel bükümlü floresan emniyet dikiş ipliği ve menteşe yapısı', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9235, 99, N'Substrate security polymer (1)', N'/Uploads/References/9235/extra_4_Other.jpg', N'Kırgızistan Diplomatik Pasaport adli detay görseli (Substrate security polymer (1))', NULL, 9, GETDATE());
END;

-- Doc #9236 (Kırgızistan - Hizmet Pasaportu)
BEGIN
    DECLARE @docId_9236 INT;
    SELECT @docId_9236 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 9236]%' OR Id = 9236;

    IF @docId_9236 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Hizmet Pasaportu', N'Kırgızistan', N'Kırgızistan Hizmet Pasaportu (003 - Model 2020) [EdisonTD: 621.SEP.003.S.0 - No: 9236]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/9236/vis.jpg', N'/Uploads/References/9236/uv.jpg', NULL, N'/Uploads/References/9236/watermark.jpg', N'/Uploads/References/9236/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_9236 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Hizmet Pasaportu',
            Country = N'Kırgızistan',
            Description = N'Kırgızistan Hizmet Pasaportu (003 - Model 2020) [EdisonTD: 621.SEP.003.S.0 - No: 9236]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/9236/vis.jpg',
            UvImagePath = N'/Uploads/References/9236/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/9236/watermark.jpg',
            MicroPrintImagePath = N'/Uploads/References/9236/microprint.jpg'
        WHERE Id = @docId_9236;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_9236;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9236, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9236, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9236, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9236, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9236, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_9236;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9236, 12, N'Hizmet Pasaportu Dış Kapağı', N'/Uploads/References/9236/extra_1_Cover.jpg', N'Dış kapak, kabartma baskı ve altın/gümüş varak devlet arması', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9236, 99, N'Personalisation', N'/Uploads/References/9236/extra_2_Other.jpg', N'Kırgızistan Hizmet Pasaportu adli detay görseli (Personalisation)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9236, 14, N'Cilt Dikiş İpliği', N'/Uploads/References/9236/extra_3_Binding.jpg', N'Özel bükümlü floresan emniyet dikiş ipliği ve menteşe yapısı', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9236, 99, N'Image security (1)', N'/Uploads/References/9236/extra_4_Other.jpg', N'Kırgızistan Hizmet Pasaportu adli detay görseli (Image security (1))', NULL, 9, GETDATE());
END;
