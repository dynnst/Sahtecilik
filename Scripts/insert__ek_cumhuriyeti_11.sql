SET NOCOUNT ON;

-- Doc #9802 (Çek Cumhuriyeti - Pasaport)
BEGIN
    DECLARE @docId_9802 INT;
    SELECT @docId_9802 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 9802]%' OR Id = 9802;

    IF @docId_9802 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Pasaport', N'Çek Cumhuriyeti', N'Çek Cumhuriyeti Pasaport (012 - Model 2023 (A23)) [EdisonTD: 555.NAP.012.S.0 - No: 9802]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/9802/vis.jpg', N'/Uploads/References/9802/uv.jpg', NULL, N'/Uploads/References/9802/watermark.jpg', N'/Uploads/References/9802/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_9802 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Pasaport',
            Country = N'Çek Cumhuriyeti',
            Description = N'Çek Cumhuriyeti Pasaport (012 - Model 2023 (A23)) [EdisonTD: 555.NAP.012.S.0 - No: 9802]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/9802/vis.jpg',
            UvImagePath = N'/Uploads/References/9802/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/9802/watermark.jpg',
            MicroPrintImagePath = N'/Uploads/References/9802/microprint.jpg'
        WHERE Id = @docId_9802;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_9802;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9802, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9802, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9802, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9802, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9802, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_9802;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9802, 12, N'Pasaport Dış Kapağı', N'/Uploads/References/9802/extra_1_Cover.jpg', N'Dış kapak, kabartma baskı ve altın/gümüş varak devlet arması', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9802, 13, N'Arka Kapak İçi (Rear Endpaper)', N'/Uploads/References/9802/extra_2_Back.jpg', N'Arka kapak içi emniyet zemini ve giyos desenleri', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9802, 99, N'Personalisation', N'/Uploads/References/9802/extra_3_Other.jpg', N'Çek Cumhuriyeti Pasaport adli detay görseli (Personalisation)', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9802, 99, N'Geçerlilik / Vize Sayfası', N'/Uploads/References/9802/extra_4_Other.jpg', N'Yetkili makam, vize sayfaları numaralandırması ve arka plan güvenlik zemin deseni', NULL, 9, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9802, 14, N'Cilt Dikiş İpliği', N'/Uploads/References/9802/extra_5_Binding.jpg', N'Özel bükümlü floresan emniyet dikiş ipliği ve menteşe yapısı', NULL, 10, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9802, 99, N'Other page(s)', N'/Uploads/References/9802/extra_6_Other.jpg', N'Çek Cumhuriyeti Pasaport adli detay görseli (Other page(s))', NULL, 11, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9802, 99, N'Security feature (1)', N'/Uploads/References/9802/extra_7_Other.jpg', N'Çek Cumhuriyeti Pasaport adli detay görseli (Security feature (1))', NULL, 12, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9802, 99, N'Security feature (2)', N'/Uploads/References/9802/extra_8_Other.jpg', N'Çek Cumhuriyeti Pasaport adli detay görseli (Security feature (2))', NULL, 13, GETDATE());
END;

-- Doc #9622 (Çek Cumhuriyeti - Kimlik Kartı)
BEGIN
    DECLARE @docId_9622 INT;
    SELECT @docId_9622 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 9622]%' OR Id = 9622;

    IF @docId_9622 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Kimlik Kartı', N'Çek Cumhuriyeti', N'Çek Cumhuriyeti Kimlik Kartı (011 - ICAO size e-ID card, model 2023) [EdisonTD: 555.IDC.011.S.0 - No: 9622]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/9622/vis.jpg', N'/Uploads/References/9622/uv.jpg', NULL, NULL, N'/Uploads/References/9622/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_9622 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Kimlik Kartı',
            Country = N'Çek Cumhuriyeti',
            Description = N'Çek Cumhuriyeti Kimlik Kartı (011 - ICAO size e-ID card, model 2023) [EdisonTD: 555.IDC.011.S.0 - No: 9622]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/9622/vis.jpg',
            UvImagePath = N'/Uploads/References/9622/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = NULL,
            MicroPrintImagePath = N'/Uploads/References/9622/microprint.jpg'
        WHERE Id = @docId_9622;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_9622;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9622, 1, N'Biyometrik Vesikalık Portre', 45, 75, 220, 280);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9622, 2, N'ICAO TD1 3-Satırlı MRZ Bandı', 30, 390, 740, 110);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9622, 3, N'Seri / Belge Numarası', 480, 55, 280, 45);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9622, 4, N'Hamili Kimlik ve Doğum Bilgileri', 290, 110, 470, 190);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9622, 6, N'Optik Değişken Eleman / Kinegram', 200, 180, 140, 140);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_9622;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9622, 13, N'Belge Arka Yüz (Back / MRZ)', N'/Uploads/References/9622/extra_1_Back.jpg', N'Belge arka yüzeyi, makine okunabilir ICAO MRZ bandı veya optik unsurlar', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9622, 99, N'Personalisation', N'/Uploads/References/9622/extra_2_Other.jpg', N'Çek Cumhuriyeti Kimlik Kartı adli detay görseli (Personalisation)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9622, 99, N'Geçerlilik / Vize Sayfası', N'/Uploads/References/9622/extra_3_Other.jpg', N'Yetkili makam, vize sayfaları numaralandırması ve arka plan güvenlik zemin deseni', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9622, 99, N'Substrate 1', N'/Uploads/References/9622/extra_4_Other.jpg', N'Çek Cumhuriyeti Kimlik Kartı adli detay görseli (Substrate 1)', NULL, 9, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9622, 99, N'Substrate security polymer (2)', N'/Uploads/References/9622/extra_5_Other.jpg', N'Çek Cumhuriyeti Kimlik Kartı adli detay görseli (Substrate security polymer (2))', NULL, 10, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9622, 1, N'İkincil UV Emisyonu (365 nm)', N'/Uploads/References/9622/extra_6_Uv365.jpg', N'UV-A 365 nm altında floresan güvenlik lifleri ve görünmez baskı detayları', N'365 nm', 11, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9622, 13, N'Belge Arka Yüz (Back / MRZ)', N'/Uploads/References/9622/extra_7_Back.jpg', N'Belge arka yüzeyi, makine okunabilir ICAO MRZ bandı veya optik unsurlar', NULL, 12, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9622, 13, N'Belge Arka Yüz (Back / MRZ)', N'/Uploads/References/9622/extra_8_Back.jpg', N'Belge arka yüzeyi, makine okunabilir ICAO MRZ bandı veya optik unsurlar', NULL, 13, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9622, 99, N'Additional security feature front (1)', N'/Uploads/References/9622/extra_9_Other.jpg', N'Çek Cumhuriyeti Kimlik Kartı adli detay görseli (Additional security feature front (1))', NULL, 14, GETDATE());
END;

-- Doc #3346 (Çek Cumhuriyeti - Kimlik Kartı)
BEGIN
    DECLARE @docId_3346 INT;
    SELECT @docId_3346 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 3346]%' OR Id = 3346;

    IF @docId_3346 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Kimlik Kartı', N'Çek Cumhuriyeti', N'Çek Cumhuriyeti Kimlik Kartı (003 - VS-series) [EdisonTD: 555.IDC.003.S.0 - No: 3346]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/3346/vis.jpg', N'/Uploads/References/3346/uv.jpg', NULL, N'/Uploads/References/3346/watermark.jpg', N'/Uploads/References/3346/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_3346 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Kimlik Kartı',
            Country = N'Çek Cumhuriyeti',
            Description = N'Çek Cumhuriyeti Kimlik Kartı (003 - VS-series) [EdisonTD: 555.IDC.003.S.0 - No: 3346]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/3346/vis.jpg',
            UvImagePath = N'/Uploads/References/3346/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/3346/watermark.jpg',
            MicroPrintImagePath = N'/Uploads/References/3346/microprint.jpg'
        WHERE Id = @docId_3346;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_3346;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_3346, 1, N'Biyometrik Vesikalık Portre', 45, 75, 220, 280);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_3346, 2, N'ICAO TD1 3-Satırlı MRZ Bandı', 30, 390, 740, 110);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_3346, 3, N'Seri / Belge Numarası', 480, 55, 280, 45);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_3346, 4, N'Hamili Kimlik ve Doğum Bilgileri', 290, 110, 470, 190);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_3346, 6, N'Optik Değişken Eleman / Kinegram', 200, 180, 140, 140);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_3346;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_3346, 13, N'Belge Arka Yüz (Back / MRZ)', N'/Uploads/References/3346/extra_1_Back.jpg', N'Belge arka yüzeyi, makine okunabilir ICAO MRZ bandı veya optik unsurlar', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_3346, 99, N'Biographical data', N'/Uploads/References/3346/extra_2_Other.jpg', N'Çek Cumhuriyeti Kimlik Kartı adli detay görseli (Biographical data)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_3346, 99, N'Hamili Fotoğrafı ve Biyometri Alanı', N'/Uploads/References/3346/extra_3_Other.jpg', N'Lazer kazıma portre, gölgeli ikincil fotoğraf ve optik güvenlik elemanı', NULL, 8, GETDATE());
END;

-- Doc #3345 (Çek Cumhuriyeti - Kimlik Kartı)
BEGIN
    DECLARE @docId_3345 INT;
    SELECT @docId_3345 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 3345]%' OR Id = 3345;

    IF @docId_3345 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Kimlik Kartı', N'Çek Cumhuriyeti', N'Çek Cumhuriyeti Kimlik Kartı (002 - LK-series) [EdisonTD: 555.IDC.002.S.0 - No: 3345]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, adli referans belge kaydı.', N'/Uploads/References/3345/vis.jpg', N'/Uploads/References/3345/uv.jpg', NULL, N'/Uploads/References/3345/watermark.jpg', NULL, N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_3345 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Kimlik Kartı',
            Country = N'Çek Cumhuriyeti',
            Description = N'Çek Cumhuriyeti Kimlik Kartı (002 - LK-series) [EdisonTD: 555.IDC.002.S.0 - No: 3345]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/3345/vis.jpg',
            UvImagePath = N'/Uploads/References/3345/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/3345/watermark.jpg',
            MicroPrintImagePath = NULL
        WHERE Id = @docId_3345;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_3345;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_3345, 1, N'Biyometrik Vesikalık Portre', 45, 75, 220, 280);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_3345, 2, N'ICAO TD1 3-Satırlı MRZ Bandı', 30, 390, 740, 110);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_3345, 3, N'Seri / Belge Numarası', 480, 55, 280, 45);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_3345, 4, N'Hamili Kimlik ve Doğum Bilgileri', 290, 110, 470, 190);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_3345, 6, N'Optik Değişken Eleman / Kinegram', 200, 180, 140, 140);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_3345;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_3345, 13, N'Belge Arka Yüz (Back / MRZ)', N'/Uploads/References/3345/extra_1_Back.jpg', N'Belge arka yüzeyi, makine okunabilir ICAO MRZ bandı veya optik unsurlar', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_3345, 99, N'Biographical data', N'/Uploads/References/3345/extra_2_Other.jpg', N'Çek Cumhuriyeti Kimlik Kartı adli detay görseli (Biographical data)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_3345, 99, N'Hamili Fotoğrafı ve Biyometri Alanı', N'/Uploads/References/3345/extra_3_Other.jpg', N'Lazer kazıma portre, gölgeli ikincil fotoğraf ve optik güvenlik elemanı', NULL, 8, GETDATE());
END;

-- Doc #4120 (Çek Cumhuriyeti - Kimlik Kartı)
BEGIN
    DECLARE @docId_4120 INT;
    SELECT @docId_4120 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 4120]%' OR Id = 4120;

    IF @docId_4120 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Kimlik Kartı', N'Çek Cumhuriyeti', N'Çek Cumhuriyeti Kimlik Kartı (001 - HP-series) [EdisonTD: 555.IDC.001.S.0 - No: 4120]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, adli referans belge kaydı.', N'/Uploads/References/4120/vis.jpg', N'/Uploads/References/4120/uv.jpg', NULL, N'/Uploads/References/4120/watermark.jpg', NULL, N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_4120 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Kimlik Kartı',
            Country = N'Çek Cumhuriyeti',
            Description = N'Çek Cumhuriyeti Kimlik Kartı (001 - HP-series) [EdisonTD: 555.IDC.001.S.0 - No: 4120]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/4120/vis.jpg',
            UvImagePath = N'/Uploads/References/4120/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/4120/watermark.jpg',
            MicroPrintImagePath = NULL
        WHERE Id = @docId_4120;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_4120;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_4120, 1, N'Biyometrik Vesikalık Portre', 45, 75, 220, 280);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_4120, 2, N'ICAO TD1 3-Satırlı MRZ Bandı', 30, 390, 740, 110);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_4120, 3, N'Seri / Belge Numarası', 480, 55, 280, 45);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_4120, 4, N'Hamili Kimlik ve Doğum Bilgileri', 290, 110, 470, 190);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_4120, 6, N'Optik Değişken Eleman / Kinegram', 200, 180, 140, 140);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_4120;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_4120, 13, N'Belge Arka Yüz (Back / MRZ)', N'/Uploads/References/4120/extra_1_Back.jpg', N'Belge arka yüzeyi, makine okunabilir ICAO MRZ bandı veya optik unsurlar', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_4120, 99, N'Biographical data', N'/Uploads/References/4120/extra_2_Other.jpg', N'Çek Cumhuriyeti Kimlik Kartı adli detay görseli (Biographical data)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_4120, 99, N'Hamili Fotoğrafı ve Biyometri Alanı', N'/Uploads/References/4120/extra_3_Other.jpg', N'Lazer kazıma portre, gölgeli ikincil fotoğraf ve optik güvenlik elemanı', NULL, 8, GETDATE());
END;

-- Doc #9178 (Çek Cumhuriyeti - Certificate of Identity)
BEGIN
    DECLARE @docId_9178 INT;
    SELECT @docId_9178 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 9178]%' OR Id = 9178;

    IF @docId_9178 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Certificate of Identity', N'Çek Cumhuriyeti', N'Çek Cumhuriyeti Certificate of Identity (004 - Model 2015 The certificate of identity is the property of the Czech Republic.) [EdisonTD: 555.COI.004.S.0 - No: 9178]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/9178/vis.jpg', N'/Uploads/References/9178/uv.jpg', NULL, N'/Uploads/References/9178/watermark.jpg', N'/Uploads/References/9178/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_9178 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Certificate of Identity',
            Country = N'Çek Cumhuriyeti',
            Description = N'Çek Cumhuriyeti Certificate of Identity (004 - Model 2015 The certificate of identity is the property of the Czech Republic.) [EdisonTD: 555.COI.004.S.0 - No: 9178]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/9178/vis.jpg',
            UvImagePath = N'/Uploads/References/9178/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/9178/watermark.jpg',
            MicroPrintImagePath = N'/Uploads/References/9178/microprint.jpg'
        WHERE Id = @docId_9178;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_9178;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9178, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9178, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9178, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9178, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9178, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_9178;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9178, 13, N'Belge Arka Yüz (Back / MRZ)', N'/Uploads/References/9178/extra_1_Back.jpg', N'Belge arka yüzeyi, makine okunabilir ICAO MRZ bandı veya optik unsurlar', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9178, 99, N'Size of unfolded document', N'/Uploads/References/9178/extra_2_Other.jpg', N'Çek Cumhuriyeti Certificate of Identity adli detay görseli (Size of unfolded document)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9178, 99, N'Size of unfolded document', N'/Uploads/References/9178/extra_3_Other.jpg', N'Çek Cumhuriyeti Certificate of Identity adli detay görseli (Size of unfolded document)', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9178, 99, N'Personalisation', N'/Uploads/References/9178/extra_4_Other.jpg', N'Çek Cumhuriyeti Certificate of Identity adli detay görseli (Personalisation)', NULL, 9, GETDATE());
END;

-- Doc #6700 (Çek Cumhuriyeti - İkamet İzni Kartı)
BEGIN
    DECLARE @docId_6700 INT;
    SELECT @docId_6700 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 6700]%' OR Id = 6700;

    IF @docId_6700 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'İkamet İzni Kartı', N'Çek Cumhuriyeti', N'Çek Cumhuriyeti İkamet İzni Kartı (006 - e-Document) [EdisonTD: 555.PRP.006.S.0 - No: 6700]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/6700/vis.jpg', N'/Uploads/References/6700/uv.jpg', NULL, NULL, N'/Uploads/References/6700/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_6700 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'İkamet İzni Kartı',
            Country = N'Çek Cumhuriyeti',
            Description = N'Çek Cumhuriyeti İkamet İzni Kartı (006 - e-Document) [EdisonTD: 555.PRP.006.S.0 - No: 6700]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/6700/vis.jpg',
            UvImagePath = N'/Uploads/References/6700/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = NULL,
            MicroPrintImagePath = N'/Uploads/References/6700/microprint.jpg'
        WHERE Id = @docId_6700;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_6700;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6700, 1, N'Biyometrik Vesikalık Portre', 45, 75, 220, 280);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6700, 2, N'ICAO TD1 3-Satırlı MRZ Bandı', 30, 390, 740, 110);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6700, 3, N'Seri / Belge Numarası', 480, 55, 280, 45);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6700, 4, N'Hamili Kimlik ve Doğum Bilgileri', 290, 110, 470, 190);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6700, 6, N'Optik Değişken Eleman / Kinegram', 200, 180, 140, 140);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_6700;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6700, 13, N'Belge Arka Yüz (Back / MRZ)', N'/Uploads/References/6700/extra_1_Back.jpg', N'Belge arka yüzeyi, makine okunabilir ICAO MRZ bandı veya optik unsurlar', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6700, 99, N'Biographical data', N'/Uploads/References/6700/extra_2_Other.jpg', N'Çek Cumhuriyeti İkamet İzni Kartı adli detay görseli (Biographical data)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6700, 99, N'Geçerlilik / Vize Sayfası', N'/Uploads/References/6700/extra_3_Other.jpg', N'Yetkili makam, vize sayfaları numaralandırması ve arka plan güvenlik zemin deseni', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6700, 99, N'Substrate', N'/Uploads/References/6700/extra_4_Other.jpg', N'Çek Cumhuriyeti İkamet İzni Kartı adli detay görseli (Substrate)', NULL, 9, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_6700, 99, N'Hamili Fotoğrafı ve Biyometri Alanı', N'/Uploads/References/6700/extra_5_Other.jpg', N'Lazer kazıma portre, gölgeli ikincil fotoğraf ve optik güvenlik elemanı', NULL, 10, GETDATE());
END;

-- Doc #5023 (Çek Cumhuriyeti - Temporary Resident Permit)
BEGIN
    DECLARE @docId_5023 INT;
    SELECT @docId_5023 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 5023]%' OR Id = 5023;

    IF @docId_5023 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Temporary Resident Permit', N'Çek Cumhuriyeti', N'Çek Cumhuriyeti Temporary Resident Permit (002 - Temporary residence permit with space for a photograph of the bearer.) [EdisonTD: 555.TRP.002.S.0 - No: 5023]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/5023/vis.jpg', N'/Uploads/References/5023/uv.jpg', NULL, NULL, N'/Uploads/References/5023/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_5023 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Temporary Resident Permit',
            Country = N'Çek Cumhuriyeti',
            Description = N'Çek Cumhuriyeti Temporary Resident Permit (002 - Temporary residence permit with space for a photograph of the bearer.) [EdisonTD: 555.TRP.002.S.0 - No: 5023]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/5023/vis.jpg',
            UvImagePath = N'/Uploads/References/5023/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = NULL,
            MicroPrintImagePath = N'/Uploads/References/5023/microprint.jpg'
        WHERE Id = @docId_5023;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_5023;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5023, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5023, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5023, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5023, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5023, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_5023;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5023, 99, N'Biographical data', N'/Uploads/References/5023/extra_1_Other.jpg', N'Çek Cumhuriyeti Temporary Resident Permit adli detay görseli (Biographical data)', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5023, 99, N'Hamili Fotoğrafı ve Biyometri Alanı', N'/Uploads/References/5023/extra_2_Other.jpg', N'Lazer kazıma portre, gölgeli ikincil fotoğraf ve optik güvenlik elemanı', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5023, 99, N'Security features', N'/Uploads/References/5023/extra_3_Other.jpg', N'Çek Cumhuriyeti Temporary Resident Permit adli detay görseli (Security features)', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5023, 99, N'Security features', N'/Uploads/References/5023/extra_4_Other.jpg', N'Çek Cumhuriyeti Temporary Resident Permit adli detay görseli (Security features)', NULL, 9, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5023, 99, N'Security features', N'/Uploads/References/5023/extra_5_Other.jpg', N'Çek Cumhuriyeti Temporary Resident Permit adli detay görseli (Security features)', NULL, 10, GETDATE());
END;

-- Doc #9423 (Çek Cumhuriyeti - Vize)
BEGIN
    DECLARE @docId_9423 INT;
    SELECT @docId_9423 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 9423]%' OR Id = 9423;

    IF @docId_9423 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Vize', N'Çek Cumhuriyeti', N'Çek Cumhuriyeti Vize (011 - EU-visa (model 2019)) [EdisonTD: 555.VSA.011.S.0 - No: 9423]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/9423/vis.jpg', N'/Uploads/References/9423/uv.jpg', NULL, NULL, N'/Uploads/References/9423/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_9423 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Vize',
            Country = N'Çek Cumhuriyeti',
            Description = N'Çek Cumhuriyeti Vize (011 - EU-visa (model 2019)) [EdisonTD: 555.VSA.011.S.0 - No: 9423]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/9423/vis.jpg',
            UvImagePath = N'/Uploads/References/9423/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = NULL,
            MicroPrintImagePath = N'/Uploads/References/9423/microprint.jpg'
        WHERE Id = @docId_9423;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_9423;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9423, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9423, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9423, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9423, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9423, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_9423;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9423, 99, N'Personalisation', N'/Uploads/References/9423/extra_1_Other.jpg', N'Çek Cumhuriyeti Vize adli detay görseli (Personalisation)', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9423, 99, N'Geçerlilik / Vize Sayfası', N'/Uploads/References/9423/extra_2_Other.jpg', N'Yetkili makam, vize sayfaları numaralandırması ve arka plan güvenlik zemin deseni', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9423, 99, N'Image security (1)', N'/Uploads/References/9423/extra_3_Other.jpg', N'Çek Cumhuriyeti Vize adli detay görseli (Image security (1))', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9423, 99, N'Security feature (1)', N'/Uploads/References/9423/extra_4_Other.jpg', N'Çek Cumhuriyeti Vize adli detay görseli (Security feature (1))', NULL, 9, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9423, 99, N'Security feature (2)', N'/Uploads/References/9423/extra_5_Other.jpg', N'Çek Cumhuriyeti Vize adli detay görseli (Security feature (2))', NULL, 10, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9423, 99, N'Security feature (3)', N'/Uploads/References/9423/extra_6_Other.jpg', N'Çek Cumhuriyeti Vize adli detay görseli (Security feature (3))', NULL, 11, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9423, 99, N'Security feature (4)', N'/Uploads/References/9423/extra_7_Other.jpg', N'Çek Cumhuriyeti Vize adli detay görseli (Security feature (4))', NULL, 12, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9423, 99, N'Security feature (4)', N'/Uploads/References/9423/extra_8_Other.jpg', N'Çek Cumhuriyeti Vize adli detay görseli (Security feature (4))', NULL, 13, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9423, 99, N'Additional security feature (1)', N'/Uploads/References/9423/extra_9_Other.jpg', N'Çek Cumhuriyeti Vize adli detay görseli (Additional security feature (1))', NULL, 14, GETDATE());
END;

-- Doc #9860 (Çek Cumhuriyeti - Yabancılar Pasaportu)
BEGIN
    DECLARE @docId_9860 INT;
    SELECT @docId_9860 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 9860]%' OR Id = 9860;

    IF @docId_9860 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Yabancılar Pasaportu', N'Çek Cumhuriyeti', N'Çek Cumhuriyeti Yabancılar Pasaportu (008 - Residence card (model 2022)) [EdisonTD: 555.ARP.008.S.0 - No: 9860]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/9860/vis.jpg', N'/Uploads/References/9860/uv.jpg', NULL, NULL, N'/Uploads/References/9860/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_9860 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Yabancılar Pasaportu',
            Country = N'Çek Cumhuriyeti',
            Description = N'Çek Cumhuriyeti Yabancılar Pasaportu (008 - Residence card (model 2022)) [EdisonTD: 555.ARP.008.S.0 - No: 9860]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/9860/vis.jpg',
            UvImagePath = N'/Uploads/References/9860/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = NULL,
            MicroPrintImagePath = N'/Uploads/References/9860/microprint.jpg'
        WHERE Id = @docId_9860;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_9860;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9860, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9860, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9860, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9860, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9860, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_9860;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9860, 13, N'Belge Arka Yüz (Back / MRZ)', N'/Uploads/References/9860/extra_1_Back.jpg', N'Belge arka yüzeyi, makine okunabilir ICAO MRZ bandı veya optik unsurlar', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9860, 99, N'Personalisation', N'/Uploads/References/9860/extra_2_Other.jpg', N'Çek Cumhuriyeti Yabancılar Pasaportu adli detay görseli (Personalisation)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9860, 99, N'Geçerlilik / Vize Sayfası', N'/Uploads/References/9860/extra_3_Other.jpg', N'Yetkili makam, vize sayfaları numaralandırması ve arka plan güvenlik zemin deseni', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9860, 99, N'Substrate security polymer (1)', N'/Uploads/References/9860/extra_4_Other.jpg', N'Çek Cumhuriyeti Yabancılar Pasaportu adli detay görseli (Substrate security polymer (1))', NULL, 9, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9860, 99, N'Image security (1)', N'/Uploads/References/9860/extra_5_Other.jpg', N'Çek Cumhuriyeti Yabancılar Pasaportu adli detay görseli (Image security (1))', NULL, 10, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9860, 13, N'Belge Arka Yüz (Back / MRZ)', N'/Uploads/References/9860/extra_6_Back.jpg', N'Belge arka yüzeyi, makine okunabilir ICAO MRZ bandı veya optik unsurlar', NULL, 11, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9860, 99, N'Security feature front (1)', N'/Uploads/References/9860/extra_7_Other.jpg', N'Çek Cumhuriyeti Yabancılar Pasaportu adli detay görseli (Security feature front (1))', NULL, 12, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9860, 99, N'Security feature front (2)', N'/Uploads/References/9860/extra_8_Other.jpg', N'Çek Cumhuriyeti Yabancılar Pasaportu adli detay görseli (Security feature front (2))', NULL, 13, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9860, 99, N'Security feature front (3)', N'/Uploads/References/9860/extra_9_Other.jpg', N'Çek Cumhuriyeti Yabancılar Pasaportu adli detay görseli (Security feature front (3))', NULL, 14, GETDATE());
END;

-- Doc #8336 (Çek Cumhuriyeti - Seyahat Belgesi)
BEGIN
    DECLARE @docId_8336 INT;
    SELECT @docId_8336 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 8336]%' OR Id = 8336;

    IF @docId_8336 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Seyahat Belgesi', N'Çek Cumhuriyeti', N'Çek Cumhuriyeti Seyahat Belgesi (001 - European travel document for the return of illegally staying third country nationals) [EdisonTD: 555.TRD.001.S.0 - No: 8336]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/8336/vis.jpg', N'/Uploads/References/8336/uv.jpg', NULL, N'/Uploads/References/8336/watermark.jpg', N'/Uploads/References/8336/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_8336 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Seyahat Belgesi',
            Country = N'Çek Cumhuriyeti',
            Description = N'Çek Cumhuriyeti Seyahat Belgesi (001 - European travel document for the return of illegally staying third country nationals) [EdisonTD: 555.TRD.001.S.0 - No: 8336]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/8336/vis.jpg',
            UvImagePath = N'/Uploads/References/8336/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/8336/watermark.jpg',
            MicroPrintImagePath = N'/Uploads/References/8336/microprint.jpg'
        WHERE Id = @docId_8336;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_8336;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8336, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8336, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8336, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8336, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8336, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_8336;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8336, 13, N'Belge Arka Yüz (Back / MRZ)', N'/Uploads/References/8336/extra_1_Back.jpg', N'Belge arka yüzeyi, makine okunabilir ICAO MRZ bandı veya optik unsurlar', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8336, 99, N'Personalisation', N'/Uploads/References/8336/extra_2_Other.jpg', N'Çek Cumhuriyeti Seyahat Belgesi adli detay görseli (Personalisation)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8336, 99, N'Geçerlilik / Vize Sayfası', N'/Uploads/References/8336/extra_3_Other.jpg', N'Yetkili makam, vize sayfaları numaralandırması ve arka plan güvenlik zemin deseni', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8336, 99, N'Security feature (1)', N'/Uploads/References/8336/extra_4_Other.jpg', N'Çek Cumhuriyeti Seyahat Belgesi adli detay görseli (Security feature (1))', NULL, 9, GETDATE());
END;
