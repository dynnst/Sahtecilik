SET NOCOUNT ON;

-- Doc #8762 (İzlanda - Pasaport)
BEGIN
    DECLARE @docId_8762 INT;
    SELECT @docId_8762 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 8762]%' OR Id = 8762;

    IF @docId_8762 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Pasaport', N'İzlanda', N'İzlanda Pasaport (007 - Model 2019) [EdisonTD: 517.NAP.007.S.0 - No: 8762]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/8762/vis.jpg', N'/Uploads/References/8762/uv.jpg', NULL, N'/Uploads/References/8762/watermark.jpg', N'/Uploads/References/8762/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_8762 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Pasaport',
            Country = N'İzlanda',
            Description = N'İzlanda Pasaport (007 - Model 2019) [EdisonTD: 517.NAP.007.S.0 - No: 8762]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/8762/vis.jpg',
            UvImagePath = N'/Uploads/References/8762/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/8762/watermark.jpg',
            MicroPrintImagePath = N'/Uploads/References/8762/microprint.jpg'
        WHERE Id = @docId_8762;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_8762;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8762, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8762, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8762, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8762, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8762, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_8762;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8762, 12, N'Pasaport Dış Kapağı', N'/Uploads/References/8762/extra_1_Cover.jpg', N'Dış kapak, kabartma baskı ve altın/gümüş varak devlet arması', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8762, 99, N'Personalisation', N'/Uploads/References/8762/extra_2_Other.jpg', N'İzlanda Pasaport adli detay görseli (Personalisation)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8762, 14, N'Cilt Dikiş İpliği', N'/Uploads/References/8762/extra_3_Binding.jpg', N'Özel bükümlü floresan emniyet dikiş ipliği ve menteşe yapısı', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8762, 99, N'Hamili Fotoğrafı ve Biyometri Alanı', N'/Uploads/References/8762/extra_4_Other.jpg', N'Lazer kazıma portre, gölgeli ikincil fotoğraf ve optik güvenlik elemanı', NULL, 9, GETDATE());
END;

-- Doc #9823 (İzlanda - Kimlik Kartı)
BEGIN
    DECLARE @docId_9823 INT;
    SELECT @docId_9823 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 9823]%' OR Id = 9823;

    IF @docId_9823 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Kimlik Kartı', N'İzlanda', N'İzlanda Kimlik Kartı (002 - Model 2024 (Not valid as a travel document)) [EdisonTD: 517.IDC.002.S.0 - No: 9823]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/9823/vis.jpg', N'/Uploads/References/9823/uv.jpg', NULL, NULL, N'/Uploads/References/9823/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_9823 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Kimlik Kartı',
            Country = N'İzlanda',
            Description = N'İzlanda Kimlik Kartı (002 - Model 2024 (Not valid as a travel document)) [EdisonTD: 517.IDC.002.S.0 - No: 9823]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/9823/vis.jpg',
            UvImagePath = N'/Uploads/References/9823/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = NULL,
            MicroPrintImagePath = N'/Uploads/References/9823/microprint.jpg'
        WHERE Id = @docId_9823;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_9823;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9823, 1, N'Biyometrik Vesikalık Portre', 45, 75, 220, 280);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9823, 2, N'ICAO TD1 3-Satırlı MRZ Bandı', 30, 390, 740, 110);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9823, 3, N'Seri / Belge Numarası', 480, 55, 280, 45);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9823, 4, N'Hamili Kimlik ve Doğum Bilgileri', 290, 110, 470, 190);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9823, 6, N'Optik Değişken Eleman / Kinegram', 200, 180, 140, 140);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_9823;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9823, 13, N'Belge Arka Yüz (Back / MRZ)', N'/Uploads/References/9823/extra_1_Back.jpg', N'Belge arka yüzeyi, makine okunabilir ICAO MRZ bandı veya optik unsurlar', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9823, 99, N'Personalisation', N'/Uploads/References/9823/extra_2_Other.jpg', N'İzlanda Kimlik Kartı adli detay görseli (Personalisation)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9823, 99, N'Geçerlilik / Vize Sayfası', N'/Uploads/References/9823/extra_3_Other.jpg', N'Yetkili makam, vize sayfaları numaralandırması ve arka plan güvenlik zemin deseni', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9823, 99, N'Authorization method', N'/Uploads/References/9823/extra_4_Other.jpg', N'İzlanda Kimlik Kartı adli detay görseli (Authorization method)', NULL, 9, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9823, 99, N'Substrate security polymer (1)', N'/Uploads/References/9823/extra_5_Other.jpg', N'İzlanda Kimlik Kartı adli detay görseli (Substrate security polymer (1))', NULL, 10, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9823, 99, N'Image security (1)', N'/Uploads/References/9823/extra_6_Other.jpg', N'İzlanda Kimlik Kartı adli detay görseli (Image security (1))', NULL, 11, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9823, 13, N'Belge Arka Yüz (Back / MRZ)', N'/Uploads/References/9823/extra_7_Back.jpg', N'Belge arka yüzeyi, makine okunabilir ICAO MRZ bandı veya optik unsurlar', NULL, 12, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9823, 99, N'Security feature front (1)', N'/Uploads/References/9823/extra_8_Other.jpg', N'İzlanda Kimlik Kartı adli detay görseli (Security feature front (1))', NULL, 13, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_9823, 99, N'Security feature front (4)', N'/Uploads/References/9823/extra_9_Other.jpg', N'İzlanda Kimlik Kartı adli detay görseli (Security feature front (4))', NULL, 14, GETDATE());
END;

-- Doc #8700 (İzlanda - Diplomatik Pasaport)
BEGIN
    DECLARE @docId_8700 INT;
    SELECT @docId_8700 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 8700]%' OR Id = 8700;

    IF @docId_8700 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Diplomatik Pasaport', N'İzlanda', N'İzlanda Diplomatik Pasaport (003 - D series (model 2018)) [EdisonTD: 517.DIP.003.S.0 - No: 8700]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/8700/vis.jpg', N'/Uploads/References/8700/uv.jpg', NULL, N'/Uploads/References/8700/watermark.jpg', N'/Uploads/References/8700/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_8700 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Diplomatik Pasaport',
            Country = N'İzlanda',
            Description = N'İzlanda Diplomatik Pasaport (003 - D series (model 2018)) [EdisonTD: 517.DIP.003.S.0 - No: 8700]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/8700/vis.jpg',
            UvImagePath = N'/Uploads/References/8700/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/8700/watermark.jpg',
            MicroPrintImagePath = N'/Uploads/References/8700/microprint.jpg'
        WHERE Id = @docId_8700;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_8700;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8700, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8700, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8700, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8700, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8700, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_8700;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8700, 12, N'Diplomatik Pasaport Dış Kapağı', N'/Uploads/References/8700/extra_1_Cover.jpg', N'Dış kapak, kabartma baskı ve altın/gümüş varak devlet arması', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8700, 99, N'Personalisation', N'/Uploads/References/8700/extra_2_Other.jpg', N'İzlanda Diplomatik Pasaport adli detay görseli (Personalisation)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8700, 14, N'Cilt Dikiş İpliği', N'/Uploads/References/8700/extra_3_Binding.jpg', N'Özel bükümlü floresan emniyet dikiş ipliği ve menteşe yapısı', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8700, 99, N'Hamili Fotoğrafı ve Biyometri Alanı', N'/Uploads/References/8700/extra_4_Other.jpg', N'Lazer kazıma portre, gölgeli ikincil fotoğraf ve optik güvenlik elemanı', NULL, 9, GETDATE());
END;

-- Doc #8716 (İzlanda - Seyahat Belgesi)
BEGIN
    DECLARE @docId_8716 INT;
    SELECT @docId_8716 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 8716]%' OR Id = 8716;

    IF @docId_8716 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Seyahat Belgesi', N'İzlanda', N'İzlanda Seyahat Belgesi (003 - F series (model 2018)) [EdisonTD: 517.RFP.003.S.0 - No: 8716]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/8716/vis.jpg', N'/Uploads/References/8716/uv.jpg', NULL, N'/Uploads/References/8716/watermark.jpg', N'/Uploads/References/8716/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_8716 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Seyahat Belgesi',
            Country = N'İzlanda',
            Description = N'İzlanda Seyahat Belgesi (003 - F series (model 2018)) [EdisonTD: 517.RFP.003.S.0 - No: 8716]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/8716/vis.jpg',
            UvImagePath = N'/Uploads/References/8716/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/8716/watermark.jpg',
            MicroPrintImagePath = N'/Uploads/References/8716/microprint.jpg'
        WHERE Id = @docId_8716;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_8716;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8716, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8716, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8716, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8716, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8716, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_8716;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8716, 12, N'Seyahat Belgesi Dış Kapağı', N'/Uploads/References/8716/extra_1_Cover.jpg', N'Dış kapak, kabartma baskı ve altın/gümüş varak devlet arması', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8716, 99, N'Personalisation', N'/Uploads/References/8716/extra_2_Other.jpg', N'İzlanda Seyahat Belgesi adli detay görseli (Personalisation)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8716, 14, N'Cilt Dikiş İpliği', N'/Uploads/References/8716/extra_3_Binding.jpg', N'Özel bükümlü floresan emniyet dikiş ipliği ve menteşe yapısı', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8716, 99, N'Hamili Fotoğrafı ve Biyometri Alanı', N'/Uploads/References/8716/extra_4_Other.jpg', N'Lazer kazıma portre, gölgeli ikincil fotoğraf ve optik güvenlik elemanı', NULL, 9, GETDATE());
END;

-- Doc #8713 (İzlanda - Yabancılar Pasaportu)
BEGIN
    DECLARE @docId_8713 INT;
    SELECT @docId_8713 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 8713]%' OR Id = 8713;

    IF @docId_8713 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Yabancılar Pasaportu', N'İzlanda', N'İzlanda Yabancılar Pasaportu (003 - U series (model 2017)) [EdisonTD: 517.ALP.003.S.0 - No: 8713]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/8713/vis.jpg', N'/Uploads/References/8713/uv.jpg', NULL, N'/Uploads/References/8713/watermark.jpg', N'/Uploads/References/8713/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_8713 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Yabancılar Pasaportu',
            Country = N'İzlanda',
            Description = N'İzlanda Yabancılar Pasaportu (003 - U series (model 2017)) [EdisonTD: 517.ALP.003.S.0 - No: 8713]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/8713/vis.jpg',
            UvImagePath = N'/Uploads/References/8713/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/8713/watermark.jpg',
            MicroPrintImagePath = N'/Uploads/References/8713/microprint.jpg'
        WHERE Id = @docId_8713;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_8713;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8713, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8713, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8713, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8713, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8713, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_8713;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8713, 12, N'Yabancılar Pasaportu Dış Kapağı', N'/Uploads/References/8713/extra_1_Cover.jpg', N'Dış kapak, kabartma baskı ve altın/gümüş varak devlet arması', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8713, 99, N'Personalisation', N'/Uploads/References/8713/extra_2_Other.jpg', N'İzlanda Yabancılar Pasaportu adli detay görseli (Personalisation)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8713, 14, N'Cilt Dikiş İpliği', N'/Uploads/References/8713/extra_3_Binding.jpg', N'Özel bükümlü floresan emniyet dikiş ipliği ve menteşe yapısı', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8713, 99, N'Hamili Fotoğrafı ve Biyometri Alanı', N'/Uploads/References/8713/extra_4_Other.jpg', N'Lazer kazıma portre, gölgeli ikincil fotoğraf ve optik güvenlik elemanı', NULL, 9, GETDATE());
END;

-- Doc #8714 (İzlanda - Resmi Pasaport)
BEGIN
    DECLARE @docId_8714 INT;
    SELECT @docId_8714 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 8714]%' OR Id = 8714;

    IF @docId_8714 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Resmi Pasaport', N'İzlanda', N'İzlanda Resmi Pasaport (003 - O series (model 2018)) [EdisonTD: 517.OFP.003.S.0 - No: 8714]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/8714/vis.jpg', N'/Uploads/References/8714/uv.jpg', NULL, N'/Uploads/References/8714/watermark.jpg', N'/Uploads/References/8714/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_8714 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Resmi Pasaport',
            Country = N'İzlanda',
            Description = N'İzlanda Resmi Pasaport (003 - O series (model 2018)) [EdisonTD: 517.OFP.003.S.0 - No: 8714]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/8714/vis.jpg',
            UvImagePath = N'/Uploads/References/8714/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/8714/watermark.jpg',
            MicroPrintImagePath = N'/Uploads/References/8714/microprint.jpg'
        WHERE Id = @docId_8714;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_8714;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8714, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8714, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8714, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8714, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8714, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_8714;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8714, 12, N'Resmi Pasaport Dış Kapağı', N'/Uploads/References/8714/extra_1_Cover.jpg', N'Dış kapak, kabartma baskı ve altın/gümüş varak devlet arması', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8714, 99, N'Personalisation', N'/Uploads/References/8714/extra_2_Other.jpg', N'İzlanda Resmi Pasaport adli detay görseli (Personalisation)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8714, 14, N'Cilt Dikiş İpliği', N'/Uploads/References/8714/extra_3_Binding.jpg', N'Özel bükümlü floresan emniyet dikiş ipliği ve menteşe yapısı', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8714, 99, N'Hamili Fotoğrafı ve Biyometri Alanı', N'/Uploads/References/8714/extra_4_Other.jpg', N'Lazer kazıma portre, gölgeli ikincil fotoğraf ve optik güvenlik elemanı', NULL, 9, GETDATE());
END;

-- Doc #4410 (İzlanda - Acil Pasaport)
BEGIN
    DECLARE @docId_4410 INT;
    SELECT @docId_4410 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 4410]%' OR Id = 4410;

    IF @docId_4410 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Acil Pasaport', N'İzlanda', N'İzlanda Acil Pasaport (001 - Passport contains 8 pages) [EdisonTD: 517.EMP.001.S.0 - No: 4410]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/4410/vis.jpg', N'/Uploads/References/4410/uv.jpg', NULL, N'/Uploads/References/4410/watermark.jpg', N'/Uploads/References/4410/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_4410 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Acil Pasaport',
            Country = N'İzlanda',
            Description = N'İzlanda Acil Pasaport (001 - Passport contains 8 pages) [EdisonTD: 517.EMP.001.S.0 - No: 4410]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/4410/vis.jpg',
            UvImagePath = N'/Uploads/References/4410/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/4410/watermark.jpg',
            MicroPrintImagePath = N'/Uploads/References/4410/microprint.jpg'
        WHERE Id = @docId_4410;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_4410;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_4410, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_4410, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_4410, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_4410, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_4410, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_4410;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_4410, 12, N'Acil Pasaport Dış Kapağı', N'/Uploads/References/4410/extra_1_Cover.jpg', N'Dış kapak, kabartma baskı ve altın/gümüş varak devlet arması', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_4410, 99, N'Biographical data', N'/Uploads/References/4410/extra_2_Other.jpg', N'İzlanda Acil Pasaport adli detay görseli (Biographical data)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_4410, 14, N'Cilt Dikiş İpliği', N'/Uploads/References/4410/extra_3_Binding.jpg', N'Özel bükümlü floresan emniyet dikiş ipliği ve menteşe yapısı', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_4410, 99, N'Hamili Fotoğrafı ve Biyometri Alanı', N'/Uploads/References/4410/extra_4_Other.jpg', N'Lazer kazıma portre, gölgeli ikincil fotoğraf ve optik güvenlik elemanı', NULL, 9, GETDATE());
END;

-- Doc #3778 (İzlanda - Pasaport)
BEGIN
    DECLARE @docId_3778 INT;
    SELECT @docId_3778 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 3778]%' OR Id = 3778;

    IF @docId_3778 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Pasaport', N'İzlanda', N'İzlanda Pasaport (001 - Passport has cardboard cover) [EdisonTD: 517.SIB.001.S.0 - No: 3778]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, adli referans belge kaydı.', N'/Uploads/References/3778/vis.jpg', N'/Uploads/References/3778/uv.jpg', NULL, N'/Uploads/References/3778/watermark.jpg', NULL, N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_3778 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Pasaport',
            Country = N'İzlanda',
            Description = N'İzlanda Pasaport (001 - Passport has cardboard cover) [EdisonTD: 517.SIB.001.S.0 - No: 3778]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/3778/vis.jpg',
            UvImagePath = N'/Uploads/References/3778/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/3778/watermark.jpg',
            MicroPrintImagePath = NULL
        WHERE Id = @docId_3778;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_3778;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_3778, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_3778, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_3778, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_3778, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_3778, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_3778;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_3778, 12, N'Pasaport Dış Kapağı', N'/Uploads/References/3778/extra_1_Cover.jpg', N'Dış kapak, kabartma baskı ve altın/gümüş varak devlet arması', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_3778, 99, N'Biographical data', N'/Uploads/References/3778/extra_2_Other.jpg', N'İzlanda Pasaport adli detay görseli (Biographical data)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_3778, 14, N'Cilt Dikiş İpliği', N'/Uploads/References/3778/extra_3_Binding.jpg', N'Özel bükümlü floresan emniyet dikiş ipliği ve menteşe yapısı', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_3778, 99, N'Hamili Fotoğrafı ve Biyometri Alanı', N'/Uploads/References/3778/extra_4_Other.jpg', N'Lazer kazıma portre, gölgeli ikincil fotoğraf ve optik güvenlik elemanı', NULL, 9, GETDATE());
END;

-- Doc #5580 (İzlanda - Emergency Document)
BEGIN
    DECLARE @docId_5580 INT;
    SELECT @docId_5580 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 5580]%' OR Id = 5580;

    IF @docId_5580 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Emergency Document', N'İzlanda', N'İzlanda Emergency Document (001 - Folded document.) [EdisonTD: 517.EMD.001.S.0 - No: 5580]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, adli referans belge kaydı.', N'/Uploads/References/5580/vis.jpg', N'/Uploads/References/5580/uv.jpg', NULL, N'/Uploads/References/5580/watermark.jpg', NULL, N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_5580 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Emergency Document',
            Country = N'İzlanda',
            Description = N'İzlanda Emergency Document (001 - Folded document.) [EdisonTD: 517.EMD.001.S.0 - No: 5580]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/5580/vis.jpg',
            UvImagePath = N'/Uploads/References/5580/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/5580/watermark.jpg',
            MicroPrintImagePath = NULL
        WHERE Id = @docId_5580;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_5580;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5580, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5580, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5580, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5580, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5580, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_5580;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5580, 13, N'Belge Arka Yüz (Back / MRZ)', N'/Uploads/References/5580/extra_1_Back.jpg', N'Belge arka yüzeyi, makine okunabilir ICAO MRZ bandı veya optik unsurlar', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5580, 99, N'Format data', N'/Uploads/References/5580/extra_2_Other.jpg', N'İzlanda Emergency Document adli detay görseli (Format data)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5580, 99, N'Format data', N'/Uploads/References/5580/extra_3_Other.jpg', N'İzlanda Emergency Document adli detay görseli (Format data)', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5580, 99, N'Biographical data', N'/Uploads/References/5580/extra_4_Other.jpg', N'İzlanda Emergency Document adli detay görseli (Biographical data)', NULL, 9, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5580, 99, N'Hamili Fotoğrafı ve Biyometri Alanı', N'/Uploads/References/5580/extra_5_Other.jpg', N'Lazer kazıma portre, gölgeli ikincil fotoğraf ve optik güvenlik elemanı', NULL, 10, GETDATE());
END;

-- Doc #4138 (İzlanda - İkamet İzni Kartı)
BEGIN
    DECLARE @docId_4138 INT;
    SELECT @docId_4138 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 4138]%' OR Id = 4138;

    IF @docId_4138 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'İkamet İzni Kartı', N'İzlanda', N'İzlanda İkamet İzni Kartı (001 - Permanent residence permit / work permit) [EdisonTD: 517.PRP.001.S.0 - No: 4138]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, adli referans belge kaydı.', N'/Uploads/References/4138/vis.jpg', N'/Uploads/References/4138/uv.jpg', NULL, N'/Uploads/References/4138/watermark.jpg', NULL, N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_4138 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'İkamet İzni Kartı',
            Country = N'İzlanda',
            Description = N'İzlanda İkamet İzni Kartı (001 - Permanent residence permit / work permit) [EdisonTD: 517.PRP.001.S.0 - No: 4138]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/4138/vis.jpg',
            UvImagePath = N'/Uploads/References/4138/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/4138/watermark.jpg',
            MicroPrintImagePath = NULL
        WHERE Id = @docId_4138;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_4138;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_4138, 1, N'Biyometrik Vesikalık Portre', 45, 75, 220, 280);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_4138, 2, N'ICAO TD1 3-Satırlı MRZ Bandı', 30, 390, 740, 110);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_4138, 3, N'Seri / Belge Numarası', 480, 55, 280, 45);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_4138, 4, N'Hamili Kimlik ve Doğum Bilgileri', 290, 110, 470, 190);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_4138, 6, N'Optik Değişken Eleman / Kinegram', 200, 180, 140, 140);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_4138;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_4138, 13, N'Belge Arka Yüz (Back / MRZ)', N'/Uploads/References/4138/extra_1_Back.jpg', N'Belge arka yüzeyi, makine okunabilir ICAO MRZ bandı veya optik unsurlar', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_4138, 99, N'Biographical data', N'/Uploads/References/4138/extra_2_Other.jpg', N'İzlanda İkamet İzni Kartı adli detay görseli (Biographical data)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_4138, 99, N'Hamili Fotoğrafı ve Biyometri Alanı', N'/Uploads/References/4138/extra_3_Other.jpg', N'Lazer kazıma portre, gölgeli ikincil fotoğraf ve optik güvenlik elemanı', NULL, 8, GETDATE());
END;

-- Doc #5720 (İzlanda - Temporary Resident Permit)
BEGIN
    DECLARE @docId_5720 INT;
    SELECT @docId_5720 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 5720]%' OR Id = 5720;

    IF @docId_5720 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Temporary Resident Permit', N'İzlanda', N'İzlanda Temporary Resident Permit (002 - Temporary residence permit with position for photograph.) [EdisonTD: 517.TRP.002.S.0 - No: 5720]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/5720/vis.jpg', N'/Uploads/References/5720/uv.jpg', NULL, NULL, N'/Uploads/References/5720/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_5720 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Temporary Resident Permit',
            Country = N'İzlanda',
            Description = N'İzlanda Temporary Resident Permit (002 - Temporary residence permit with position for photograph.) [EdisonTD: 517.TRP.002.S.0 - No: 5720]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/5720/vis.jpg',
            UvImagePath = N'/Uploads/References/5720/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = NULL,
            MicroPrintImagePath = N'/Uploads/References/5720/microprint.jpg'
        WHERE Id = @docId_5720;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_5720;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5720, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5720, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5720, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5720, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5720, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_5720;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5720, 99, N'Biographical data', N'/Uploads/References/5720/extra_1_Other.jpg', N'İzlanda Temporary Resident Permit adli detay görseli (Biographical data)', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5720, 99, N'Hamili Fotoğrafı ve Biyometri Alanı', N'/Uploads/References/5720/extra_2_Other.jpg', N'Lazer kazıma portre, gölgeli ikincil fotoğraf ve optik güvenlik elemanı', NULL, 7, GETDATE());
END;

-- Doc #5491 (İzlanda - Vize)
BEGIN
    DECLARE @docId_5491 INT;
    SELECT @docId_5491 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 5491]%' OR Id = 5491;

    IF @docId_5491 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Vize', N'İzlanda', N'İzlanda Vize (001 - EU visa sticker.) [EdisonTD: 517.VSA.001.S.0 - No: 5491]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/5491/vis.jpg', N'/Uploads/References/5491/uv.jpg', NULL, NULL, N'/Uploads/References/5491/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_5491 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Vize',
            Country = N'İzlanda',
            Description = N'İzlanda Vize (001 - EU visa sticker.) [EdisonTD: 517.VSA.001.S.0 - No: 5491]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/5491/vis.jpg',
            UvImagePath = N'/Uploads/References/5491/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = NULL,
            MicroPrintImagePath = N'/Uploads/References/5491/microprint.jpg'
        WHERE Id = @docId_5491;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_5491;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5491, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5491, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5491, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5491, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5491, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_5491;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5491, 99, N'Biographical data', N'/Uploads/References/5491/extra_1_Other.jpg', N'İzlanda Vize adli detay görseli (Biographical data)', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5491, 99, N'Security features', N'/Uploads/References/5491/extra_2_Other.jpg', N'İzlanda Vize adli detay görseli (Security features)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5491, 99, N'Security features', N'/Uploads/References/5491/extra_3_Other.jpg', N'İzlanda Vize adli detay görseli (Security features)', NULL, 8, GETDATE());
END;

-- Doc #5984 (İzlanda - Yabancılar Pasaportu)
BEGIN
    DECLARE @docId_5984 INT;
    SELECT @docId_5984 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 5984]%' OR Id = 5984;

    IF @docId_5984 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Yabancılar Pasaportu', N'İzlanda', N'İzlanda Yabancılar Pasaportu (001 - EU model 1997.) [EdisonTD: 517.ARP.001.S.0 - No: 5984]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/5984/vis.jpg', N'/Uploads/References/5984/uv.jpg', NULL, NULL, N'/Uploads/References/5984/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_5984 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Yabancılar Pasaportu',
            Country = N'İzlanda',
            Description = N'İzlanda Yabancılar Pasaportu (001 - EU model 1997.) [EdisonTD: 517.ARP.001.S.0 - No: 5984]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/5984/vis.jpg',
            UvImagePath = N'/Uploads/References/5984/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = NULL,
            MicroPrintImagePath = N'/Uploads/References/5984/microprint.jpg'
        WHERE Id = @docId_5984;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_5984;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5984, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5984, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5984, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5984, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5984, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_5984;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5984, 13, N'Belge Arka Yüz (Back / MRZ)', N'/Uploads/References/5984/extra_1_Back.jpg', N'Belge arka yüzeyi, makine okunabilir ICAO MRZ bandı veya optik unsurlar', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5984, 99, N'Biographical data', N'/Uploads/References/5984/extra_2_Other.jpg', N'İzlanda Yabancılar Pasaportu adli detay görseli (Biographical data)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5984, 99, N'Substrate', N'/Uploads/References/5984/extra_3_Other.jpg', N'İzlanda Yabancılar Pasaportu adli detay görseli (Substrate)', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5984, 99, N'Hamili Fotoğrafı ve Biyometri Alanı', N'/Uploads/References/5984/extra_4_Other.jpg', N'Lazer kazıma portre, gölgeli ikincil fotoğraf ve optik güvenlik elemanı', NULL, 9, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5984, 1, N'İkincil UV Emisyonu (365 nm)', N'/Uploads/References/5984/extra_5_Uv365.jpg', N'UV-A 365 nm altında floresan güvenlik lifleri ve görünmez baskı detayları', N'365 nm', 10, GETDATE());
END;
