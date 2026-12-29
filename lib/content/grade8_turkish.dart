import '../domain/question.dart';
import 'pickers.dart';

/// Turkish castles of year eight. Every question is a draft waiting for
/// teacher approval.
final clauseCastle = Castle(
  id: 'turkish8-clause-square',
  grade: 8,
  map: 'words',
  name: 'Cümle Meydanı',
  region: 'Sözvadi',
  unit: 'Dil Bilgisi, Yazım ve Noktalama',
  before:
      'Meydanda cümleler dağıldı Komutanım. Özne bir yanda, yüklem öbür '
      'yanda kaldı!',
  after: 'Her sözcük yerini buldu Komutanım! Meydan dimdik ayakta.',
  templates: [
    wordList(
      't8-verbal-easy',
      _verbals,
      Difficulty.easy,
      prompt: 'Bu cümledeki fiilimsi hangisidir?',
      hint: 'Eylem kökünden gelen ama çekimli olmayan sözcüğü ara.',
      entries: const [
        (
          '“Okumak insanı her yaşta geliştirir.”',
          'okumak',
          'insanı|geliştirir|her yaşta',
          'oku-mak isim-fiildir.',
        ),
        (
          '“Koşan at tepeyi aştı.”',
          'koşan',
          'at|tepeyi|aştı',
          'koş-an sıfat-fiildir.',
        ),
        (
          '“Çocuk gülerek kapıyı açtı.”',
          'gülerek',
          'çocuk|kapıyı|açtı',
          'gül-erek zarf-fiildir.',
        ),
        (
          '“Bekçi yorulunca hemen oturdu.”',
          'yorulunca',
          'bekçi|oturdu|hemen',
          'yorul-unca zarf-fiildir.',
        ),
        (
          '“Kırılacak eşyaları dün ayırdık.”',
          'kırılacak',
          'eşyaları|ayırdık|dün',
          'kırıl-acak eşya: sıfat-fiil.',
        ),
        (
          '“Uzun zamandır yürümeyi özledik.”',
          'yürümeyi',
          'uzun|zamandır|özledik',
          'yürü-me isim-fiildir.',
        ),
        (
          '“Kimseyi görmeden eve döndük.”',
          'görmeden',
          'kimseyi|eve|döndük',
          'gör-meden zarf-fiildir.',
        ),
      ],
    ),
    wordList(
      't8-verbal-medium',
      _verbals,
      Difficulty.medium,
      prompt: 'Tırnak içindeki fiilimsinin türü nedir?',
      hint: 'İsim gibi mi, sıfat gibi mi, zarf gibi mi kullanılmış?',
      entries: const [
        (
          'Usta “çalışmayı” çok sever.',
          'isim-fiil',
          'sıfat-fiil|zarf-fiil|çekimli fiil',
          '-ma eki isim-fiil yapar.',
        ),
        (
          '“Gelen” kervanı karşıladık.',
          'sıfat-fiil',
          'zarf-fiil|isim-fiil|çekimli fiil',
          '-en eki almış, kervanı '
              'niteliyor.',
        ),
        (
          'Haberci “koşarak” geldi.',
          'zarf-fiil',
          'isim-fiil|sıfat-fiil|çekimli fiil',
          '-arak eki almış, “Nasıl '
              'geldi?” sorusuna yanıt veriyor.',
        ),
        (
          '“Bilinmeyen” yollardan geçtik.',
          'sıfat-fiil',
          'isim-fiil|zarf-fiil|çekimli fiil',
          '-en eki almış, yolları '
              'niteliyor.',
        ),
        (
          'Güneş “doğunca” yola çıktık.',
          'zarf-fiil',
          'sıfat-fiil|çekimli fiil|isim-fiil',
          '-unca eki “Ne zaman?” '
              'sorusuna yanıt verir.',
        ),
        (
          'Onun “gülüşü” herkesi ısıttı.',
          'isim-fiil',
          'zarf-fiil|çekimli fiil|sıfat-fiil',
          '-üş eki isim-fiil yapar.',
        ),
        (
          'Köylüler köprüyü “onardı”.',
          'çekimli fiil',
          'isim-fiil|sıfat-fiil|zarf-fiil',
          'Kip ve kişi almış, cümlenin '
              'yüklemi. Fiilimsi değil.',
        ),
      ],
    ),
    wordList(
      't8-verbal-hard',
      _verbals,
      Difficulty.hard,
      prompt: 'Hangi cümlede fiilimsi yoktur?',
      hint: 'Her cümlede yüklemden başka eylem anlamlı sözcük ara.',
      entries: const [
        (
          'Kâtip dört cümleyi inceliyor.',
          'Kale akşam sessizdi.',
          'Duran saat çalıştı.|Yazmayı özledim.|Gidince haber ver.',
          '“Duran, yazmayı, gidince” fiilimsidir.',
        ),
        (
          'Hatip dört cümle söyledi.',
          'Çakmak çantada kalmış.',
          'Gülmek iyi gelir.|Bakan göz görür.|Koşa koşa geldi.',
          '“Çakmak” bir eşyanın adıdır, fiilimsi sayılmaz.',
        ),
        (
          'Öğretmen dört cümle yazdı.',
          'Dondurma çabuk eridi.',
          'Beklemek zordur.|Akan su durmaz.|Sorarak bulduk.',
          '“Dondurma” kalıcı ad olmuştur.',
        ),
        (
          'Yazar dört cümle kurdu.',
          'Yarın pazara gideceğiz.',
          'Gidecek yol uzun.|Gitmeden ara.|Gitmek istiyor.',
          '“Gideceğiz” çekimli fiildir, yüklemdir.',
        ),
        (
          'Şair dört cümle okudu.',
          'Dolmuş köşede bekliyor.',
          'Solmuş gül koktu.|Ağlayan sustu.|Susup dinledik.',
          '“Dolmuş” burada bir taşıtın adıdır.',
        ),
        (
          'Rehber dört cümle not etti.',
          'Tepeden vadi görünür.',
          'Görülecek yer çok.|Görmeye geldik.|Görünce şaşırdı.',
          '“Görünür” çekimli fiildir, yüklemdir.',
        ),
        (
          'Aşçı dört cümle söyledi.',
          'Kavurma sofraya geldi.',
          'Pişen çorba taştı.|Pişirmek zevkli.|Tadınca beğendi.',
          '“Kavurma” burada bir yemeğin adıdır.',
        ),
      ],
    ),
    wordList(
      't8-part-easy',
      _parts,
      Difficulty.easy,
      prompt: 'Bu cümlenin öznesi hangisidir?',
      hint: 'Yükleme “Kim?” ya da “Ne?” diye sor.',
      entries: const [
        (
          '“Akşam köye yaşlı bir gezgin geldi.”',
          'yaşlı bir gezgin',
          'akşam|köye|geldi',
          'Kim geldi? Yaşlı bir gezgin.',
        ),
        (
          '“Köprünün taşlarını seller götürdü.”',
          'seller',
          'köprünün taşlarını|götürdü|köprünün',
          'Ne götürdü? Seller.',
        ),
        (
          '“Dün gece kapı üç kez çaldı.”',
          'kapı',
          'dün gece|üç kez|çaldı',
          'Ne çaldı? Kapı.',
        ),
        (
          '“Mektubu bana çırak okudu.”',
          'çırak',
          'mektubu|bana|okudu',
          'Kim okudu? Çırak.',
        ),
        (
          '“Bahçede kırmızı güller açtı.”',
          'kırmızı güller',
          'bahçede|açtı|kırmızı',
          'Ne açtı? Kırmızı güller.',
        ),
        (
          '“Haberi herkes aynı anda duydu.”',
          'herkes',
          'haberi|aynı anda|duydu',
          'Kim duydu? Herkes.',
        ),
        (
          '“Bu kaleyi yıllar önce atalarımız yaptı.”',
          'atalarımız',
          'bu kaleyi|yıllar önce|yaptı',
          'Kim yaptı? Atalarımız.',
        ),
      ],
    ),
    wordList(
      't8-part-medium',
      _parts,
      Difficulty.medium,
      prompt: 'Tırnak içindeki bölüm hangi ögedir?',
      hint: 'Yükleme “Neyi?”, “Nereye?”, “Ne zaman?”, “Nasıl?” diye sor.',
      entries: const [
        (
          'Usta “kapıyı” onardı.',
          'belirtili nesne',
          'özne|yer tamlayıcısı|zarf tamlayıcısı',
          'Neyi onardı? Kapıyı.',
        ),
        (
          'Kervan “kaleye” yaklaştı.',
          'yer tamlayıcısı',
          'belirtili nesne|zarf tamlayıcısı|özne',
          'Nereye yaklaştı? '
              'Kaleye.',
        ),
        (
          'Askerler “sabaha kadar” yürüdü.',
          'zarf tamlayıcısı',
          'yer tamlayıcısı|özne|belirtili nesne',
          'Ne zamana kadar '
              'yürüdü? Sabaha kadar.',
        ),
        (
          '“Rüzgâr” çadırı devirdi.',
          'özne',
          'zarf tamlayıcısı|belirtili nesne|yer tamlayıcısı',
          'Ne devirdi? Rüzgâr.',
        ),
        (
          'Çocuk “bahçeden” gül topladı.',
          'yer tamlayıcısı',
          'özne|belirtili nesne|zarf tamlayıcısı',
          'Nereden topladı? '
              'Bahçeden.',
        ),
        (
          'Bekçi “korkusuzca” ilerledi.',
          'zarf tamlayıcısı',
          'belirtili nesne|yer tamlayıcısı|özne',
          'Nasıl ilerledi? '
              'Korkusuzca.',
        ),
        (
          'Hattat “bu yazıyı” bir ayda bitirdi.',
          'belirtili nesne',
          'zarf tamlayıcısı|özne|yer tamlayıcısı',
          'Neyi bitirdi? Bu '
              'yazıyı.',
        ),
      ],
    ),
    wordList(
      't8-part-hard',
      _parts,
      Difficulty.hard,
      prompt: 'Bu cümlede vurgulanan öge hangisidir?',
      hint: 'Vurgu, yüklemden hemen önceki ögededir.',
      entries: const [
        (
          '“Komutan haritayı çadırda inceledi.”',
          'yer tamlayıcısı',
          'özne|belirtili nesne|zarf tamlayıcısı',
          'Yüklemden önce “çadırda” var.',
        ),
        (
          '“Çadırda haritayı komutan inceledi.”',
          'özne',
          'belirtili nesne|yer tamlayıcısı|zarf tamlayıcısı',
          'Yüklemden önce “komutan” var.',
        ),
        (
          '“Komutan çadırda haritayı inceledi.”',
          'belirtili nesne',
          'özne|zarf tamlayıcısı|yer tamlayıcısı',
          'Yüklemden önce “haritayı” var.',
        ),
        (
          '“Kervan kaleden sabahleyin ayrıldı.”',
          'zarf tamlayıcısı',
          'özne|yer tamlayıcısı|belirtili nesne',
          'Yüklemden önce “sabahleyin” var.',
        ),
        (
          '“Sabahleyin kaleden kervan ayrıldı.”',
          'özne',
          'zarf tamlayıcısı|yer tamlayıcısı|belirtili nesne',
          'Yüklemden önce “kervan” var.',
        ),
        (
          '“Usta köprüyü sabırla ördü.”',
          'zarf tamlayıcısı',
          'belirtili nesne|özne|yer tamlayıcısı',
          'Yüklemden önce “sabırla” var.',
        ),
        (
          '“Elif mektubu kuleye bıraktı.”',
          'yer tamlayıcısı',
          'belirtili nesne|özne|zarf tamlayıcısı',
          'Yüklemden önce “kuleye” var.',
        ),
      ],
    ),
    wordList(
      't8-write-easy',
      _writing,
      Difficulty.easy,
      prompt: 'Hangisi doğru yazılmıştır?',
      hint: 'Birleşik sözcüklere ve sık karıştırılan yazımlara dikkat et.',
      entries: const [
        (
          'Düzeltmen, metindeki bir sözcüğü denetliyor.',
          'art arda',
          'ardarda|art-arda|ard arda',
          '“Art arda” ayrı ve t ile yazılır.',
        ),
        (
          'Düzeltmen, başlığı denetliyor.',
          'laboratuvar',
          'laboratuar|labaratuvar|laboratuvâr',
          'Doğru yazılışı “laboratuvar”.',
        ),
        (
          'Düzeltmen, son paragrafı denetliyor.',
          'her şey',
          'herşey|her-şey|herşeğ',
          '“Şey” sözcüğü ayrı yazılır.',
        ),
        (
          'Düzeltmen, dipnotu denetliyor.',
          'peki',
          'pek i|peki’|pekii',
          '“Peki” bitişik yazılır.',
        ),
        (
          'Düzeltmen, duyuruyu denetliyor.',
          'fark etmek',
          'farketmek|fark-etmek|farkletmek',
          'Ses düşmesi ya da türemesi olmadığı için ayrı yazılır.',
        ),
        (
          'Düzeltmen, mektubu denetliyor.',
          'hissetmek',
          'his etmek|hiss etmek|hisetmek',
          'Ses türediği için bitişik yazılır.',
        ),
        (
          'Düzeltmen, raporu denetliyor.',
          'ayrı ayrı',
          'ayrıayrı|ayrı-ayrı|ayrıyarı',
          'İkilemeler ayrı yazılır.',
        ),
      ],
    ),
    wordList(
      't8-write-medium',
      _writing,
      Difficulty.medium,
      prompt: 'Ayraçla gösterilen yere hangi işaret gelmelidir?',
      hint: 'Cümleyi oku ve işaretin görevini düşün.',
      entries: const [
        (
          'Bazıları okumayı ( ) bazıları yazmayı sever.',
          'Virgül',
          'Noktalı virgül|İki nokta|Üç nokta',
          'Sıralı bölümler virgülle '
              'ayrılır.',
        ),
        (
          'Erkek adları Can, Mert ( ) kız adları Ada, Ece.',
          'Noktalı virgül',
          'İki nokta|Üç nokta|Kısa çizgi',
          'İçinde virgül olan bölümler noktalı virgülle ayrılır.',
        ),
        (
          'Bu yolu ( ) inanın bana ( ) yalnızca o bilir.',
          'Virgül',
          'Noktalı virgül|İki nokta|Eğik çizgi',
          'Ara sözün başına ve sonuna virgül konur.',
        ),
        (
          'Gitmek mi zor ( ) kalmak mı?',
          'Virgül',
          'Soru işareti|Nokta|Üç nokta',
          'Sıralı sorularda soru işareti '
              'yalnızca sona konur.',
        ),
        (
          'Söylemek istedim ama ( )',
          'Üç nokta',
          'Virgül|İki nokta|Noktalı virgül',
          'Tamamlanmamış cümlenin '
              'sonuna üç nokta konur.',
        ),
        (
          '2026 ( ) 2027 eğitim yılı başladı.',
          'Kısa çizgi',
          'Virgül|Noktalı virgül|İki nokta',
          'Birbirini izleyen yılların '
              'arasına kısa çizgi konur.',
        ),
        (
          'Tek bir isteği vardı ( ) memleketini görmek.',
          'İki nokta',
          'Noktalı virgül|Nokta|Üç nokta',
          'Açıklamadan önce iki nokta '
              'konur.',
        ),
      ],
    ),
    wordList(
      't8-write-hard',
      _writing,
      Difficulty.hard,
      prompt: 'Bu cümledeki anlatım bozukluğunun nedeni nedir?',
      hint:
          'Aynı anlamlı iki söz mü, çelişen sözler mi, yanlış yerdeki '
          'bir sözcük mü, eksik bir öge mi?',
      entries: const [
        (
          '“Kulağıma alçak sesle fısıldadı.”',
          'gereksiz sözcük',
          'çelişen sözler|yanlış yerdeki sözcük|eksik öge',
          'Fısıldamak zaten alçak sesle konuşmaktır.',
        ),
        (
          '“Kesinlikle bu gece gelebilir.”',
          'çelişen sözler',
          'gereksiz sözcük|eksik öge|yanlış yerdeki sözcük',
          '“Kesinlikle” ile olasılık bildiren “gelebilir” çelişir.',
        ),
        (
          '“Yeni eve gelmişti ki telefon çaldı.”',
          'yanlış yerdeki sözcük',
          'gereksiz sözcük|çelişen sözler|eksik öge',
          'Doğrusu: “Eve yeni gelmişti.”',
        ),
        (
          '“Onu çok seviyor ve güveniyordu.”',
          'eksik öge',
          'çelişen sözler|gereksiz sözcük|yanlış yerdeki sözcük',
          'Güvenmek “ona” ister. Doğrusu: “ve ona güveniyordu.”',
        ),
        (
          '“Geri iade edilen kitaplar burada.”',
          'gereksiz sözcük',
          'eksik öge|yanlış yerdeki sözcük|çelişen sözler',
          'İade etmek zaten geri vermektir.',
        ),
        (
          '“Aşağı yukarı tam üç saat bekledik.”',
          'çelişen sözler',
          'eksik öge|gereksiz sözcük|yanlış yerdeki sözcük',
          '“Aşağı yukarı” ile “tam” çelişir.',
        ),
        (
          '“Çok başım ağrıyor.”',
          'yanlış yerdeki sözcük',
          'çelişen sözler|eksik öge|gereksiz sözcük',
          'Doğrusu: “Başım çok ağrıyor.”',
        ),
      ],
    ),
  ],
  riddle: riddles(const [
    (
      'Cümlenin sonunda otururum. Ben susarsam herkes susar.',
      'nokta',
      'virgül|özne|soru',
      'Nokta cümleyi bitirir.',
    ),
    (
      'Ben olmadan cümle kurulmaz. İşi, oluşu ben bildiririm.',
      'yüklem',
      'özne|nesne|virgül',
      'Yüklem, cümlenin temel ögesidir.',
    ),
    (
      'İşi yapan benim ama bazen saklanırım. Yükleme sor, bulursun.',
      'özne',
      'yüklem|nokta|bağlaç',
      'Gizli özne, yükleme sorularak '
          'bulunur.',
    ),
    (
      'Eylemden doğdum ama eylem gibi çekilmem.',
      'fiilimsi',
      'zamir|bağlaç|ünlem',
      'Fiilimsi eylemden türer, kip eki almaz.',
    ),
    (
      'Belim bükük, işim sormak.',
      'soru işareti',
      'virgül|nokta|kesme işareti',
      'Soru işareti soru cümlesinin '
          'sonundadır.',
    ),
    (
      'Ağacın yaprağı değil, defterin yüzüyüm.',
      'sayfa',
      'kapak|kalem|dal',
      'Defter sayfalardan oluşur.',
    ),
  ]),
);

const _verbals = 'Fiilimsiler';
const _parts = 'Cümlenin ögeleri';
const _writing = 'Yazım, noktalama ve anlatım';

final insightCastle = Castle(
  id: 'turkish8-insight-garden',
  grade: 8,
  map: 'feelings',
  name: 'Mana Bahçesi',
  region: 'Sözvadi',
  unit: 'Sözcükte, Cümlede ve Parçada Anlam',
  before:
      'Bahçenin bilgeleri derin sözler söylüyor Komutanım, ama anlamlarını '
      'sis örtmüş!',
  after: 'Sözlerin manası ortaya çıktı Komutanım! Bilgeler sizi bekliyor.',
  templates: [
    wordList(
      't8-word-easy',
      _words,
      Difficulty.easy,
      prompt: 'Tırnak içindeki sözcük burada ne anlama gelir?',
      hint: 'Sözcüğün yerine şıkları koy ve cümleyi yeniden oku.',
      note: quotedNote,
      entries: const [
        (
          'Yazarın “sade” dili herkesi çekti.',
          'süssüz, yalın',
          'şekersiz|renksiz|kısa boylu',
          'Dil için “sade”, yalın demektir.',
        ),
        (
          'Bu “yanık” ses hepimizi ağlattı.',
          'dokunaklı',
          'kavrulmuş|kısık|esmer',
          'Ses için “yanık”, içe işleyen '
              'demektir.',
        ),
        (
          'Toplantıda “keskin” bir tartışma çıktı.',
          'sert',
          'sivri|kısa|ışıltılı',
          'Tartışma için “keskin”, sert demektir.',
        ),
        (
          'Onun “ham” düşünceleri zamanla olgunlaştı.',
          'gelişmemiş',
          'pişmemiş|kirli|tatsız',
          'Düşünce için “ham”, olgunlaşmamış '
              'demektir.',
        ),
        (
          'Usta, işe “kuru” bir selamla başladı.',
          'içten olmayan',
          'susuz|zayıf|yüksek sesli',
          'Selam için “kuru”, ilgisiz '
              'demektir.',
        ),
        (
          'Hikâyenin “düğümü” son sayfada çözüldü.',
          'merak uyandıran sorun',
          'ip bağı|ilk cümle|resim',
          'Hikâyede “düğüm”, çözülmeyi '
              'bekleyen sorundur.',
        ),
        (
          'Bu haber köyde “deprem” etkisi yaptı.',
          'büyük sarsıntı',
          'yer kayması|gürültü|yağmur',
          'Haberin yarattığı sarsıntı '
              'anlatılıyor.',
        ),
      ],
    ),
    wordList(
      't8-word-medium',
      _words,
      Difficulty.medium,
      prompt: 'Bu cümlede hangi söz sanatı vardır?',
      hint:
          'Konuşturulan bir varlık mı, abartma mı, karşıtlık mı, benzetme '
          'mi?',
      entries: const [
        (
          'Kandil dedi ki: “Ben yanmazsam sen nasıl göreceksin?”',
          'Konuşturma',
          'Abartma|Karşıtlık|Benzetme',
          'Kandil insan gibi konuşturulmuş.',
        ),
        (
          'Gülerken ağlayan, ağlarken gülen bir şehirdi.',
          'Karşıtlık',
          'Benzetme|Konuşturma|Abartma',
          'Gülmek ile ağlamak karşıttır.',
        ),
        (
          'Bir hapşırsam bütün kasaba uçup gider.',
          'Abartma',
          'Konuşturma|Benzetme|Karşıtlık',
          'Hapşırık kasabayı uçuramaz.',
        ),
        (
          'Umut, karanlıkta yanan bir kandildir.',
          'Benzetme',
          'Karşıtlık|Abartma|Konuşturma',
          'Umut kandile benzetilmiş.',
        ),
        (
          'Çınar, “Kaç nesil geçti gölgemden.” diye iç çekti.',
          'Konuşturma',
          'Benzetme|Karşıtlık|Abartma',
          'Çınar konuşturulmuş.',
        ),
        (
          'Merakından çatlayıp yüz parça oldu.',
          'Abartma',
          'Karşıtlık|Konuşturma|Benzetme',
          'Merak, olduğundan büyük '
              'gösterilmiş.',
        ),
        (
          'Kimi varlıkta yoksul, kimi yoklukta zengindir.',
          'Karşıtlık',
          'Abartma|Benzetme|Konuşturma',
          'Varlık-yokluk, yoksul-zengin '
              'karşıttır.',
        ),
      ],
    ),
    wordList(
      't8-word-hard',
      _words,
      Difficulty.hard,
      prompt: 'Tırnak içindeki sözle anlatılmak istenen nedir?',
      hint: 'Cümlenin öteki bölümü sözün anlamını açıklıyor.',
      note: quotedNote,
      entries: const [
        (
          'Yazar “kendi mürekkebiyle” yazmalı, kimseyi taklit etmemeli.',
          'özgün olmak',
          'çok yazmak|elle yazmak|pahalı kalem almak',
          '“Taklit etmemek” sözü özgünlüğü anlatıyor.',
        ),
        (
          'Eleştirmen, şiirin “kapısını çalıp geçmiş”, içine girmemiş.',
          'yüzeysel incelemek',
          'şiiri beğenmek|şiir yazmak|şairle konuşmak',
          '“İçine girmemek” yüzeysel kalmaktır.',
        ),
        (
          'Bu roman “sayfaları kendi çeviriyor”, elimden bırakamadım.',
          'sürükleyici olmak',
          'kısa olmak|resimli olmak|yeni basılmak',
          '“Elimden bırakamadım” sürükleyiciliği anlatır.',
        ),
        (
          'Usta “sözü terazide tartar”, öyle konuşurdu.',
          'düşünerek konuşmak',
          'yüksek sesle konuşmak|çok konuşmak|alışveriş yapmak',
          'Tartmak, ölçüp düşünmektir.',
        ),
        (
          'Sanatçı “yaşadığı toprağın sesini” duyurmalı.',
          'kendi toplumunu anlatmak',
          'şarkı söylemek|çiftçilik yapmak|sessiz kalmak',
          'Toprağın sesi, toplumun duygularıdır.',
        ),
        (
          'Eski kitaplar “yarına uzanan köprüdür”.',
          'geçmişi geleceğe taşımak',
          'yolculuk yapmak|köprü çizmek|çabuk eskimek',
          'Kitap, geçmişi geleceğe bağlar.',
        ),
        (
          'Genç şair henüz “kabuğunu kıramadı”.',
          'kendini gösterememek',
          'yumurta kırmak|şiiri bırakmak|hastalanmak',
          'Kabuğunu kırmak, ortaya çıkmaktır.',
        ),
      ],
    ),
    wordList(
      't8-sentence-easy',
      _sentences,
      Difficulty.easy,
      prompt: 'Bu cümlede hangi anlam vardır?',
      hint:
          'Konuşan kişi ne yapıyor: öneriyor mu, yakınıyor mu, pişman mı, '
          'varsayıyor mu?',
      entries: const [
        (
          '“Bu yolu değil, ırmak kıyısını denesen daha iyi olur.”',
          'öneri',
          'yakınma|pişmanlık|varsayım',
          'Karşısındakine yol gösteriyor.',
        ),
        (
          '“Her işi yine bana bıraktınız!”',
          'yakınma',
          'öneri|varsayım|pişmanlık',
          'Durumdan şikâyet ediyor.',
        ),
        (
          '“Ah, o gün ona inanmasaydım!”',
          'pişmanlık',
          'varsayım|yakınma|öneri',
          'Yaptığından dolayı üzülüyor.',
        ),
        (
          '“Diyelim ki kapı kilitli, o zaman ne yaparız?”',
          'varsayım',
          'pişmanlık|öneri|yakınma',
          '“Diyelim ki” bir an için kabul '
              'etmektir.',
        ),
        (
          '“Tut ki yolumuzu kaybettik.”',
          'varsayım',
          'yakınma|pişmanlık|öneri',
          '“Tut ki” varsayım bildirir.',
        ),
        (
          '“Bir kez de sabah çalışmayı dene.”',
          'öneri',
          'varsayım|yakınma|pişmanlık',
          'Yeni bir yol öneriyor.',
        ),
        (
          '“Kimse hâlimizi sormuyor ki!”',
          'yakınma',
          'pişmanlık|varsayım|öneri',
          'İlgisizlikten şikâyet ediyor.',
        ),
      ],
    ),
    wordList(
      't8-sentence-medium',
      _sentences,
      Difficulty.medium,
      prompt: 'Bu cümleye anlamca en yakın olan hangisidir?',
      hint: 'İki cümlenin verdiği yargı aynı olmalı.',
      entries: const [
        (
          '“Okumadan yazan, kuyudan su çekmeden bahçe sulamaya kalkar.”',
          'Yazmak için okumak gerekir.',
          'Bahçeyi sulamak zordur.|Yazmak okumaktan kolaydır.|Kuyular hep doludur.',
          'Su, okuyarak kazanılan birikimdir.',
        ),
        (
          '“Başarı, düştüğün sayıdan bir fazla kalkmaktır.”',
          'Başarmak vazgeçmemektir.',
          'Düşen başaramaz.|Başarı şansa bağlıdır.|Koşmak yorucudur.',
          'Her düşüşten sonra kalkmak, vazgeçmemektir.',
        ),
        (
          '“Gerçek zenginlik, azla yetinebilmektir.”',
          'Tok gözlü olan zengindir.',
          'Çok parası olan mutludur.|Yoksulluk kötüdür.|Para biriktirilmelidir.',
          'Azla yetinen, tok gözlüdür.',
        ),
        (
          '“Sanatçı, herkesin baktığı yerde kimsenin görmediğini görür.”',
          'Sanatçı ayrıntıyı fark eder.',
          'Sanatçı yalnız yaşar.|Sanatçının gözü bozuktur.|Herkes sanatçıdır.',
          'Görülmeyeni görmek, farklı bakabilmektir.',
        ),
        (
          '“Birine ekmek verirsen bir gün doyar, ekmeği öğretirsen her gün.”',
          'Hazır vermek yerine öğretmeli.',
          'Ekmek her gün yenmez.|Ekmek yapmak zordur.|Az yemek yararlıdır.',
          'Öğrenen kişi, kendi işini görebilir.',
        ),
        (
          '“Eleştiri, aynaya benzer. Kusuru gösterir ama düzeltmez.”',
          'Düzeltmek kişinin elindedir.',
          'Eleştiri gereksizdir.|Aynalar yanıltır.|Kusursuz insan çoktur.',
          'Ayna gösterir, düzeltmek bize kalır.',
        ),
        (
          '“Zaman, en iyi öğretmendir, ama öğrencilerini bekletmez.”',
          'Fırsatlar vaktinde görülmeli.',
          'Öğretmenler sabırsızdır.|Zaman hep yavaş geçer.|Okula geç gidilmez.',
          'Zaman geçer, öğrenilecek şey kaçabilir.',
        ),
      ],
    ),
    wordList(
      't8-sentence-hard',
      _sentences,
      Difficulty.hard,
      prompt: 'Buna göre hangisi kesinlikle doğrudur?',
      hint: 'Bilgileri sıraya diz ya da küçük bir tablo çiz.',
      entries: const [
        (
          'Ali, Ece’den uzun. Can, Ali’den uzun.',
          'En kısa Ece’dir.',
          'En uzun Ali’dir.|Ece, Can’dan uzundur.|Can en kısadır.',
          'Sıralama: Can, Ali, Ece.',
        ),
        (
          'Üç kapı var. Mavi kapı ortada. Kırmızı kapı en solda değil. '
              'Üçüncü kapı yeşil.',
          'Yeşil kapı en soldadır.',
          'Kırmızı kapı ortadadır.|Mavi kapı en sağdadır.|Yeşil kapı en sağdadır.',
          'Orta mavi, kırmızı sağda kalır. Yeşil soldadır.',
        ),
        (
          'Mert ya cuma ya pazar gelir. Pazar günü yollar kapalı, kimse '
              'gelemez.',
          'Mert cuma günü gelir.',
          'Mert pazar günü gelir.|Mert hiç gelmez.|Yollar cuma kapalı.',
          'Pazar olamayacağına göre cuma gelir.',
        ),
        (
          'Bütün nöbetçiler kandil taşır. Ada kandil taşımıyor.',
          'Ada nöbetçi değildir.',
          'Ada nöbetçidir.|Kandiller bozuktur.|Ada kandil arıyor.',
          'Nöbetçi olsaydı kandil taşırdı.',
        ),
        (
          'Elif, Sude’den önce, Kerem’den sonra geldi.',
          'İlk gelen Kerem’dir.',
          'İlk gelen Elif’tir.|Son gelen Kerem’dir.|Sude, Elif’ten önce geldi.',
          'Sıralama: Kerem, Elif, Sude.',
        ),
        (
          'Sandıkların yalnızca biri dolu. A boş. B’nin boş olduğu biliniyor. '
              'Üçüncü sandık C.',
          'C sandığı doludur.',
          'A sandığı doludur.|Bütün sandıklar boştur.|C sandığı boştur.',
          'A ve B boşsa dolu olan C’dir.',
        ),
        (
          'Zeynep’in atı kahverengi değil. Atlar siyah, beyaz ya da '
              'kahverengi. Siyah at Can’ın.',
          'Zeynep’in atı beyazdır.',
          'Zeynep’in atı siyahtır.|Can’ın atı beyazdır.|Zeynep’in atı yoktur.',
          'Kahverengi ve siyah elenince beyaz kalır.',
        ),
      ],
    ),
    wordList(
      't8-text-easy',
      _texts,
      Difficulty.easy,
      prompt: 'Bu parçaya en uygun başlık hangisidir?',
      hint: 'Başlık, parçanın tamamını kapsamalı.',
      entries: const [
        (
          'Sabır, beklemek değildir yalnızca. Beklerken çalışmayı, umudu '
              'canlı tutmayı da ister.',
          'Sabrın Anlamı',
          'Bekleme Salonu|Umutsuz Günler|Çalışma Saatleri',
          'Parça sabrın ne olduğunu anlatıyor.',
        ),
        (
          'Harita okuyan insan yalnızca yolu değil, dünyayı da okur. Dağları, '
              'suları, komşularını tanır.',
          'Harita Okumanın Gücü',
          'Yüksek Dağlar|Kötü Komşular|Yol Yapımı',
          'Parça harita okumanın kazandırdıklarını anlatıyor.',
        ),
        (
          'Gürültü çoğaldıkça sessizliği unuttuk. Oysa düşünceler sessizlikte '
              'yeşerir.',
          'Sessizliğin Değeri',
          'Gürültülü Makineler|Yeşil Bahçeler|Unutkanlık',
          'Parça sessizliğin düşünceye katkısını anlatıyor.',
        ),
        (
          'Dede mesleğini torununa öğretti. Torun da öğrendiklerine yenisini '
              'ekledi.',
          'Kuşaktan Kuşağa Emek',
          'Yaşlılık Günleri|Oyuncak Dükkânı|Okul Yolu',
          'Meslek kuşaktan kuşağa geçiyor.',
        ),
        (
          'Bir ağaç dikersin, gölgesinde başkası oturur. İyilik de böyledir.',
          'Karşılıksız İyilik',
          'Ağaç Türleri|Yaz Sıcağı|Bahçe Mobilyası',
          'Ağaç, karşılık beklenmeyen iyiliği anlatıyor.',
        ),
        (
          'Ekrandaki haberlerin hepsine inanma. Kaynağını sor, başka yerde de '
              'ara.',
          'Haberi Sorgulamak',
          'Ekran Tamiri|Eğlenceli Haberler|Yeni Telefonlar',
          'Parça haberin doğruluğunu araştırmayı öneriyor.',
        ),
        (
          'Yıldızlara bakan insan hem çok küçük hem çok meraklı olduğunu '
              'anlar.',
          'Gökyüzü ve İnsan',
          'Kısa Boylular|Gece Bekçisi|Gözlükçü',
          'Parça, gökyüzünün insana düşündürdüklerini anlatıyor.',
        ),
      ],
    ),
    wordList(
      't8-text-medium',
      _texts,
      Difficulty.medium,
      prompt: 'Bu parçada asıl anlatılmak istenen nedir?',
      hint: 'Örnekler hangi düşünceyi destekliyor?',
      entries: const [
        (
          'Nehir kayayı gücüyle değil, akmaktan vazgeçmeyişiyle deler. İnsan '
              'da öyledir.',
          'Süreklilik sonuç getirir.',
          'Nehirler tehlikelidir.|Güçlü olan kazanır.|Kayalar çok serttir.',
          'Vazgeçmeden sürdürmek sonucu getirir.',
        ),
        (
          'Teknoloji işimizi kolaylaştırır. Ama düşünmeyi de ona bırakırsak '
              'kolaylık tembelliğe döner.',
          'Teknoloji ölçülü kullanılmalı.',
          'Teknoloji yasaklanmalı.|Düşünmek yorucudur.|Tembellik doğaldır.',
          'Yarar da tehlike de söyleniyor, ölçü öneriliyor.',
        ),
        (
          'Bir dili konuşan son kişi susunca, onunla birlikte masallar, '
              'türküler de susar.',
          'Dil, kültürün taşıyıcısıdır.',
          'Masallar çocuklar içindir.|Az konuşmak iyidir.|Türkü söylemek zordur.',
          'Dil gidince kültür de gidiyor.',
        ),
        (
          'Yanlış yapmaktan korkan öğrenci soru sormaz. Soru sormayan da '
              'yanlışını bulamaz.',
          'Yanlış, öğrenmenin parçasıdır.',
          'Soru sormak ayıptır.|Yanlış yapan cezalanır.|Korku başarı getirir.',
          'Yanlıştan korkmak öğrenmeyi engelliyor.',
        ),
        (
          'Eski evi yıkıp yenisini yaptılar. Ev güzeldi ama kimse çocukluğunu '
              'bulamadı içinde.',
          'Mekânlar anıları saklar.',
          'Yeni evler çirkindir.|Çocuklar ev sevmez.|İnşaat pahalı bir iştir.',
          'Ev yenilenince anılar kaybolmuş.',
        ),
        (
          'İki kişi aynı kitabı okur, biri yorulur, öteki yola çıkar.',
          'Okumanın etkisi kişiye bağlıdır.',
          'Kitaplar yorucudur.|Yolda kitap okunmaz.|Herkes aynı düşünür.',
          'Aynı kitap iki okurda farklı etki yapıyor.',
        ),
        (
          'Tarlayı dedemden aldım ama torunum adına ekiyorum. Toprağı ona sağlam vermeliyim.',
          'Doğa korunup devredilmelidir.',
          'Çocuklar doğayı sevmez.|Miras paylaşılmalıdır.|Doğa hepimizi korur.',
          'Emanet, korunup sahibine verilir.',
        ),
      ],
    ),
    wordList(
      't8-text-hard',
      _texts,
      Difficulty.hard,
      prompt: 'Boşluğa düşüncenin akışına göre hangisi gelmelidir?',
      hint: 'Boşluktan önceki ve sonraki cümleyi birlikte oku.',
      entries: const [
        (
          'Kitap okumak yolculuğa benzer. … Dönünce de aynı kişi olmazsınız.',
          'Sizi bilmediğiniz yerlere götürür.',
          'Bavul hazırlamak zordur.|Kitaplar raflarda durur.|Yollar bazen kapanır.',
          'Yolculuk benzetmesi sürüyor ve dönüşe bağlanıyor.',
        ),
        (
          'Herkes konuşmak istiyor. … Bu yüzden kimse kimseyi anlamıyor.',
          'Dinleyen ise neredeyse yok.',
          'Konuşmak güzel bir beceridir.|Ses telleri korunmalıdır.|Toplantılar erken başlıyor.',
          'Anlaşamamanın nedeni dinleyen olmaması.',
        ),
        (
          'Usta yıllarca aynı kapıyı oydu. … Sonunda ahşap, elinde dile '
              'geldi.',
          'Her gün biraz daha derine indi.',
          'Kapıyı hiç beğenmedi.|Ormana gitmeyi severdi.|Başka bir işe başladı.',
          'Sabırla süren emek sonuca bağlanıyor.',
        ),
        (
          'Kuraklık yalnızca çiftçiyi ilgilendirmez. … Sofradaki ekmek de '
              'azalır.',
          'Tarla kurursa kent de aç kalır.',
          'Çiftçiler erken kalkar.|Yağmur romantik bir şeydir.|Kentler hızla büyüyor.',
          'Kuraklığın herkesi etkilediği anlatılıyor.',
        ),
        (
          'Şiir çevrilirken bir şeyler eksilir. … Çevirmenin işi bu yüzden '
              'zordur.',
          'Her dilin sesi başkadır.',
          'Şiirler kısa yazılır.|Çevirmenler çok gezer.|Kitapçılar erken açılır.',
          'Her dilin sesi ayrı olduğu için bir şeyler eksiliyor.',
        ),
        (
          'Merak, bilimin ilk kıvılcımıdır. … Sormayan insan bulamaz da.',
          'Her buluş bir soruyla başlar.',
          'Bilim insanları gözlük takar.|Kıvılcım yangın çıkarır.|Laboratuvarlar soğuk olur.',
          'Merak, soru ve buluş birbirine bağlanıyor.',
        ),
        (
          'Köy odası yalnızca bir oda değildi. … Kararlar da orada alınırdı.',
          'Haberler de orada paylaşılırdı.',
          'Duvarları beyaza boyanmıştı.|Köyün yolu çamurluydu.|Odalar kışın soğuk olur.',
          '“De” sözü, önce başka işlerin sayıldığını gösteriyor.',
        ),
      ],
    ),
  ],
  riddle: riddles(const [
    (
      'Ne kadar derine inersen o kadar çok bulursun. Sözün içinde '
          'saklanırım.',
      'anlam',
      'kuyu|maden|ses',
      'Sözün derininde anlam '
          'vardır.',
    ),
    (
      'Sorulunca doğarım, bulununca ölürüm.',
      'merak',
      'cevap|uyku|yarış',
      'Cevap bulununca merak biter.',
    ),
    (
      'Işığım yok ama yol gösteririm. Yaşayanda olur, satılmam.',
      'tecrübe',
      'fener|harita|para',
      'Tecrübe yaşayarak kazanılır.',
    ),
    (
      'Herkes bana bakar, kimse beni göremez. Geleceği içimde saklarım.',
      'umut',
      'saat|gökyüzü|perde',
      'Umut gelecekle ilgilidir, gözle '
          'görülmez.',
    ),
    (
      'İçine her şey sığar, ağırlığı olmaz. Unutunca hafiflerim.',
      'hafıza',
      'çanta|sandık|balon',
      'Anılar hafızada durur.',
    ),
    (
      'Yazarın aklında doğar, okurun aklında büyürüm.',
      'düşünce',
      'kalem|kâğıt|çocuk',
      'Düşünce okundukça gelişir.',
    ),
  ]),
);

const _words = 'Sözcükte anlam ve söz sanatları';
const _sentences = 'Cümlede anlam ve mantık';
const _texts = 'Parçada anlam';
