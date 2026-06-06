from pathlib import Path
from docx import Document
from docx.enum.section import WD_SECTION
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.table import WD_TABLE_ALIGNMENT, WD_CELL_VERTICAL_ALIGNMENT
from docx.shared import Inches, Pt, RGBColor
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from PIL import Image, ImageDraw, ImageFont
from reportlab.lib import colors
from reportlab.lib.enums import TA_CENTER
from reportlab.lib.pagesizes import A4
from reportlab.lib.styles import getSampleStyleSheet, ParagraphStyle
from reportlab.lib.units import cm
from reportlab.platypus import (
    SimpleDocTemplate,
    Paragraph,
    Spacer,
    Image as PdfImage,
    Table as PdfTable,
    TableStyle,
    PageBreak,
)


ROOT = Path(__file__).resolve().parent
ASSETS = ROOT / "brochure_assets"
OUT_DOCX = ROOT / "Sahtecilik_Tanitim_Brosuru.docx"
OUT_PDF = ROOT / "Sahtecilik_Tanitim_Brosuru.pdf"


BLUE = RGBColor(31, 78, 121)
DARK = RGBColor(15, 23, 42)
MUTED = RGBColor(90, 105, 122)
ACCENT = RGBColor(42, 157, 143)
GOLD = RGBColor(214, 158, 46)
RISK = RGBColor(185, 28, 28)


def font(size=28, bold=False):
    candidates = [
        "C:/Windows/Fonts/segoeui.ttf",
        "C:/Windows/Fonts/segoeuib.ttf" if bold else "C:/Windows/Fonts/segoeui.ttf",
        "C:/Windows/Fonts/arial.ttf",
    ]
    for p in candidates:
        if Path(p).exists():
            return ImageFont.truetype(p, size=size)
    return ImageFont.load_default()


def rounded(draw, box, radius, fill, outline=None, width=1):
    draw.rounded_rectangle(box, radius=radius, fill=fill, outline=outline, width=width)


def write_center(draw, box, text, fill, fnt, spacing=5):
    x1, y1, x2, y2 = box
    lines = []
    current = ""
    for word in text.split():
        test = (current + " " + word).strip()
        if draw.textbbox((0, 0), test, font=fnt)[2] <= (x2 - x1 - 28):
            current = test
        else:
            if current:
                lines.append(current)
            current = word
    if current:
        lines.append(current)
    line_h = fnt.size + spacing
    total_h = line_h * len(lines) - spacing
    y = y1 + ((y2 - y1) - total_h) / 2
    for line in lines:
        w = draw.textbbox((0, 0), line, font=fnt)[2]
        draw.text((x1 + ((x2 - x1) - w) / 2, y), line, fill=fill, font=fnt)
        y += line_h


def workflow_image(path):
    img = Image.new("RGB", (1800, 640), "#f8fafc")
    d = ImageDraw.Draw(img)
    title = font(40, True)
    body = font(25, True)
    small = font(20)
    d.text((60, 42), "Belge Inceleme Uygulama Akisi", fill="#0f172a", font=title)
    steps = [
        ("1", "Giris ve Yetki", "Sicil, rol ve oturum guvenligi"),
        ("2", "Referans Havuzu", "VIS, UV, IR, filigran, mikrobaski"),
        ("3", "Inceleme Baslat", "Supheli belge katmanlari yuklenir"),
        ("4", "Workstation", "Yan yana goruntu, ROI, annotation"),
        ("5", "Analiz ve Karar", "Skor, bulgu, rapor ve operator karari"),
    ]
    colors = ["#1f4e79", "#2a9d8f", "#d69e2e", "#7c3aed", "#b91c1c"]
    x = 58
    y = 150
    w = 285
    h = 270
    for i, (no, head, desc) in enumerate(steps):
        rounded(d, (x, y, x + w, y + h), 28, "#ffffff", "#cbd5e1", 3)
        rounded(d, (x + 20, y + 22, x + 80, y + 82), 18, colors[i])
        write_center(d, (x + 20, y + 22, x + 80, y + 82), no, "#ffffff", font(30, True))
        d.text((x + 96, y + 26), head, fill="#0f172a", font=body)
        write_center(d, (x + 22, y + 105, x + w - 22, y + h - 30), desc, "#334155", small)
        if i < len(steps) - 1:
            d.line((x + w + 12, y + h / 2, x + w + 58, y + h / 2), fill="#64748b", width=5)
            d.polygon([(x + w + 58, y + h / 2), (x + w + 40, y + h / 2 - 13), (x + w + 40, y + h / 2 + 13)], fill="#64748b")
        x += w + 62
    d.text((60, 560), "Not: Referans gorseller arayuzde watermark'li ve cache'siz sunulur; analiz motoru orijinal veriyi kullanir.", fill="#475569", font=small)
    img.save(path)


def architecture_image(path):
    img = Image.new("RGB", (1600, 760), "#f8fafc")
    d = ImageDraw.Draw(img)
    d.text((60, 42), "Profesyonel Sistem Mimarisi", fill="#0f172a", font=font(42, True))
    bands = [
        ("Kullanici Arayuzu", ["Login", "Referans Belgeler", "Inceleme", "Workstation", "Rapor"]),
        ("MVC Controller Katmani", ["Account", "ReferenceDocument", "Inspection", "Uploads", "Admin"]),
        ("Analiz Servisleri", ["ForensicAnalysis", "SecurityTerm", "CheckDigit", "ImageAlignment", "ProtectedImage"]),
        ("Veri ve Dosya Katmani", ["AppDbContext", "CezaDbContext", "UploadStorage", "Access Logs", "Offline Packages"]),
    ]
    y = 135
    for idx, (label, items) in enumerate(bands):
        rounded(d, (70, y, 1530, y + 120), 22, "#ffffff", "#cbd5e1", 2)
        d.text((100, y + 18), label, fill="#1f4e79", font=font(28, True))
        x = 440
        for item in items:
            rounded(d, (x, y + 28, x + 190, y + 92), 14, ["#e0f2fe", "#dcfce7", "#fef3c7", "#fee2e2"][idx])
            write_center(d, (x + 8, y + 28, x + 182, y + 92), item, "#0f172a", font(18, True))
            x += 205
        if idx < len(bands) - 1:
            d.line((800, y + 123, 800, y + 165), fill="#64748b", width=4)
            d.polygon([(800, y + 165), (786, y + 145), (814, y + 145)], fill="#64748b")
        y += 165
    img.save(path)


def layers_image(path):
    img = Image.new("RGB", (1600, 720), "#0f172a")
    d = ImageDraw.Draw(img)
    d.text((60, 42), "Cok Katmanli Adli Inceleme", fill="#ffffff", font=font(42, True))
    layers = [
        ("VIS", "Gorunur isik", "#38bdf8", "Renk, yapi, kenar, baski deseni"),
        ("UV", "Floresan tepki", "#facc15", "UV murekkep, parlama, yuzey homojenligi"),
        ("IR", "IR emilim", "#fb7185", "Tonal fark, metamerik murekkep, portre alani"),
        ("FILIGRAN", "Su izi", "#94a3b8", "Yuksek frekans ve guvenlik baskisi"),
        ("MIKRO", "Mikrobaski", "#a78bfa", "Ince cizgi, tipografi, stroke yogunlugu"),
    ]
    x = 70
    for key, title, col, desc in layers:
        rounded(d, (x, 155, x + 270, 565), 26, "#1e293b", "#475569", 2)
        rounded(d, (x + 28, 190, x + 242, 260), 18, col)
        write_center(d, (x + 28, 190, x + 242, 260), key, "#0f172a", font(28, True))
        write_center(d, (x + 25, 290, x + 245, 355), title, "#ffffff", font(25, True))
        write_center(d, (x + 25, 380, x + 245, 505), desc, "#cbd5e1", font(20))
        x += 300
    d.text((70, 635), "Katmanlar birlikte degerlendirilir; tek bir uyum sinyali nihai karar icin yeterli kabul edilmez.", fill="#cbd5e1", font=font(23))
    img.save(path)


def assessment_image(path):
    img = Image.new("RGB", (1600, 720), "#f8fafc")
    d = ImageDraw.Draw(img)
    d.text((60, 42), "Kurumsal Degerlendirme Paneli", fill="#0f172a", font=font(42, True))
    rounded(d, (70, 135, 1530, 620), 28, "#ffffff", "#cbd5e1", 3)
    rounded(d, (100, 175, 500, 280), 20, "#fee2e2")
    rounded(d, (560, 175, 960, 280), 20, "#fef3c7")
    rounded(d, (1020, 175, 1420, 280), 20, "#dcfce7")
    write_center(d, (100, 175, 500, 280), "Risk Sinifi\nYuksek / Kontrollu / Dusuk", "#7f1d1d", font(26, True))
    write_center(d, (560, 175, 960, 280), "Guven Duzeyi\nKatman ve teknik kapsami", "#78350f", font(26, True))
    write_center(d, (1020, 175, 1420, 280), "Onerilen Islem\nROI, UV/IR, ikinci uzman", "#14532d", font(26, True))
    bullets = [
        "Kritik bulgular en dusuk skorlu tekniklerden otomatik ozetlenir.",
        "Oncelikli guvenlik unsurlari ayrica agirliklandirilir.",
        "Geometri ve hizalama durumu karar notuna eklenir.",
        "Operator karari, teknik bulgular ve rapor akisi birlikte saklanir.",
    ]
    y = 340
    for b in bullets:
        d.ellipse((115, y + 7, 135, y + 27), fill="#1f4e79")
        d.text((155, y), b, fill="#334155", font=font(26))
        y += 58
    img.save(path)


def set_cell_shading(cell, fill):
    tc_pr = cell._tc.get_or_add_tcPr()
    shd = OxmlElement("w:shd")
    shd.set(qn("w:fill"), fill)
    tc_pr.append(shd)


def set_cell_text(cell, text, bold=False, color=None):
    cell.text = ""
    p = cell.paragraphs[0]
    r = p.add_run(text)
    r.bold = bold
    r.font.name = "Calibri"
    r.font.size = Pt(9.5)
    if color:
        r.font.color.rgb = color
    cell.vertical_alignment = WD_CELL_VERTICAL_ALIGNMENT.CENTER


def add_heading(doc, text, level=1):
    p = doc.add_paragraph()
    p.style = f"Heading {level}"
    run = p.add_run(text)
    run.font.name = "Calibri"
    return p


def add_bullet(doc, text):
    p = doc.add_paragraph(style="List Bullet")
    p.paragraph_format.space_after = Pt(4)
    p.add_run(text)


def add_number(doc, text):
    p = doc.add_paragraph(style="List Number")
    p.paragraph_format.space_after = Pt(4)
    p.add_run(text)


def add_callout(doc, title, text, fill="E8EEF5"):
    table = doc.add_table(rows=1, cols=1)
    table.alignment = WD_TABLE_ALIGNMENT.CENTER
    cell = table.cell(0, 0)
    set_cell_shading(cell, fill)
    p = cell.paragraphs[0]
    r = p.add_run(title)
    r.bold = True
    r.font.color.rgb = BLUE
    r.font.size = Pt(11)
    p.add_run("\n" + text)
    doc.add_paragraph()


def add_table(doc, headers, rows, widths=None):
    table = doc.add_table(rows=1, cols=len(headers))
    table.style = "Table Grid"
    table.alignment = WD_TABLE_ALIGNMENT.CENTER
    hdr = table.rows[0].cells
    for i, h in enumerate(headers):
        set_cell_shading(hdr[i], "F2F4F7")
        set_cell_text(hdr[i], h, True, BLUE)
    for row in rows:
        cells = table.add_row().cells
        for i, value in enumerate(row):
            set_cell_text(cells[i], value)
    for row in table.rows:
        for cell in row.cells:
            cell.margin_top = 80
    doc.add_paragraph()
    return table


def build_doc():
    ASSETS.mkdir(parents=True, exist_ok=True)
    workflow_image(ASSETS / "workflow.png")
    architecture_image(ASSETS / "architecture.png")
    layers_image(ASSETS / "layers.png")
    assessment_image(ASSETS / "assessment.png")

    doc = Document()
    section = doc.sections[0]
    section.top_margin = Inches(0.75)
    section.bottom_margin = Inches(0.75)
    section.left_margin = Inches(0.8)
    section.right_margin = Inches(0.8)

    styles = doc.styles
    styles["Normal"].font.name = "Calibri"
    styles["Normal"].font.size = Pt(10.5)
    for name, size, color in [("Heading 1", 16, BLUE), ("Heading 2", 13, BLUE), ("Heading 3", 12, DARK)]:
        styles[name].font.name = "Calibri"
        styles[name].font.size = Pt(size)
        styles[name].font.color.rgb = color
        styles[name].font.bold = True

    # Cover
    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    r = p.add_run("PASAPORT VE BELGE SAHTECILIGI\nINCELEME SISTEMI")
    r.bold = True
    r.font.size = Pt(24)
    r.font.color.rgb = DARK
    p2 = doc.add_paragraph()
    p2.alignment = WD_ALIGN_PARAGRAPH.CENTER
    r2 = p2.add_run("Kurumsal Tanitim Brosuru ve Teknik Akis Ozeti")
    r2.font.size = Pt(14)
    r2.font.color.rgb = MUTED
    doc.add_picture(str(ASSETS / "workflow.png"), width=Inches(6.8))
    add_callout(
        doc,
        "Amac",
        "Bu dokuman, uygulamanin mudurluk sunumunda kullanilmak uzere sistem amacini, is akislarini, adli analiz tekniklerini, veri guvenligi onlemlerini ve karar/raporlama mekanizmasini ozetler.",
        "EAF4F8",
    )
    doc.add_page_break()

    add_heading(doc, "1. Yonetici Ozeti", 1)
    doc.add_paragraph(
        "Sistem; referans belge havuzu, supheli belge yukleme, cok katmanli adli analiz, ROI tabanli bolge inceleme, belge guvenlik terimi analizi ve operator karar kaydi bilesenlerinden olusur. "
        "Amac, sahtecilik/tahrifat suphelerini tek ekranda gorunur kilmak, inceleme standardini korumak ve mudurluk seviyesinde izlenebilir karar sureci uretmektir."
    )
    add_bullet(doc, "VIS, UV, IR, filigran ve mikrobaski katmanlari birlikte degerlendirilir.")
    add_bullet(doc, "Referans belgeler korumali goruntulenir; temiz dosya indirme kanali kapatilmis, watermark ve erisim logu eklenmistir.")
    add_bullet(doc, "Profesyonel degerlendirme paneli risk sinifi, guven duzeyi, kritik bulgu ve onerilen islemi standartlastirir.")
    add_bullet(doc, "Nihai karar otomatik skorun yerine gecmez; uzman/operator karari ve fiziksel belge kontrolu ile tamamlanir.")

    add_heading(doc, "2. Sistem Mimarisi", 1)
    doc.add_picture(str(ASSETS / "architecture.png"), width=Inches(6.8))
    add_table(
        doc,
        ["Katman", "Gorev", "Ornek Bilesenler"],
        [
            ["Arayuz", "Kullanicinin inceleme ve karar akisini yonetir.", "Login, Dashboard, Compare, Workstation"],
            ["Controller", "Yetki, veri alma, dosya akisi ve JSON endpointleri.", "Account, Inspection, ReferenceDocument"],
            ["Servis", "Analiz, hizalama, guvenlik terimi, MRZ ve export islemleri.", "ForensicAnalysis, ImageAlignment, CheckDigit"],
            ["Veri/Dosya", "Referans, inceleme ve log verilerinin saklanmasi.", "AppDbContext, CezaDbContext, UploadStorage"],
        ],
    )

    add_heading(doc, "3. Kullanici Akisi", 1)
    add_number(doc, "Kullanici sicil ve sifre ile giris yapar; rol bilgisi oturum biletine eklenir.")
    add_number(doc, "Yetkili personel referans belge havuzuna VIS, UV, IR, filigran ve mikrobaski gorsellerini ekler.")
    add_number(doc, "Yeni inceleme ekraninda referans belge secilir ve supheli belge katmanlari yuklenir.")
    add_number(doc, "Forensic Workstation ekraninda iki belge yan yana acilir; zoom, pan, katman degisimi, ROI ve annotation kullanilir.")
    add_number(doc, "Compare ve analiz ekranlarinda skorlar, bulgular, guvenlik terimleri ve profesyonel degerlendirme paneli incelenir.")
    add_number(doc, "Operator kararini ve notunu kaydeder; rapor ve gecmis kayit uzerinden izlenebilirlik saglanir.")

    add_heading(doc, "4. Cok Katmanli Inceleme Teknikleri", 1)
    doc.add_picture(str(ASSETS / "layers.png"), width=Inches(6.8))
    add_table(
        doc,
        ["Teknik", "Neyi Olcer", "Sahtecilik Sinyali"],
        [
            ["Renk histogrami", "RGB dagilimi ve kanal uyumu", "Farkli murekkep, kagit veya renk profili"],
            ["SSIM", "Yapisal benzerlik", "Montaj, bulanma, yeniden olcekleme"],
            ["Kenar/gradyan", "Yazi ve cizgi keskinligi", "Ust uste baski, splicing, tarama farki"],
            ["Doku/gurultu", "Kagit fiberi ve lokal varyans", "Kopyala-yapistir, farkli kaynak, duzlestirme"],
            ["UV/IR", "Floresan ve IR emilim davranisi", "Guvenlik murekkebi eksikligi veya alan tahrifati"],
            ["Filigran/mikrobaski", "Ince frekans ve stroke yapisi", "Guvenlik baskisi eksikligi veya mikro yazi bozulmasi"],
        ],
    )

    add_heading(doc, "5. Profesyonel Degerlendirme Standardi", 1)
    doc.add_picture(str(ASSETS / "assessment.png"), width=Inches(6.8))
    add_callout(
        doc,
        "Yeni eklenen kurumsal katman",
        "Analiz sonucu artik yalnizca ham skor olarak degil; risk sinifi, guven duzeyi, kritik bulgular, delil notlari ve onerilen islem basliklariyla sunulur. Bu yapi karar kalitesini ve sunum dilini standartlastirir.",
        "F2F4F7",
    )

    add_heading(doc, "6. Guvenlik ve Gizlilik Onlemleri", 1)
    add_bullet(doc, "Referans gorseller dogrudan /Uploads/References yolu ile servis edilmez.")
    add_bullet(doc, "Arayuzde gosterilen referans gorsellere kullanici, tarih, belge ve katman bilgisiyle watermark basilir.")
    add_bullet(doc, "Korumali gorseller icin no-cache/no-store basliklari eklenir.")
    add_bullet(doc, "Referans erisimleri gunluk log dosyalarina yazilir.")
    add_bullet(doc, "Sag tik ve surukleyerek kaydetme davranisi korumali referans gorsellerde engellenir.")
    add_bullet(doc, "Not: Ekran goruntusu veya harici fotograf alma gibi fiziksel kopyalama riskleri icin kurum cihaz politikasi, DLP veya kiosk/VDI onlemleri gerekir.")

    add_heading(doc, "7. Raporlama ve Karar Mekanizmasi", 1)
    add_table(
        doc,
        ["Cikti", "Aciklama", "Kullanim"],
        [
            ["Birlesik skor", "Kanal ve adli tekniklerin agirlikli ozeti", "Hizli risk okuma"],
            ["Kritik bulgular", "Dusuk skorlu ve oncelikli tekniklerden secilen maddeler", "Uzman kontrol listesi"],
            ["ROI analizi", "Secilen bolge icin yeniden teknik analiz", "Supheli alan dogrulama"],
            ["Operator karari", "Uygun, manuel inceleme veya supheli karari", "Resmi surec ve gecmis kaydi"],
            ["Export", "JSON/JPEG/PDF rapor ve annotation ciktilari", "Arsiv ve ust makam sunumu"],
        ],
    )

    add_heading(doc, "8. Mudurluk Sunumu Icin Ana Mesaj", 1)
    doc.add_paragraph(
        "Proje, belge sahteciligi incelemesini tekil gorsel bakisindan cikartip cok katmanli, kayit altina alinan, tekrar edilebilir ve raporlanabilir bir adli inceleme akisi haline getirir. "
        "Referans belge guvenligi, analiz seffafligi ve operator karari birlikte ele alindigi icin hem teknik inceleme hem de idari sunum ihtiyacina cevap verir."
    )
    add_callout(
        doc,
        "Sunum sonucu",
        "Sistem; egitim, operasyon ve denetim ihtiyacini ayni platformda birlestiren, kapali ag senaryosuna uygun ve genisletilebilir bir belge inceleme altyapisidir.",
        "E8F5E9",
    )

    # Footer
    for section in doc.sections:
        footer = section.footer.paragraphs[0]
        footer.alignment = WD_ALIGN_PARAGRAPH.CENTER
        run = footer.add_run("Pasaport ve Belge Sahteciligi Inceleme Sistemi | Kurumsal Tanitim Brosuru")
        run.font.size = Pt(8)
        run.font.color.rgb = MUTED

    doc.save(OUT_DOCX)


def pdf_styles():
    styles = getSampleStyleSheet()
    styles.add(ParagraphStyle(
        name="CoverTitle",
        parent=styles["Title"],
        fontName="Helvetica-Bold",
        fontSize=24,
        leading=30,
        textColor=colors.HexColor("#0f172a"),
        alignment=TA_CENTER,
        spaceAfter=12,
    ))
    styles.add(ParagraphStyle(
        name="CoverSub",
        parent=styles["Normal"],
        fontName="Helvetica",
        fontSize=13,
        leading=17,
        textColor=colors.HexColor("#475569"),
        alignment=TA_CENTER,
        spaceAfter=18,
    ))
    styles.add(ParagraphStyle(
        name="H1x",
        parent=styles["Heading1"],
        fontName="Helvetica-Bold",
        fontSize=16,
        leading=20,
        textColor=colors.HexColor("#1f4e79"),
        spaceBefore=10,
        spaceAfter=8,
    ))
    styles.add(ParagraphStyle(
        name="Bodyx",
        parent=styles["BodyText"],
        fontName="Helvetica",
        fontSize=10,
        leading=13,
        textColor=colors.HexColor("#172033"),
        spaceAfter=6,
    ))
    styles.add(ParagraphStyle(
        name="Smallx",
        parent=styles["BodyText"],
        fontName="Helvetica",
        fontSize=8.5,
        leading=11,
        textColor=colors.HexColor("#475569"),
    ))
    return styles


def p(text, style):
    return Paragraph(text.replace("\n", "<br/>"), style)


def bullet(text, styles):
    return Paragraph("&bull; " + text, styles["Bodyx"])


def pdf_table(headers, rows, styles):
    data = [[Paragraph(f"<b>{h}</b>", styles["Smallx"]) for h in headers]]
    for row in rows:
        data.append([Paragraph(str(v), styles["Smallx"]) for v in row])
    table = PdfTable(data, repeatRows=1, hAlign="LEFT")
    table.setStyle(TableStyle([
        ("BACKGROUND", (0, 0), (-1, 0), colors.HexColor("#f2f4f7")),
        ("TEXTCOLOR", (0, 0), (-1, 0), colors.HexColor("#1f4e79")),
        ("GRID", (0, 0), (-1, -1), 0.4, colors.HexColor("#cbd5e1")),
        ("VALIGN", (0, 0), (-1, -1), "MIDDLE"),
        ("LEFTPADDING", (0, 0), (-1, -1), 6),
        ("RIGHTPADDING", (0, 0), (-1, -1), 6),
        ("TOPPADDING", (0, 0), (-1, -1), 5),
        ("BOTTOMPADDING", (0, 0), (-1, -1), 5),
    ]))
    return table


def image_flow(path, width_cm=17.5):
    return PdfImage(str(path), width=width_cm * cm, height=width_cm * cm * 0.40)


def build_pdf():
    styles = pdf_styles()
    doc = SimpleDocTemplate(
        str(OUT_PDF),
        pagesize=A4,
        rightMargin=1.45 * cm,
        leftMargin=1.45 * cm,
        topMargin=1.25 * cm,
        bottomMargin=1.25 * cm,
        title="Pasaport ve Belge Sahteciligi Inceleme Sistemi",
    )
    story = []

    story.append(p("PASAPORT VE BELGE SAHTECILIGI<br/>INCELEME SISTEMI", styles["CoverTitle"]))
    story.append(p("Kurumsal Tanitim Brosuru ve Teknik Akis Ozeti", styles["CoverSub"]))
    story.append(image_flow(ASSETS / "workflow.png"))
    story.append(Spacer(1, 14))
    story.append(p("<b>Amac:</b> Bu dokuman, uygulamanin mudurluk sunumunda kullanilmak uzere sistem amacini, is akislarini, adli analiz tekniklerini, veri guvenligi onlemlerini ve karar/raporlama mekanizmasini ozetler.", styles["Bodyx"]))
    story.append(PageBreak())

    story.append(p("1. Yonetici Ozeti", styles["H1x"]))
    story.append(p("Sistem; referans belge havuzu, supheli belge yukleme, cok katmanli adli analiz, ROI tabanli bolge inceleme, belge guvenlik terimi analizi ve operator karar kaydi bilesenlerinden olusur. Amac, sahtecilik/tahrifat suphelerini tek ekranda gorunur kilmak, inceleme standardini korumak ve mudurluk seviyesinde izlenebilir karar sureci uretmektir.", styles["Bodyx"]))
    for item in [
        "VIS, UV, IR, filigran ve mikrobaski katmanlari birlikte degerlendirilir.",
        "Referans belgeler korumali goruntulenir; temiz dosya indirme kanali kapatilmis, watermark ve erisim logu eklenmistir.",
        "Profesyonel degerlendirme paneli risk sinifi, guven duzeyi, kritik bulgu ve onerilen islemi standartlastirir.",
        "Nihai karar otomatik skorun yerine gecmez; uzman/operator karari ve fiziksel belge kontrolu ile tamamlanir.",
    ]:
        story.append(bullet(item, styles))

    story.append(p("2. Sistem Mimarisi", styles["H1x"]))
    story.append(image_flow(ASSETS / "architecture.png", 17.5))
    story.append(Spacer(1, 8))
    story.append(pdf_table(
        ["Katman", "Gorev", "Ornek Bilesenler"],
        [
            ["Arayuz", "Kullanicinin inceleme ve karar akisini yonetir.", "Login, Dashboard, Compare, Workstation"],
            ["Controller", "Yetki, veri alma, dosya akisi ve JSON endpointleri.", "Account, Inspection, ReferenceDocument"],
            ["Servis", "Analiz, hizalama, guvenlik terimi, MRZ ve export islemleri.", "ForensicAnalysis, ImageAlignment, CheckDigit"],
            ["Veri/Dosya", "Referans, inceleme ve log verilerinin saklanmasi.", "AppDbContext, CezaDbContext, UploadStorage"],
        ],
        styles,
    ))
    story.append(PageBreak())

    story.append(p("3. Kullanici Akisi", styles["H1x"]))
    for idx, item in enumerate([
        "Kullanici sicil ve sifre ile giris yapar; rol bilgisi oturum biletine eklenir.",
        "Yetkili personel referans belge havuzuna VIS, UV, IR, filigran ve mikrobaski gorsellerini ekler.",
        "Yeni inceleme ekraninda referans belge secilir ve supheli belge katmanlari yuklenir.",
        "Forensic Workstation ekraninda iki belge yan yana acilir; zoom, pan, katman degisimi, ROI ve annotation kullanilir.",
        "Compare ve analiz ekranlarinda skorlar, bulgular, guvenlik terimleri ve profesyonel degerlendirme paneli incelenir.",
        "Operator kararini ve notunu kaydeder; rapor ve gecmis kayit uzerinden izlenebilirlik saglanir.",
    ], 1):
        story.append(p(f"<b>{idx}.</b> {item}", styles["Bodyx"]))

    story.append(p("4. Cok Katmanli Inceleme Teknikleri", styles["H1x"]))
    story.append(image_flow(ASSETS / "layers.png", 17.5))
    story.append(Spacer(1, 8))
    story.append(pdf_table(
        ["Teknik", "Neyi Olcer", "Sahtecilik Sinyali"],
        [
            ["Renk histogrami", "RGB dagilimi ve kanal uyumu", "Farkli murekkep, kagit veya renk profili"],
            ["SSIM", "Yapisal benzerlik", "Montaj, bulanma, yeniden olcekleme"],
            ["Kenar/gradyan", "Yazi ve cizgi keskinligi", "Ust uste baski, splicing, tarama farki"],
            ["Doku/gurultu", "Kagit fiberi ve lokal varyans", "Kopyala-yapistir, farkli kaynak, duzlestirme"],
            ["UV/IR", "Floresan ve IR emilim davranisi", "Guvenlik murekkebi eksikligi veya alan tahrifati"],
            ["Filigran/mikrobaski", "Ince frekans ve stroke yapisi", "Guvenlik baskisi eksikligi veya mikro yazi bozulmasi"],
        ],
        styles,
    ))
    story.append(PageBreak())

    story.append(p("5. Profesyonel Degerlendirme Standardi", styles["H1x"]))
    story.append(image_flow(ASSETS / "assessment.png", 17.5))
    story.append(p("Yeni eklenen kurumsal katman analiz sonucunu yalnizca ham skor olarak degil; risk sinifi, guven duzeyi, kritik bulgular, delil notlari ve onerilen islem basliklariyla sunar. Bu yapi karar kalitesini ve sunum dilini standartlastirir.", styles["Bodyx"]))

    story.append(p("6. Guvenlik ve Gizlilik Onlemleri", styles["H1x"]))
    for item in [
        "Referans gorseller dogrudan /Uploads/References yolu ile servis edilmez.",
        "Arayuzde gosterilen referans gorsellere kullanici, tarih, belge ve katman bilgisiyle watermark basilir.",
        "Korumali gorseller icin no-cache/no-store basliklari eklenir.",
        "Referans erisimleri gunluk log dosyalarina yazilir.",
        "Sag tik ve surukleyerek kaydetme davranisi korumali referans gorsellerde engellenir.",
        "Ekran goruntusu veya harici fotograf alma riskleri icin kurum cihaz politikasi, DLP veya kiosk/VDI onlemleri gerekir.",
    ]:
        story.append(bullet(item, styles))

    story.append(p("7. Raporlama ve Karar Mekanizmasi", styles["H1x"]))
    story.append(pdf_table(
        ["Cikti", "Aciklama", "Kullanim"],
        [
            ["Birlesik skor", "Kanal ve adli tekniklerin agirlikli ozeti", "Hizli risk okuma"],
            ["Kritik bulgular", "Dusuk skorlu ve oncelikli tekniklerden secilen maddeler", "Uzman kontrol listesi"],
            ["ROI analizi", "Secilen bolge icin yeniden teknik analiz", "Supheli alan dogrulama"],
            ["Operator karari", "Uygun, manuel inceleme veya supheli karari", "Resmi surec ve gecmis kaydi"],
            ["Export", "JSON/JPEG/PDF rapor ve annotation ciktilari", "Arsiv ve ust makam sunumu"],
        ],
        styles,
    ))
    story.append(PageBreak())

    story.append(p("8. Mudurluk Sunumu Icin Ana Mesaj", styles["H1x"]))
    story.append(p("Proje, belge sahteciligi incelemesini tekil gorsel bakisindan cikartip cok katmanli, kayit altina alinan, tekrar edilebilir ve raporlanabilir bir adli inceleme akisi haline getirir. Referans belge guvenligi, analiz seffafligi ve operator karari birlikte ele alindigi icin hem teknik inceleme hem de idari sunum ihtiyacina cevap verir.", styles["Bodyx"]))
    story.append(Spacer(1, 12))
    story.append(p("<b>Sunum sonucu:</b> Sistem; egitim, operasyon ve denetim ihtiyacini ayni platformda birlestiren, kapali ag senaryosuna uygun ve genisletilebilir bir belge inceleme altyapisidir.", styles["Bodyx"]))
    story.append(Spacer(1, 18))
    story.append(p("Pasaport ve Belge Sahteciligi Inceleme Sistemi | Kurumsal Tanitim Brosuru", styles["Smallx"]))

    doc.build(story)


if __name__ == "__main__":
    build_doc()
    build_pdf()
    print(OUT_DOCX)
    print(OUT_PDF)
