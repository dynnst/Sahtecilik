import '../models/security_term.dart';

class SecurityGlossaryService {
  static const List<SecurityTerm> allTerms = [
    SecurityTerm(
      id: 'guilloche',
      title: 'Guilloche (Giyoş Deseni)',
      category: 'Güvenlik Deseni',
      description: 'Matematiksel eğrilerden oluşan, birbiri içine geçmiş kesintisiz ince geometrik çizgiler bütünüdür.',
      howToInspect: 'Büyüteç altında çizgilerin sürekliliğini, kesintisizliğini ve renk değişimlerini kontrol edin.',
      forgeryIndicators: 'Mürekkep püskürtmeli veya lazer yazıcılarda çizgiler noktalı (pikselleşmiş), kırık veya kalın görünür.',
      layer: 'vis',
    ),
    SecurityTerm(
      id: 'hologram',
      title: 'Hologram / Kinegram (DOVID)',
      category: 'Optik Değişken Unsur',
      description: 'Işığın geliş açısına göre renk ve desen değiştiren, derinlik hissi veren optik kırınım elemanıdır.',
      howToInspect: 'Belgeyi farklı açılarda eğerek desenin akıcı biçimde renk ve şekil değiştirip değiştirmediğini inceleyin.',
      forgeryIndicators: 'Sahte belgelerde metalik düz folyo kullanılır; açı değiştiğinde renk veya desen dönüşümü gerçekleşmez.',
      layer: 'vis',
    ),
    SecurityTerm(
      id: 'ovi',
      title: 'OVI (Optik Değişken Mürekkep)',
      category: 'Özel Mürekkep',
      description: 'Belgeye dik bakıldığında bir renk (örn. yeşil), eğik bakıldığında başka bir renk (örn. mor) veren özel pigmentli mürekkep.',
      howToInspect: 'Belgeyi 45-90 derece eğerek renk geçişinin ani ve berrak olup olmadığını gözlemleyin.',
      forgeryIndicators: 'Normal metalik boyalar renk değiştirmez, sadece parlar; geçiş efekti oluşmaz.',
      layer: 'vis',
    ),
    SecurityTerm(
      id: 'microprint',
      title: 'Microprint (Mikro Yazı)',
      category: 'Baskı Güvenliği',
      description: 'Çıplak gözle düz çizgi gibi görünen ancak büyüteç altında okunan mikroskobik harfler ve rakamlar.',
      howToInspect: 'En az 8x-10x büyüteç kullanarak harflerin netliğini ve okunabilirliğini inceleyin.',
      forgeryIndicators: 'Yüksek çözünürlüklü olmayan yazıcılarda harfler birbirine yapışır, leke veya bulanık çizgi şeklinde görünür.',
      layer: 'micro',
    ),
    SecurityTerm(
      id: 'watermark',
      title: 'Watermark (Filigran)',
      category: 'Kağıt Güvenliği',
      description: 'Kağıt hamurunun üretimi sırasında lif yoğunluğu değiştirilerek oluşturulan, ışığa tutulduğunda görünen çok kademeli gölgeli desen.',
      howToInspect: 'Belgeyi arkadan gelen güçlü bir ışığa tutun. Açık ve koyu ton geçişlerini kontrol edin.',
      forgeryIndicators: 'Yüzeye baskı veya kimyasal vernikle yapılmış sahte filigranlar UV ışık altında parlar veya ışığa tutulmadan da yüzeyde iz bırakır.',
      layer: 'watermark',
    ),
    SecurityTerm(
      id: 'uv_fluorescence',
      title: 'UV Floresans & Gizli Lifler',
      category: 'Işık / Spektral Güvenlik',
      description: '365 nm UV (Morötesi) ışık altında parlama veren özel floresan mürekkepler ve kağıt içine serpiştirilmiş güvenlik lifleri.',
      howToInspect: 'UV fener veya UV lamba altında pasaport sayfasını inceleyin. Orijinal pasaport kağıdı UV altında mat kalmalı, zemin parlamamalıdır.',
      forgeryIndicators: 'Standart fotokopi kağıtları optik beyazlatıcı içerdiğinden UV ışık altında tamamen parlak mavi-beyaz parlar (Optical Brightener).',
      layer: 'uv',
    ),
    SecurityTerm(
      id: 'ir_absorbing',
      title: 'IR Soğurma / Geçirgenlik (Metamerik Mürekkep)',
      category: 'Kızılötesi Güvenlik',
      description: 'Normal ışıkta aynı görünen ancak kızılötesi (IR 850 nm) ışık altında biri kaybolan diğeri görünen metamerik mürekkep çifti.',
      howToInspect: 'IR kamera filtresi altında incelendiğinde metinlerin veya çizimlerin belirli bölümlerinin kaybolması gerekir.',
      forgeryIndicators: 'Tahrifat yapılan kısımlarda sonradan eklenen kalem veya toner mürekkebi IR altında farklı tepki verir.',
      layer: 'ir',
    ),
    SecurityTerm(
      id: 'rainbow_printing',
      title: 'Rainbow / Iris Printing (Gökkuşağı Baskı)',
      category: 'Baskı Güvenliği',
      description: 'Farklı renklerin tek seferde baskı kalıbında birbirine karıştırılarak kesintisiz ve kademeli renk geçişi oluşturulması.',
      howToInspect: 'Arka plan zeminindeki renk geçişlerinin pürüzsüz ve dalgasız olduğunu kontrol edin.',
      forgeryIndicators: 'Standart CMYK yazıcılarda renk geçişi nokta nokta (tramlı) görünür, pürüzsüz degrade oluşturamaz.',
      layer: 'vis',
    ),
    SecurityTerm(
      id: 'intaglio',
      title: 'Intaglio (Çukur / Kabartma Baskı)',
      category: 'Dokunsal Güvenlik',
      description: 'Yüksek basınç altında metal kalıplarla kağıda aktarılan ve parmak uçlarıyla hissedilebilen kabartmalı mürekkep tabakası.',
      howToInspect: 'Parmak ucunuzla belge başlığı veya portre çerçevesindeki kabartma dokusunu yoklayın.',
      forgeryIndicators: 'Fotokopi veya düz ofset baskılarda kabartma hissi oluşmaz, yüzey tamamen kaygan ve düzdür.',
      layer: 'vis',
    ),
    SecurityTerm(
      id: 'sewing_thread',
      title: 'Dikiş İpliği & Cilt Güvenliği',
      category: 'Fiziksel Cilt Güvenliği',
      description: 'Pasaport formalarını bir arada tutan, UV ışık altında çok renkli parlayan özel sentetik güvenlik ipliği.',
      howToInspect: 'Pasaportun orta sayfasına giderek dikiş ipliğini UV ışık altında ve büyüteçle kontrol edin.',
      forgeryIndicators: 'Sayfa ekleme/değiştirme durumlarında dikiş ipliği delikleri genişlemiş, yıpranmış veya farklı renkte iplik kullanılmıştır.',
      layer: 'uv',
    ),
  ];

  static List<SecurityTerm> search(String query) {
    if (query.trim().isEmpty) return allTerms;
    final q = query.toLowerCase();
    return allTerms.where((t) {
      return t.title.toLowerCase().contains(q) ||
          t.category.toLowerCase().contains(q) ||
          t.description.toLowerCase().contains(q);
    }).toList();
  }
}
