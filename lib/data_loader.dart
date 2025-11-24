import 'package:cloud_firestore/cloud_firestore.dart';

const Map<String, List<String>> _initialCeyizItems = {

  'mutfak': [
    'Yemek takımı (12 kişilik)', 'Çatal bıçak kaşık takımı', 'Servis tabağı',
    'Salata kasesi', 'Çaydanlık takımı', 'Çay bardakları',
    'Kahve fincan takımı', 'Su bardağı, meşrubat bardağı, şarap bardağı',
    'Tencere seti', 'Sahan seti', 'Cezve takımı',
    'Fırın kabı (borcam, seramik veya döküm)', 'Saklama kapları (cam ve plastik)',
    'Baharatlık takımı', 'Yağlık ve sirkelik', 'Tuzluk, biberlik',
    'Kesme tahtası (ahşap ve plastik)', 'Bıçak seti + bıçak bileme aparatı',
    'Rende, süzgeç, kevgir', 'Kepçe takımı', 'Mutfak makası',
    'Mikser kabı ve ölçü kapları', 'Hamur açma tahtası, merdane',
    'Tepsi (büyük ve küçük boy)', 'Servis maşa ve kepçeleri', 'Ekmeklik',
    'Termos ve sürahi', 'Mutfak önlüğü, eldiven, havlu', 'Bulaşık kurutmalık',
  ],
  'beyazesya': [
    'Buzdolabı', 'Çamaşır makinesi', 'Bulaşık makinesi', 'Fırın',
    'Ocak veya ankastre set', 'Mikrodalga fırın', 'Derin dondurucu',
    'Kurutma makinesi', 'Aspiratör veya davlumbaz', 'Televizyon',
    'Klima veya vantilatör', 'Su arıtma cihazı',
  ],

  'yatakodasi': [
    'Nevresim takımı', 'Pike takımı', 'Battaniye', 'Yorgan', 'Yastıklar',
    'Çarşaf setleri', 'Yatak örtüsü', 'Dekoratif yastıklar', 'Kirli sepeti',
    'Dolap içi düzenleyiciler', 'Takı kutusu veya organizer', 'Gece lambası',
    'Perdeler ve tül', 'Halı veya kilim', 'Ayna (boy aynası veya makyaj aynası)',
    'Makyaj masası ve taburesi', 'Nevresim kutusu veya saklama poşetleri',
  ],
  'banyo': [
    'Havlu seti', 'Bornoz takımı', 'Banyo paspası', 'Sabunluk, diş fırçalığı seti',
    'Çamaşır sepeti', 'Duş perdesi veya cam siperlik', 'Banyo dolabı veya organizer',
    'Banyo kokuları, mumlar', 'Saç kurutma havlusu', 'Banyo terliği',
    'Tırnak makası seti', 'Kulak çubuğu, pamukluk', 'Lavabo üstü düzenleyici',
    'Tuvalet fırçası ve çöp kovası', 'Askılık, havlu askısı', 'Tartı',
  ],
  'salon': [
    'Perde ve tül', 'Halı', 'Kırlent seti', 'TV ünitesi', 'Orta sehpa, zigon sehpa',
    'Abajur veya lambader', 'Duvar saati', 'Tablo veya çerçeve',
    'Dekoratif obje, biblo, vazo', 'Koltuk örtüsü veya battaniyesi',
    'Runner ve sehpa örtüsü', 'Misafir terliği', 'Oda kokusu ve mumlar',
    'Şekerlik, lokumluk', 'Fotoğraf albümü veya misafir defteri',
  ],
  'elektronik': [
    'Su ısıtıcı (kettle)', 'Mikser veya blender seti', 'El mikseri',
    'Tost makinesi', 'Elektrikli süpürge', 'Şarjlı el süpürgesi', 'Ütü',
    'Buhar kazanlı ütü', 'Kahve makinesi (Türk kahvesi, filtre, kapsül)',
    'Airfryer veya fritöz', 'Mutfak robotu', 'Saç kurutma makinesi',
    'Saç şekillendirici veya düzleştirici', 'Buhar makinesi veya nemlendirici',
    'Ekmek kızartma makinesi', 'Mini fırın', 'Elektrikli ızgara', 'Dikiş makinesi',
  ],
  'evtekstili': [
    'Masa örtüsü (günlük ve misafirlik)', 'Runner seti', 'Kumaş peçeteler',
    'Koltuk örtüsü', 'Perde (tül, fon, stor)', 'Halı (mutfak, yatak odası, antre için)',
    'Battaniye ve pike yedekleri', 'Yastık kılıfı yedekleri', 'Yatak etekliği',
    'Minder kılıfları', 'Klozet takımı', 'Paspas takımı', 'Şal veya örtü seti',
    'Sandalye minderi',
  ],
};
Future<void> loadInitialCeyizData() async {
  final firestore = FirebaseFirestore.instance;
  final batch = firestore.batch();
  final ceyizCollection = firestore.collection('ceyiz');
  
  print('--- Başlangıç Çeyiz Verisi Yükleniyor ---');

  _initialCeyizItems.forEach((categoryName, items) {
    for (var itemName in items) {
      final docRef = ceyizCollection.doc(); 
      batch.set(docRef, {
        'isim': itemName, 
        'kategori': categoryName,
        'alindi': false,
        'date': Timestamp.now(), 
      });
      print('Eklendi: $categoryName / $itemName');
    }
  });
  try {
    await batch.commit();
    print('--- TÜM ÇEYİZ VERİLERİ BAŞARIYLA YÜKLENDİ! ---');
  } catch (e) {
    print('Hata: Çeyiz verileri yüklenirken bir sorun oluştu: $e');
  }
}