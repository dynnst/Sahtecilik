# ?? PROJE ANALÝZ SAHÝFELERÝ VE BILEÞENLERI

## ?? Belge Analiz Sayfalarý

Projede belge analizini yapan **3 ana sayfa** bulunmaktadýr:

### 1?? **LivePdfViewer** - PDF Bellek Görüntüleyici
**URL**: `/Inspection/LivePdfViewer`  
**Dosya**: `Sahtecilik/Views/Inspection/LivePdfViewer.cshtml`

**Özellikler**:
- ? PDF yükleme (URL veya dosya)
- ? RAM'de iþleme (Diske yazýlmaz)
- ? 150/300 DPI seçeneði
- ? Adli analiz motoru (Multi-pass)
- ? Heatmap görüntüleme
- ? OCR (Optik Karakter Tanýma)
- ? Karþýlaþtýrmalý analiz

**Teknoloji**:
- JavaScript tabanlý (RAM'de iþlem)
- PdfiumViewer entegrasyonu
- Canvas API ile görüntü iþleme

---

### 2?? **Create** - Yeni Ýnceleme Baþlat
**URL**: `/Inspection/Create`  
**Dosya**: `Sahtecilik/Views/Inspection/Create.cshtml`

**Özellikler**:
- ? Referans belge seçimi
- ? Þüpheli belge yükleme (PDF, JPG, PNG)
- ? Çoklu katman analizi (VIS, UV, IR, Filigran, Mikrobaský)
- ? Görsel önizleme
- ? Yükleme progress göstergesi
- ? Analiz baþlatma

**Parametreler**:
```csharp
ReferenceDocumentId - Hangý referans belge kullanýlacak
UploadedFiles - Þüpheli belge dosyalarý
```

---

### 3?? **ForensicWorkstation** - Adli Ýþ Ýstasyonu
**URL**: `/Inspection/ForensicWorkstation?id=inspectionId`  
**Dosya**: `Sahtecilik/Views/Inspection/ForensicWorkstation.cshtml`

**Özellikler** (Çok Kapsamlý!):
- ? **Dual Viewer**: Referans & Þüpheli belge yan yana
- ? **5 Katman Analizi**: VIS, UV, IR, Filigran, Mikrobaský
- ? **Zoom & Pan**: Senkron zoom (Sync Lock)
- ? **Overlay Modlarý**: Normal & Fark (Diff)
- ? **Heatmap**: Anomali göstergesi
- ? **Annotation (Ek Not)**: Dikdörtgen, Poligon, Ok, Serbest çizim, Metin, Vurgu
- ? **Bölge Analizi (ROI)**: Seçili alanýn detaylý analizi
- ? **Tam Sayfa Analizi**: Tüm sayfanýn analiziniz
- ? **Compare Mode**: Ýki belgenin pixel-to-pixel karþýlaþtýrmasý
- ? **Export**: JSON, JPEG, PDF rapor
- ? **Timeline**: Tüm iþlemlerin kaydý
- ? **Minimap**: Geniþ belgelerde navigasyon

---

## ??? Ýnceleme Akýþý

```
1. Create Sayfasý
   ? Referans seç + Dosya yükle
   ?
2. Analiz baþlat
   ?
3. ForensicWorkstation açýlýr
   ? Ýnceleme Detaylý yapýl + Annotation eklenmemesi
   ?
4. Rapor oluþtur (JSON/JPEG/PDF)
```

---

## ?? Backend Bileþenleri

### **Controller**: InspectionController.cs

**Ana Metodlar**:
```csharp
public ActionResult Create()              // Yeni inceleme formu
public ActionResult Create(InspectionCase) // Ýnceleme kayýt
public ActionResult History()             // Geçmiþ incelemeler
public ActionResult ForensicWorkstation() // Adli workstation
public ActionResult LivePdfViewer()       // PDF görüntüleyici
public ActionResult GetPdfPageDirect()    // PDF sayfasýný RAM'de render
public ActionResult GetWorkstationData()  // Workstation verilerini getir
public ActionResult ReanalyzeRegion()     // Seçili bölge analizi
public ActionResult GetWorkstationImage() // Görsel getirme (base64)
public ActionResult AddAnnotation()       // Annotation ekleme
public ActionResult GetAnnotations()      // Annotation listesi
public ActionResult DeleteAnnotation()    // Annotation silme
```

---

### **Services** (Analiz Motorlarý)

#### **ForensicAnalysisEngine.cs**
```csharp
// Multi-pass analiz
Analyze(referenceImage, suspectImage, channel)
  ?
- SIFT (Scale-Invariant Feature Transform)
- ORB (Oriented FAST and Rotated BRIEF)
- Pixel yapýsý analizi
- Benzerlik yüzdesi hesaplama
- Anomali tespiti

Çýktý: Benzerlik %, Trend, Uyarýlar
```

#### **ImageAnalysisService.cs**
```csharp
// Görüntü iþleme
AnalyzeImageForCharacteristics()
  ?
- JPEG sýkýþtýrma Falsepositive kontrolü
- Tarama gürültüsü filtresi
- Yaþ tahmini
- OCR entegrasyonu
```

#### **ForensicAnalysisService.cs**
```csharp
// Genel forensic servisi
GetOrCreateSession()       // Oturum yönetimi
StoreAnalysisResults()     // Sonuçlarý sakla
GenerateReport()           // Rapor oluþtur
```

---

## ?? Analiz Modelleri

### **AnalysisModels.cs**
```csharp
public class AnalysisResult
{
    public float SimilarityPercent { get; set; }      // Benzerlik %
    public float ForensicAggregate { get; set; }      // Forensic puaný
    public float SemanticRoiAggregate { get; set; }   // Anlam ROI
    public string StatusLabel { get; set; }            // Durum metni
    public List<string> Findings { get; set; }        // Bulgular
    public List<string> Warnings { get; set; }        // Uyarýlar
}
```

### **ForensicAnalysisModels.cs**
```csharp
public class FeatureComparison
{
    public int SiftMatches { get; set; }
    public int OrbMatches { get; set; }
    public float StructuralSimilarity { get; set; }
}

public class SemanticRoiAnalysis
{
    public string TechniqueId { get; set; }
    public float ScorePercent { get; set; }
    public string Title { get; set; }
}
```

---

## ?? Analiz Seçenekleri

### **Katmanlar (Channels)**:
1. **VIS** (Visible) - Görünür ýþýk
2. **UV** - Ultraviyole
3. **IR** - Ýnfrared
4. **Watermark** - Filigran
5. **Micro** - Mikrobaský

### **Analiz Tipi**:
1. **Tam Sayfa**: Belgenin tamamý analiz edilir
2. **ROI (Region of Interest)**: Seçilen bölge analizi
3. **Karþýlaþtýrma (Diff)**: Ýki belge pixel-to-pixel

### **Çýktý Formatlarý**:
- **JSON**: Teknik veriler (Programlama için)
- **JPEG**: Görsel rapor (Sunuma)
- **PDF**: Detaylý rapor (Basýlabilir)

---

## ?? Analiz Sonuç Durumlarý

```
? 0-25%     ? KIRMIZI (Çok Þüpheli)
??  25-55%    ? TURUNCU (Þüpheli)
? 55-80%    ? AÇIK MAVI (Uyumlu)
? 80-100%   ? YEÞÝL (Çok Uyumlu)
```

---

## ?? Ýlgili Dosyalar Özeti

| Dosya | Türü | Amaç |
|-------|------|------|
| `ForensicWorkstation.cshtml` | View | Ana analiz arayüzü |
| `Create.cshtml` | View | Ýnceleme baþlatma |
| `History.cshtml` | View | Geçmiþ incelemeler |
| `LivePdfViewer.cshtml` | View | PDF görseli |
| `InspectionController.cs` | Controller | Ýnceleme yönetimi |
| `ForensicAnalysisEngine.cs` | Service | Analiz motoru |
| `ImageAnalysisService.cs` | Service | Görüntü iþleme |
| `AnalysisModels.cs` | Model | Veri modelleri |

---

## ?? Teknik Derinlik

**Kullanýlan Algoritmalar**:
- **SIFT**: Ölçek deðiþmez özellik dönüþtürme
- **ORB**: Hýzlý özellik eþleþtirme
- **Heatmap**: Anomali görselleþtirme
- **OCR**: Metin tarama ve tanýma
- **Multi-pass Analysis**: Yanlýþ pozitif azaltma

**Teknolojiler**:
- C# .NET Framework 4.7.2
- JavaScript (Frontend)
- OpenCV benzeri iþlemler
- PDF renderý (PdfiumViewer)
- Canvas API (Görüntü iþleme)

---

## ?? Eriþim Kontrolleri

- **Admin**: Tüm incelemeler
- **Teacher**: Kendi baþlattýðý incelemeler
- **Student**: Sadece detay görüntüleme (Edit yapamaz)

---

## ?? Hýzlý Eriþim

**Sayfa URL'leri**:
```
/Inspection/Create               ? Yeni inceleme
/Inspection/History              ? Geçmiþ
/Inspection/LivePdfViewer        ? PDF Görüntüleyici
/Inspection/ForensicWorkstation?id=123 ? Adli Analiz
```

**API Endpoints**:
```
POST /Inspection/GetPdfPageDirect     ? PDF sayfa render
GET  /Inspection/GetWorkstationData   ? Veriler
POST /Inspection/ReanalyzeRegion      ? ROI analiz
POST /Inspection/AddAnnotation        ? Not ekleme
```
