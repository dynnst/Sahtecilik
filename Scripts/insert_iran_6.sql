SET NOCOUNT ON;

-- Doc #7483 (İran - Pasaport)
BEGIN
    DECLARE @docId_7483 INT;
    SELECT @docId_7483 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 7483]%' OR Id = 7483;

    IF @docId_7483 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Pasaport', N'İran', N'İran Pasaport (009 - E-passport S series with 32 pages) [EdisonTD: 602.NAP.009.S.0 - No: 7483]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/7483/vis.jpg', N'/Uploads/References/7483/uv.jpg', NULL, N'/Uploads/References/7483/watermark.jpg', N'/Uploads/References/7483/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_7483 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Pasaport',
            Country = N'İran',
            Description = N'İran Pasaport (009 - E-passport S series with 32 pages) [EdisonTD: 602.NAP.009.S.0 - No: 7483]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/7483/vis.jpg',
            UvImagePath = N'/Uploads/References/7483/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/7483/watermark.jpg',
            MicroPrintImagePath = N'/Uploads/References/7483/microprint.jpg'
        WHERE Id = @docId_7483;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_7483;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_7483, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_7483, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_7483, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_7483, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_7483, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_7483;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_7483, 12, N'Pasaport Dış Kapağı', N'/Uploads/References/7483/extra_1_Cover.jpg', N'Dış kapak, kabartma baskı ve altın/gümüş varak devlet arması', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_7483, 99, N'Biographical data', N'/Uploads/References/7483/extra_2_Other.jpg', N'İran Pasaport adli detay görseli (Biographical data)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_7483, 14, N'Cilt Dikiş İpliği', N'/Uploads/References/7483/extra_3_Binding.jpg', N'Özel bükümlü floresan emniyet dikiş ipliği ve menteşe yapısı', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_7483, 99, N'Hamili Fotoğrafı ve Biyometri Alanı', N'/Uploads/References/7483/extra_4_Other.jpg', N'Lazer kazıma portre, gölgeli ikincil fotoğraf ve optik güvenlik elemanı', NULL, 9, GETDATE());
END;

-- Doc #8955 (İran - Diplomatik Pasaport)
BEGIN
    DECLARE @docId_8955 INT;
    SELECT @docId_8955 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 8955]%' OR Id = 8955;

    IF @docId_8955 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Diplomatik Pasaport', N'İran', N'İran Diplomatik Pasaport (004 - D series, 32 pages) [EdisonTD: 602.DIP.004.S.0 - No: 8955]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/8955/vis.jpg', N'/Uploads/References/8955/uv.jpg', NULL, N'/Uploads/References/8955/watermark.jpg', N'/Uploads/References/8955/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_8955 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Diplomatik Pasaport',
            Country = N'İran',
            Description = N'İran Diplomatik Pasaport (004 - D series, 32 pages) [EdisonTD: 602.DIP.004.S.0 - No: 8955]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/8955/vis.jpg',
            UvImagePath = N'/Uploads/References/8955/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/8955/watermark.jpg',
            MicroPrintImagePath = N'/Uploads/References/8955/microprint.jpg'
        WHERE Id = @docId_8955;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_8955;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8955, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8955, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8955, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8955, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8955, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_8955;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8955, 12, N'Diplomatik Pasaport Dış Kapağı', N'/Uploads/References/8955/extra_1_Cover.jpg', N'Dış kapak, kabartma baskı ve altın/gümüş varak devlet arması', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8955, 99, N'Personalisation', N'/Uploads/References/8955/extra_2_Other.jpg', N'İran Diplomatik Pasaport adli detay görseli (Personalisation)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8955, 99, N'Geçerlilik / Vize Sayfası', N'/Uploads/References/8955/extra_3_Other.jpg', N'Yetkili makam, vize sayfaları numaralandırması ve arka plan güvenlik zemin deseni', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8955, 14, N'Cilt Dikiş İpliği', N'/Uploads/References/8955/extra_4_Binding.jpg', N'Özel bükümlü floresan emniyet dikiş ipliği ve menteşe yapısı', NULL, 9, GETDATE());
END;

-- Doc #4190 (İran - Seyahat Belgesi)
BEGIN
    DECLARE @docId_4190 INT;
    SELECT @docId_4190 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 4190]%' OR Id = 4190;

    IF @docId_4190 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Seyahat Belgesi', N'İran', N'İran Seyahat Belgesi (001 - Passport has blue cover) [EdisonTD: 602.RFP.001.S.0 - No: 4190]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, adli referans belge kaydı.', N'/Uploads/References/4190/vis.jpg', N'/Uploads/References/4190/uv.jpg', NULL, N'/Uploads/References/4190/watermark.jpg', NULL, N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_4190 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Seyahat Belgesi',
            Country = N'İran',
            Description = N'İran Seyahat Belgesi (001 - Passport has blue cover) [EdisonTD: 602.RFP.001.S.0 - No: 4190]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/4190/vis.jpg',
            UvImagePath = N'/Uploads/References/4190/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/4190/watermark.jpg',
            MicroPrintImagePath = NULL
        WHERE Id = @docId_4190;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_4190;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_4190, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_4190, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_4190, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_4190, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_4190, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_4190;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_4190, 12, N'Seyahat Belgesi Dış Kapağı', N'/Uploads/References/4190/extra_1_Cover.jpg', N'Dış kapak, kabartma baskı ve altın/gümüş varak devlet arması', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_4190, 99, N'Biographical data', N'/Uploads/References/4190/extra_2_Other.jpg', N'İran Seyahat Belgesi adli detay görseli (Biographical data)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_4190, 14, N'Cilt Dikiş İpliği', N'/Uploads/References/4190/extra_3_Binding.jpg', N'Özel bükümlü floresan emniyet dikiş ipliği ve menteşe yapısı', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_4190, 99, N'Hamili Fotoğrafı ve Biyometri Alanı', N'/Uploads/References/4190/extra_4_Other.jpg', N'Lazer kazıma portre, gölgeli ikincil fotoğraf ve optik güvenlik elemanı', NULL, 9, GETDATE());
END;

-- Doc #8957 (İran - Yabancılar Pasaportu)
BEGIN
    DECLARE @docId_8957 INT;
    SELECT @docId_8957 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 8957]%' OR Id = 8957;

    IF @docId_8957 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Yabancılar Pasaportu', N'İran', N'İran Yabancılar Pasaportu (001 - S series) [EdisonTD: 602.ALP.001.S.0 - No: 8957]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/8957/vis.jpg', N'/Uploads/References/8957/uv.jpg', NULL, N'/Uploads/References/8957/watermark.jpg', N'/Uploads/References/8957/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_8957 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Yabancılar Pasaportu',
            Country = N'İran',
            Description = N'İran Yabancılar Pasaportu (001 - S series) [EdisonTD: 602.ALP.001.S.0 - No: 8957]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/8957/vis.jpg',
            UvImagePath = N'/Uploads/References/8957/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/8957/watermark.jpg',
            MicroPrintImagePath = N'/Uploads/References/8957/microprint.jpg'
        WHERE Id = @docId_8957;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_8957;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8957, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8957, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8957, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8957, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_8957, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_8957;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8957, 12, N'Yabancılar Pasaportu Dış Kapağı', N'/Uploads/References/8957/extra_1_Cover.jpg', N'Dış kapak, kabartma baskı ve altın/gümüş varak devlet arması', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8957, 99, N'Personalisation', N'/Uploads/References/8957/extra_2_Other.jpg', N'İran Yabancılar Pasaportu adli detay görseli (Personalisation)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8957, 99, N'Geçerlilik / Vize Sayfası', N'/Uploads/References/8957/extra_3_Other.jpg', N'Yetkili makam, vize sayfaları numaralandırması ve arka plan güvenlik zemin deseni', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_8957, 14, N'Cilt Dikiş İpliği', N'/Uploads/References/8957/extra_4_Binding.jpg', N'Özel bükümlü floresan emniyet dikiş ipliği ve menteşe yapısı', NULL, 9, GETDATE());
END;

-- Doc #5824 (İran - Hizmet Pasaportu)
BEGIN
    DECLARE @docId_5824 INT;
    SELECT @docId_5824 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 5824]%' OR Id = 5824;

    IF @docId_5824 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Hizmet Pasaportu', N'İran', N'İran Hizmet Pasaportu (003 - Electronic passport.) [EdisonTD: 602.SEP.003.S.0 - No: 5824]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.', N'/Uploads/References/5824/vis.jpg', N'/Uploads/References/5824/uv.jpg', NULL, N'/Uploads/References/5824/watermark.jpg', N'/Uploads/References/5824/microprint.jpg', N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_5824 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Hizmet Pasaportu',
            Country = N'İran',
            Description = N'İran Hizmet Pasaportu (003 - Electronic passport.) [EdisonTD: 602.SEP.003.S.0 - No: 5824]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, mikrobaskı detayları, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/5824/vis.jpg',
            UvImagePath = N'/Uploads/References/5824/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/5824/watermark.jpg',
            MicroPrintImagePath = N'/Uploads/References/5824/microprint.jpg'
        WHERE Id = @docId_5824;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_5824;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5824, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5824, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5824, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5824, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5824, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_5824;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5824, 12, N'Hizmet Pasaportu Dış Kapağı', N'/Uploads/References/5824/extra_1_Cover.jpg', N'Dış kapak, kabartma baskı ve altın/gümüş varak devlet arması', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5824, 99, N'Biographical data', N'/Uploads/References/5824/extra_2_Other.jpg', N'İran Hizmet Pasaportu adli detay görseli (Biographical data)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5824, 14, N'Cilt Dikiş İpliği', N'/Uploads/References/5824/extra_3_Binding.jpg', N'Özel bükümlü floresan emniyet dikiş ipliği ve menteşe yapısı', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_5824, 99, N'Hamili Fotoğrafı ve Biyometri Alanı', N'/Uploads/References/5824/extra_4_Other.jpg', N'Lazer kazıma portre, gölgeli ikincil fotoğraf ve optik güvenlik elemanı', NULL, 9, GETDATE());
END;

-- Doc #3556 (İran - Pasaport)
BEGIN
    DECLARE @docId_3556 INT;
    SELECT @docId_3556 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 3556]%' OR Id = 3556;

    IF @docId_3556 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Pasaport', N'İran', N'İran Pasaport (002 - Biopage on front endpaper) [EdisonTD: 602.SIB.002.S.0 - No: 3556]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, adli referans belge kaydı.', N'/Uploads/References/3556/vis.jpg', N'/Uploads/References/3556/uv.jpg', NULL, N'/Uploads/References/3556/watermark.jpg', NULL, N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_3556 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Pasaport',
            Country = N'İran',
            Description = N'İran Pasaport (002 - Biopage on front endpaper) [EdisonTD: 602.SIB.002.S.0 - No: 3556]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, UV floresan emisyonları, emniyet filigranı, adli referans belge kaydı.',
            VisibleImagePath = N'/Uploads/References/3556/vis.jpg',
            UvImagePath = N'/Uploads/References/3556/uv.jpg',
            IrImagePath = NULL,
            WatermarkImagePath = N'/Uploads/References/3556/watermark.jpg',
            MicroPrintImagePath = NULL
        WHERE Id = @docId_3556;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_3556;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_3556, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_3556, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_3556, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_3556, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_3556, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_3556;
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_3556, 12, N'Pasaport Dış Kapağı', N'/Uploads/References/3556/extra_1_Cover.jpg', N'Dış kapak, kabartma baskı ve altın/gümüş varak devlet arması', NULL, 6, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_3556, 99, N'Biographical data', N'/Uploads/References/3556/extra_2_Other.jpg', N'İran Pasaport adli detay görseli (Biographical data)', NULL, 7, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_3556, 14, N'Cilt Dikiş İpliği', N'/Uploads/References/3556/extra_3_Binding.jpg', N'Özel bükümlü floresan emniyet dikiş ipliği ve menteşe yapısı', NULL, 8, GETDATE());
    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_3556, 99, N'Hamili Fotoğrafı ve Biyometri Alanı', N'/Uploads/References/3556/extra_4_Other.jpg', N'Lazer kazıma portre, gölgeli ikincil fotoğraf ve optik güvenlik elemanı', NULL, 9, GETDATE());
END;
