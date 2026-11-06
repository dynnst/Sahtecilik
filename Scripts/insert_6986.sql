-- EdisonTD #6986 - Afganistan Diplomatik Pasaport
-- Oluşturulma: 2026-11-06
SET NAMES utf8;
IF NOT EXISTS (SELECT 1 FROM ReferenceDocuments WHERE Id = 1049)
BEGIN
  INSERT INTO ReferenceDocuments (Id, Name, DocumentType, Country, Description, IsActive, CreatedAt)
  VALUES (1049, N'Afganistan Diplomatik Pasaport', N'Diplomatik Pasaport', N'Afganistan', N'Afganistan Diplomatik Pasaportu (Model 004 - D Serisi, Koyu Mavi Kapak). Makine yazılı biyografik veri sayfası, 48 sayfa, dikiş ciltleme, Kinefoil fotoğraf güvenliği, UV reaktif güvenlik özellikleri.', 1, GETDATE())
END
DELETE FROM DocumentRegions WHERE ReferenceDocumentId = 1049;
INSERT INTO DocumentRegions (ReferenceDocumentId, Name, RegionType, ImagePath, Description, DisplayOrder)
VALUES (1049, N'Kapak', N'Cover', N'/Uploads/References/1049/cover.jpg', N'Koyu mavi sentetik kapak. Altın rengi baskı ve tasarım. Esnek, granit dokulu malzeme.', 1);
INSERT INTO DocumentRegions (ReferenceDocumentId, Name, RegionType, ImagePath, Description, DisplayOrder)
VALUES (1049, N'Ön İç Sayfa', N'FrontEndpaper', N'/Uploads/References/1049/front_endpaper.jpg', N'Pasaportunun ön iç sayfası. Güvenlik baskısı ve arka zemin deseni içerir.', 2);
INSERT INTO DocumentRegions (ReferenceDocumentId, Name, RegionType, ImagePath, Description, DisplayOrder)
VALUES (1049, N'Biyografik Veri Sayfası', N'BiographicalData', N'/Uploads/References/1049/biographical_data.jpg', N'Makine yazılı biyografik veriler. 2. sayfada yer alır. 2011-2016 dönemine ait, Dışişleri Bakanlığı Protokol birimi tarafından düzenlenmiş, 5 yıl geçerlilik.', 3);
INSERT INTO DocumentRegions (ReferenceDocumentId, Name, RegionType, ImagePath, Description, DisplayOrder)
VALUES (1049, N'Cilt', N'Binding', N'/Uploads/References/1049/binding.jpg', N'48 sayfalı pasaport. Tekli beyaz iplik ile dikiş ciltleme. Vize sayfaları: 8-47 arası.', 4);
INSERT INTO DocumentRegions (ReferenceDocumentId, Name, RegionType, ImagePath, Description, DisplayOrder)
VALUES (1049, N'Filigran / Kağıt Altyapısı', N'Watermark', N'/Uploads/References/1049/watermark.jpg', N'Tüm sayfalarda mevcut çizgi filigranı. Kağıt altyapı.', 5);
INSERT INTO DocumentRegions (ReferenceDocumentId, Name, RegionType, ImagePath, Description, DisplayOrder)
VALUES (1049, N'Fotoğraf', N'Photograph', N'/Uploads/References/1049/photograph.jpg', N'Renkli fotoğraf, 2. sayfaya entegre edilmiş. Kinefoil fotoğraf güvenliği. Parlak laminat ile korunmuş.', 6);
INSERT INTO DocumentRegions (ReferenceDocumentId, Name, RegionType, ImagePath, Description, DisplayOrder)
VALUES (1049, N'Laminat', N'Laminate', N'/Uploads/References/1049/laminate.jpg', N'Parlak laminat katmanı. Fotoğraf ve biyografik veri sayfasını kapsar.', 7);
INSERT INTO DocumentRegions (ReferenceDocumentId, Name, RegionType, ImagePath, Description, DisplayOrder)
VALUES (1049, N'UV Reaksiyonları', N'UvReactions', N'/Uploads/References/1049/uv_reactions.jpg', N'UV ışık altında reaksiyonlar: Sarı floresan mürekkep (laminat üzeri). Yeşil, Beyaz/Mavi, Sarı floresan güvenlik lifleri.', 8);
