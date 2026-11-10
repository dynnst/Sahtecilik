SET NOCOUNT ON;

-- Doc #9648 (Avrupa Topluluğu - Geçiş Belgesi (Laissez-Passer))
BEGIN
    DECLARE @docId_9648 INT;
    SELECT @docId_9648 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 9648]%' OR Id = 9648;

    IF @docId_9648 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Geçiş Belgesi (Laissez-Passer)', N'Avrupa Topluluğu', N'Avrupa Topluluğu Geçiş Belgesi (Laissez-Passer) (004 - Series S model 2022) [EdisonTD: 901.LAP.004.S.0 - No: 9648]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/9648/vis.jpg', N'/Uploads/References/9648/uv.jpg', NULL, N'/Uploads/References/9648/watermark.jpg', N'/Uploads/References/9648/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_9648 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Geçiş Belgesi (Laissez-Passer)',
            Country = N'Avrupa Topluluğu',
            Description = N'Avrupa Topluluğu Geçiş Belgesi (Laissez-Passer) (004 - Series S model 2022) [EdisonTD: 901.LAP.004.S.0 - No: 9648]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/9648/vis.jpg',
            UvImagePath = N'/Uploads/References/9648/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/9648/watermark.jpg',
            MicroPrintImagePath = N'/Uploads/References/9648/microprint.jpg'
        WHERE Id = @docId_9648;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_9648;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9648, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9648, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9648, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9648, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9648, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_9648;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9648, 12, N'Geçiş Belgesi (Laissez-Passer) Dış Kapağı', N'/Uploads/References/9648/extra_1_Cover.jpg', N'Dış kapak, kabartma baskı ve altın/gümüş varak devlet arması', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9648, 99, N'Personalisation', N'/Uploads/References/9648/extra_2_Other.jpg', N'Avrupa Topluluğu Geçiş Belgesi (Laissez-Passer) adli detay görseli (Personalisation)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9648, 99, N'Geçerlilik / Vize Sayfası', N'/Uploads/References/9648/extra_3_Other.jpg', N'Yetkili makam, vize sayfaları numaralandırması ve arka plan güvenlik zemin deseni', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9648, 99, N'Authorization method', N'/Uploads/References/9648/extra_4_Other.jpg', N'Avrupa Topluluğu Geçiş Belgesi (Laissez-Passer) adli detay görseli (Authorization method)', NULL, 9, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9648, 14, N'Cilt Dikiş İpliği', N'/Uploads/References/9648/extra_5_Binding.jpg', N'Özel bükümlü floresan emniyet dikiş ipliği ve menteşe yapısı', NULL, 10, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9648, 99, N'Hamili Fotoğrafı ve Biyometri Alanı', N'/Uploads/References/9648/extra_6_Other.jpg', N'Lazer kazıma portre, gölgeli ikincil fotoğraf ve optik güvenlik elemanı', NULL, 11, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9648, 99, N'Security feature (3)', N'/Uploads/References/9648/extra_7_Other.jpg', N'Avrupa Topluluğu Geçiş Belgesi (Laissez-Passer) adli detay görseli (Security feature (3))', NULL, 12, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9648, 99, N'Security feature (4)', N'/Uploads/References/9648/extra_8_Other.jpg', N'Avrupa Topluluğu Geçiş Belgesi (Laissez-Passer) adli detay görseli (Security feature (4))', NULL, 13, GETDATE());
END;

-- Doc #7912 (Avrupa Topluluğu - Geçiş Belgesi (Laissez-Passer))
BEGIN
    DECLARE @docId_7912 INT;
    SELECT @docId_7912 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 7912]%' OR Id = 7912;

    IF @docId_7912 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Geçiş Belgesi (Laissez-Passer)', N'Avrupa Topluluğu', N'Avrupa Topluluğu Geçiş Belgesi (Laissez-Passer) (003 - Model 2015) [EdisonTD: 901.LAP.003.S.0 - No: 7912]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/7912/vis.jpg', N'/Uploads/References/7912/uv.jpg', NULL, N'/Uploads/References/7912/watermark.jpg', N'/Uploads/References/7912/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_7912 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Geçiş Belgesi (Laissez-Passer)',
            Country = N'Avrupa Topluluğu',
            Description = N'Avrupa Topluluğu Geçiş Belgesi (Laissez-Passer) (003 - Model 2015) [EdisonTD: 901.LAP.003.S.0 - No: 7912]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/7912/vis.jpg',
            UvImagePath = N'/Uploads/References/7912/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/7912/watermark.jpg',
            MicroPrintImagePath = N'/Uploads/References/7912/microprint.jpg'
        WHERE Id = @docId_7912;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_7912;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_7912, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_7912, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_7912, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_7912, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_7912, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_7912;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_7912, 12, N'Geçiş Belgesi (Laissez-Passer) Dış Kapağı', N'/Uploads/References/7912/extra_1_Cover.jpg', N'Dış kapak, kabartma baskı ve altın/gümüş varak devlet arması', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_7912, 99, N'Biographical data', N'/Uploads/References/7912/extra_2_Other.jpg', N'Avrupa Topluluğu Geçiş Belgesi (Laissez-Passer) adli detay görseli (Biographical data)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_7912, 14, N'Cilt Dikiş İpliği', N'/Uploads/References/7912/extra_3_Binding.jpg', N'Özel bükümlü floresan emniyet dikiş ipliği ve menteşe yapısı', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_7912, 99, N'Hamili Fotoğrafı ve Biyometri Alanı', N'/Uploads/References/7912/extra_4_Other.jpg', N'Lazer kazıma portre, gölgeli ikincil fotoğraf ve optik güvenlik elemanı', NULL, 9, GETDATE());
END;

-- Doc #10224 (Avrupa Topluluğu - Emergency Document)
BEGIN
    DECLARE @docId_10224 INT;
    SELECT @docId_10224 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 10224]%' OR Id = 10224;

    IF @docId_10224 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Emergency Document', N'Avrupa Topluluğu', N'Avrupa Topluluğu Emergency Document (003 - Model 2025) [EdisonTD: 901.EMD.003.S.0 - No: 10224]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/10224/vis.jpg', N'/Uploads/References/10224/uv.jpg', NULL, NULL, N'/Uploads/References/10224/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_10224 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Emergency Document',
            Country = N'Avrupa Topluluğu',
            Description = N'Avrupa Topluluğu Emergency Document (003 - Model 2025) [EdisonTD: 901.EMD.003.S.0 - No: 10224]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/10224/vis.jpg',
            UvImagePath = N'/Uploads/References/10224/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = NULL,
            MicroPrintImagePath = N'/Uploads/References/10224/microprint.jpg'
        WHERE Id = @docId_10224;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_10224;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_10224, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_10224, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_10224, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_10224, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_10224, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_10224;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_10224, 99, N'Document label', N'/Uploads/References/10224/extra_1_Other.jpg', N'Avrupa Topluluğu Emergency Document adli detay görseli (Document label)', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_10224, 99, N'Geçerlilik / Vize Sayfası', N'/Uploads/References/10224/extra_2_Other.jpg', N'Yetkili makam, vize sayfaları numaralandırması ve arka plan güvenlik zemin deseni', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_10224, 99, N'Security feature (1)', N'/Uploads/References/10224/extra_3_Other.jpg', N'Avrupa Topluluğu Emergency Document adli detay görseli (Security feature (1))', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_10224, 99, N'Security feature (1)', N'/Uploads/References/10224/extra_4_Other.jpg', N'Avrupa Topluluğu Emergency Document adli detay görseli (Security feature (1))', NULL, 9, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_10224, 99, N'Additional security feature (1)', N'/Uploads/References/10224/extra_5_Other.jpg', N'Avrupa Topluluğu Emergency Document adli detay görseli (Additional security feature (1))', NULL, 10, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_10224, 99, N'Additional security feature (1)', N'/Uploads/References/10224/extra_6_Other.jpg', N'Avrupa Topluluğu Emergency Document adli detay görseli (Additional security feature (1))', NULL, 11, GETDATE());
END;

-- Doc #6608 (Avrupa Topluluğu - Emergency Document)
BEGIN
    DECLARE @docId_6608 INT;
    SELECT @docId_6608 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 6608]%' OR Id = 6608;

    IF @docId_6608 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Emergency Document', N'Avrupa Topluluğu', N'Avrupa Topluluğu Emergency Document (002 - B series) [EdisonTD: 901.EMD.002.S.0 - No: 6608]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, adli referans belge kaydı.', N'/Uploads/References/6608/vis.jpg', N'/Uploads/References/6608/uv.jpg', NULL, N'/Uploads/References/6608/watermark.jpg', NULL, N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_6608 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Emergency Document',
            Country = N'Avrupa Topluluğu',
            Description = N'Avrupa Topluluğu Emergency Document (002 - B series) [EdisonTD: 901.EMD.002.S.0 - No: 6608]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/6608/vis.jpg',
            UvImagePath = N'/Uploads/References/6608/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/6608/watermark.jpg',
            MicroPrintImagePath = NULL
        WHERE Id = @docId_6608;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_6608;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6608, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6608, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6608, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6608, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6608, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_6608;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6608, 13, N'Belge Arka Yüz (Back / MRZ)', N'/Uploads/References/6608/extra_1_Back.jpg', N'Belge arka yüzeyi, makine okunabilir ICAO MRZ bandı veya optik unsurlar', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6608, 99, N'Format of appearance', N'/Uploads/References/6608/extra_2_Other.jpg', N'Avrupa Topluluğu Emergency Document adli detay görseli (Format of appearance)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6608, 99, N'Biographical data', N'/Uploads/References/6608/extra_3_Other.jpg', N'Avrupa Topluluğu Emergency Document adli detay görseli (Biographical data)', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6608, 99, N'Hamili Fotoğrafı ve Biyometri Alanı', N'/Uploads/References/6608/extra_4_Other.jpg', N'Lazer kazıma portre, gölgeli ikincil fotoğraf ve optik güvenlik elemanı', NULL, 9, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6608, 1, N'İkincil UV Emisyonu (365 nm)', N'/Uploads/References/6608/extra_5_Uv365.jpg', N'UV-A 365 nm altında floresan güvenlik lifleri ve görünmez baskı detayları', N'365 nm', 10, GETDATE());
END;

-- Doc #6285 (Avrupa Topluluğu - Emergency Document)
BEGIN
    DECLARE @docId_6285 INT;
    SELECT @docId_6285 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 6285]%' OR Id = 6285;

    IF @docId_6285 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Emergency Document', N'Avrupa Topluluğu', N'Avrupa Topluluğu Emergency Document (001 - EU emergency travel document, non booklet.) [EdisonTD: 901.EMD.001.S.0 - No: 6285]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, adli referans belge kaydı.', N'/Uploads/References/6285/vis.jpg', N'/Uploads/References/6285/uv.jpg', NULL, N'/Uploads/References/6285/watermark.jpg', NULL, N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_6285 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Emergency Document',
            Country = N'Avrupa Topluluğu',
            Description = N'Avrupa Topluluğu Emergency Document (001 - EU emergency travel document, non booklet.) [EdisonTD: 901.EMD.001.S.0 - No: 6285]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/6285/vis.jpg',
            UvImagePath = N'/Uploads/References/6285/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/6285/watermark.jpg',
            MicroPrintImagePath = NULL
        WHERE Id = @docId_6285;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_6285;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6285, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6285, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6285, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6285, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6285, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_6285;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6285, 13, N'Belge Arka Yüz (Back / MRZ)', N'/Uploads/References/6285/extra_1_Back.jpg', N'Belge arka yüzeyi, makine okunabilir ICAO MRZ bandı veya optik unsurlar', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6285, 99, N'Format of appearance', N'/Uploads/References/6285/extra_2_Other.jpg', N'Avrupa Topluluğu Emergency Document adli detay görseli (Format of appearance)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6285, 99, N'Format of appearance', N'/Uploads/References/6285/extra_3_Other.jpg', N'Avrupa Topluluğu Emergency Document adli detay görseli (Format of appearance)', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6285, 99, N'Biographical data', N'/Uploads/References/6285/extra_4_Other.jpg', N'Avrupa Topluluğu Emergency Document adli detay görseli (Biographical data)', NULL, 9, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6285, 99, N'Hamili Fotoğrafı ve Biyometri Alanı', N'/Uploads/References/6285/extra_5_Other.jpg', N'Lazer kazıma portre, gölgeli ikincil fotoğraf ve optik güvenlik elemanı', NULL, 10, GETDATE());
END;
