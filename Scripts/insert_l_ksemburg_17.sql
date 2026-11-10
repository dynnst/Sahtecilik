SET NOCOUNT ON;

-- Doc #10323 (Lüksemburg - Document)
BEGIN
    DECLARE @docId_10323 INT;
    SELECT @docId_10323 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 10323]%' OR Id = 10323;

    IF @docId_10323 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Document', N'Lüksemburg', N'Lüksemburg Document [EdisonTD: Kod Yok - No: 10323]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, adli referans belge kaydı.', NULL, NULL, NULL, NULL, NULL, N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_10323 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Document',
            Country = N'Lüksemburg',
            Description = N'Lüksemburg Document [EdisonTD: Kod Yok - No: 10323]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, adli referans belge kaydı.',
            VisibleImagePath = NULL,
            UvImagePath = NULL,
            IrImagePath = NULL,
            WatermarkImagePath = NULL,
            MicroPrintImagePath = NULL
        WHERE Id = @docId_10323;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_10323;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_10323, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_10323, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_10323, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_10323, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_10323, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_10323;
END;

-- Doc #10115 (Lüksemburg - Document)
BEGIN
    DECLARE @docId_10115 INT;
    SELECT @docId_10115 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 10115]%' OR Id = 10115;

    IF @docId_10115 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Document', N'Lüksemburg', N'Lüksemburg Document [EdisonTD: Kod Yok - No: 10115]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, adli referans belge kaydı.', NULL, NULL, NULL, NULL, NULL, N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_10115 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Document',
            Country = N'Lüksemburg',
            Description = N'Lüksemburg Document [EdisonTD: Kod Yok - No: 10115]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, adli referans belge kaydı.',
            VisibleImagePath = NULL,
            UvImagePath = NULL,
            IrImagePath = NULL,
            WatermarkImagePath = NULL,
            MicroPrintImagePath = NULL
        WHERE Id = @docId_10115;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_10115;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_10115, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_10115, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_10115, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_10115, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_10115, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_10115;
END;

-- Doc #6974 (Lüksemburg - Document)
BEGIN
    DECLARE @docId_6974 INT;
    SELECT @docId_6974 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 6974]%' OR Id = 6974;

    IF @docId_6974 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Document', N'Lüksemburg', N'Lüksemburg Document [EdisonTD: Kod Yok - No: 6974]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, adli referans belge kaydı.', NULL, NULL, NULL, NULL, NULL, N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_6974 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Document',
            Country = N'Lüksemburg',
            Description = N'Lüksemburg Document [EdisonTD: Kod Yok - No: 6974]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, adli referans belge kaydı.',
            VisibleImagePath = NULL,
            UvImagePath = NULL,
            IrImagePath = NULL,
            WatermarkImagePath = NULL,
            MicroPrintImagePath = NULL
        WHERE Id = @docId_6974;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_6974;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6974, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6974, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6974, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6974, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6974, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_6974;
END;

-- Doc #10339 (Lüksemburg - Document)
BEGIN
    DECLARE @docId_10339 INT;
    SELECT @docId_10339 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 10339]%' OR Id = 10339;

    IF @docId_10339 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Document', N'Lüksemburg', N'Lüksemburg Document [EdisonTD: Kod Yok - No: 10339]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, adli referans belge kaydı.', NULL, NULL, NULL, NULL, NULL, N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_10339 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Document',
            Country = N'Lüksemburg',
            Description = N'Lüksemburg Document [EdisonTD: Kod Yok - No: 10339]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, adli referans belge kaydı.',
            VisibleImagePath = NULL,
            UvImagePath = NULL,
            IrImagePath = NULL,
            WatermarkImagePath = NULL,
            MicroPrintImagePath = NULL
        WHERE Id = @docId_10339;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_10339;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_10339, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_10339, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_10339, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_10339, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_10339, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_10339;
END;

-- Doc #10429 (Lüksemburg - Document)
BEGIN
    DECLARE @docId_10429 INT;
    SELECT @docId_10429 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 10429]%' OR Id = 10429;

    IF @docId_10429 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Document', N'Lüksemburg', N'Lüksemburg Document [EdisonTD: Kod Yok - No: 10429]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, adli referans belge kaydı.', NULL, NULL, NULL, NULL, NULL, N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_10429 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Document',
            Country = N'Lüksemburg',
            Description = N'Lüksemburg Document [EdisonTD: Kod Yok - No: 10429]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, adli referans belge kaydı.',
            VisibleImagePath = NULL,
            UvImagePath = NULL,
            IrImagePath = NULL,
            WatermarkImagePath = NULL,
            MicroPrintImagePath = NULL
        WHERE Id = @docId_10429;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_10429;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_10429, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_10429, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_10429, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_10429, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_10429, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_10429;
END;

-- Doc #10440 (Lüksemburg - Document)
BEGIN
    DECLARE @docId_10440 INT;
    SELECT @docId_10440 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 10440]%' OR Id = 10440;

    IF @docId_10440 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Document', N'Lüksemburg', N'Lüksemburg Document [EdisonTD: Kod Yok - No: 10440]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, adli referans belge kaydı.', NULL, NULL, NULL, NULL, NULL, N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_10440 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Document',
            Country = N'Lüksemburg',
            Description = N'Lüksemburg Document [EdisonTD: Kod Yok - No: 10440]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, adli referans belge kaydı.',
            VisibleImagePath = NULL,
            UvImagePath = NULL,
            IrImagePath = NULL,
            WatermarkImagePath = NULL,
            MicroPrintImagePath = NULL
        WHERE Id = @docId_10440;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_10440;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_10440, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_10440, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_10440, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_10440, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_10440, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_10440;
END;

-- Doc #10422 (Lüksemburg - Document)
BEGIN
    DECLARE @docId_10422 INT;
    SELECT @docId_10422 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 10422]%' OR Id = 10422;

    IF @docId_10422 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Document', N'Lüksemburg', N'Lüksemburg Document [EdisonTD: Kod Yok - No: 10422]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, adli referans belge kaydı.', NULL, NULL, NULL, NULL, NULL, N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_10422 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Document',
            Country = N'Lüksemburg',
            Description = N'Lüksemburg Document [EdisonTD: Kod Yok - No: 10422]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, adli referans belge kaydı.',
            VisibleImagePath = NULL,
            UvImagePath = NULL,
            IrImagePath = NULL,
            WatermarkImagePath = NULL,
            MicroPrintImagePath = NULL
        WHERE Id = @docId_10422;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_10422;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_10422, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_10422, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_10422, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_10422, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_10422, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_10422;
END;

-- Doc #7884 (Lüksemburg - Document)
BEGIN
    DECLARE @docId_7884 INT;
    SELECT @docId_7884 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 7884]%' OR Id = 7884;

    IF @docId_7884 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Document', N'Lüksemburg', N'Lüksemburg Document [EdisonTD: Kod Yok - No: 7884]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, adli referans belge kaydı.', NULL, NULL, NULL, NULL, NULL, N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_7884 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Document',
            Country = N'Lüksemburg',
            Description = N'Lüksemburg Document [EdisonTD: Kod Yok - No: 7884]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, adli referans belge kaydı.',
            VisibleImagePath = NULL,
            UvImagePath = NULL,
            IrImagePath = NULL,
            WatermarkImagePath = NULL,
            MicroPrintImagePath = NULL
        WHERE Id = @docId_7884;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_7884;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_7884, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_7884, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_7884, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_7884, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_7884, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_7884;
END;

-- Doc #3708 (Lüksemburg - Document)
BEGIN
    DECLARE @docId_3708 INT;
    SELECT @docId_3708 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 3708]%' OR Id = 3708;

    IF @docId_3708 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Document', N'Lüksemburg', N'Lüksemburg Document [EdisonTD: Kod Yok - No: 3708]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, adli referans belge kaydı.', NULL, NULL, NULL, NULL, NULL, N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_3708 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Document',
            Country = N'Lüksemburg',
            Description = N'Lüksemburg Document [EdisonTD: Kod Yok - No: 3708]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, adli referans belge kaydı.',
            VisibleImagePath = NULL,
            UvImagePath = NULL,
            IrImagePath = NULL,
            WatermarkImagePath = NULL,
            MicroPrintImagePath = NULL
        WHERE Id = @docId_3708;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_3708;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_3708, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_3708, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_3708, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_3708, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_3708, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_3708;
END;

-- Doc #6713 (Lüksemburg - Document)
BEGIN
    DECLARE @docId_6713 INT;
    SELECT @docId_6713 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 6713]%' OR Id = 6713;

    IF @docId_6713 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Document', N'Lüksemburg', N'Lüksemburg Document [EdisonTD: Kod Yok - No: 6713]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, adli referans belge kaydı.', NULL, NULL, NULL, NULL, NULL, N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_6713 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Document',
            Country = N'Lüksemburg',
            Description = N'Lüksemburg Document [EdisonTD: Kod Yok - No: 6713]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, adli referans belge kaydı.',
            VisibleImagePath = NULL,
            UvImagePath = NULL,
            IrImagePath = NULL,
            WatermarkImagePath = NULL,
            MicroPrintImagePath = NULL
        WHERE Id = @docId_6713;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_6713;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6713, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6713, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6713, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6713, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_6713, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_6713;
END;

-- Doc #5661 (Lüksemburg - Document)
BEGIN
    DECLARE @docId_5661 INT;
    SELECT @docId_5661 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 5661]%' OR Id = 5661;

    IF @docId_5661 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Document', N'Lüksemburg', N'Lüksemburg Document [EdisonTD: Kod Yok - No: 5661]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, adli referans belge kaydı.', NULL, NULL, NULL, NULL, NULL, N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_5661 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Document',
            Country = N'Lüksemburg',
            Description = N'Lüksemburg Document [EdisonTD: Kod Yok - No: 5661]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, adli referans belge kaydı.',
            VisibleImagePath = NULL,
            UvImagePath = NULL,
            IrImagePath = NULL,
            WatermarkImagePath = NULL,
            MicroPrintImagePath = NULL
        WHERE Id = @docId_5661;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_5661;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5661, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5661, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5661, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5661, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5661, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_5661;
END;

-- Doc #5660 (Lüksemburg - Document)
BEGIN
    DECLARE @docId_5660 INT;
    SELECT @docId_5660 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 5660]%' OR Id = 5660;

    IF @docId_5660 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Document', N'Lüksemburg', N'Lüksemburg Document [EdisonTD: Kod Yok - No: 5660]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, adli referans belge kaydı.', NULL, NULL, NULL, NULL, NULL, N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_5660 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Document',
            Country = N'Lüksemburg',
            Description = N'Lüksemburg Document [EdisonTD: Kod Yok - No: 5660]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, adli referans belge kaydı.',
            VisibleImagePath = NULL,
            UvImagePath = NULL,
            IrImagePath = NULL,
            WatermarkImagePath = NULL,
            MicroPrintImagePath = NULL
        WHERE Id = @docId_5660;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_5660;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5660, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5660, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5660, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5660, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5660, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_5660;
END;

-- Doc #5664 (Lüksemburg - Document)
BEGIN
    DECLARE @docId_5664 INT;
    SELECT @docId_5664 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 5664]%' OR Id = 5664;

    IF @docId_5664 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Document', N'Lüksemburg', N'Lüksemburg Document [EdisonTD: Kod Yok - No: 5664]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, adli referans belge kaydı.', NULL, NULL, NULL, NULL, NULL, N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_5664 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Document',
            Country = N'Lüksemburg',
            Description = N'Lüksemburg Document [EdisonTD: Kod Yok - No: 5664]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, adli referans belge kaydı.',
            VisibleImagePath = NULL,
            UvImagePath = NULL,
            IrImagePath = NULL,
            WatermarkImagePath = NULL,
            MicroPrintImagePath = NULL
        WHERE Id = @docId_5664;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_5664;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5664, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5664, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5664, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5664, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5664, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_5664;
END;

-- Doc #9137 (Lüksemburg - Document)
BEGIN
    DECLARE @docId_9137 INT;
    SELECT @docId_9137 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 9137]%' OR Id = 9137;

    IF @docId_9137 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Document', N'Lüksemburg', N'Lüksemburg Document [EdisonTD: Kod Yok - No: 9137]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, adli referans belge kaydı.', NULL, NULL, NULL, NULL, NULL, N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_9137 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Document',
            Country = N'Lüksemburg',
            Description = N'Lüksemburg Document [EdisonTD: Kod Yok - No: 9137]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, adli referans belge kaydı.',
            VisibleImagePath = NULL,
            UvImagePath = NULL,
            IrImagePath = NULL,
            WatermarkImagePath = NULL,
            MicroPrintImagePath = NULL
        WHERE Id = @docId_9137;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_9137;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9137, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9137, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9137, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9137, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_9137, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_9137;
END;

-- Doc #5249 (Lüksemburg - Document)
BEGIN
    DECLARE @docId_5249 INT;
    SELECT @docId_5249 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 5249]%' OR Id = 5249;

    IF @docId_5249 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Document', N'Lüksemburg', N'Lüksemburg Document [EdisonTD: Kod Yok - No: 5249]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, adli referans belge kaydı.', NULL, NULL, NULL, NULL, NULL, N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_5249 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Document',
            Country = N'Lüksemburg',
            Description = N'Lüksemburg Document [EdisonTD: Kod Yok - No: 5249]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, adli referans belge kaydı.',
            VisibleImagePath = NULL,
            UvImagePath = NULL,
            IrImagePath = NULL,
            WatermarkImagePath = NULL,
            MicroPrintImagePath = NULL
        WHERE Id = @docId_5249;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_5249;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5249, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5249, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5249, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5249, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5249, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_5249;
END;

-- Doc #5368 (Lüksemburg - Document)
BEGIN
    DECLARE @docId_5368 INT;
    SELECT @docId_5368 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 5368]%' OR Id = 5368;

    IF @docId_5368 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Document', N'Lüksemburg', N'Lüksemburg Document [EdisonTD: Kod Yok - No: 5368]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, adli referans belge kaydı.', NULL, NULL, NULL, NULL, NULL, N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_5368 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Document',
            Country = N'Lüksemburg',
            Description = N'Lüksemburg Document [EdisonTD: Kod Yok - No: 5368]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, adli referans belge kaydı.',
            VisibleImagePath = NULL,
            UvImagePath = NULL,
            IrImagePath = NULL,
            WatermarkImagePath = NULL,
            MicroPrintImagePath = NULL
        WHERE Id = @docId_5368;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_5368;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5368, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5368, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5368, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5368, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5368, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_5368;
END;

-- Doc #5630 (Lüksemburg - Document)
BEGIN
    DECLARE @docId_5630 INT;
    SELECT @docId_5630 = Id FROM ReferenceDocuments WHERE Description LIKE '%No: 5630]%' OR Id = 5630;

    IF @docId_5630 IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (N'Document', N'Lüksemburg', N'Lüksemburg Document [EdisonTD: Kod Yok - No: 5630]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, adli referans belge kaydı.', NULL, NULL, NULL, NULL, NULL, N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_5630 = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = N'Document',
            Country = N'Lüksemburg',
            Description = N'Lüksemburg Document [EdisonTD: Kod Yok - No: 5630]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, adli referans belge kaydı.',
            VisibleImagePath = NULL,
            UvImagePath = NULL,
            IrImagePath = NULL,
            WatermarkImagePath = NULL,
            MicroPrintImagePath = NULL
        WHERE Id = @docId_5630;
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_5630;
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5630, 1, N'Biyometrik Vesikalık Portre', 60, 150, 260, 340);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5630, 2, N'ICAO TD3 2-Satırlı MRZ Bandı', 40, 560, 720, 100);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5630, 3, N'Pasaport Numarası', 500, 80, 250, 50);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5630, 4, N'Hamili Kimlik ve Uyruk Alanı', 340, 150, 420, 260);
    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_5630, 6, N'OVD / Kinegram Güvenlik Yaması', 240, 260, 160, 160);

    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_5630;
END;
