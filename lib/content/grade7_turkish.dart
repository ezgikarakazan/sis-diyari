import '../domain/question.dart';
import 'pickers.dart';

/// Turkish castles of year seven. Every question is a draft waiting for
/// teacher approval.
final eloquenceCastle = Castle(
  id: 'turkish7-eloquence-square',
  grade: 7,
  map: 'words',
  name: 'Kelam Meydanı',
  region: 'Sözvadi',
  unit: 'Hayat Boyu Gelişim ve Türk Sanatı',
  before:
      'Meydanın hatipleri söze başlıyor ama sonunu getiremiyor Komutanım. '
      'Sis, sözün süsünü çalmış!',
  after: 'Hatipler yine kürsüde Komutanım! Sözleri pırıl pırıl.',
  templates: [
    wordList(
      't7-saying-easy',
      _sayings,
      Difficulty.easy,
      prompt: 'Bu durum hangi deyimle anlatılır?',
      hint: 'Cümledeki davranışı ya da duyguyu bir deyimle özetle.',
      note: answerNote,
      entries: const [
        (
          'Vezir, haksızlığı gördüğü hâlde ses çıkarmadı.',
          'göz yummak',
          'göz boyamak|göze almak|gözden çıkarmak',
          'Görmezden gelmek “göz yummak”tır.',
        ),
        (
          'Tüccar, süslü sözlerle malının kusurunu gizledi.',
          'göz boyamak',
          'göz yummak|göz atmak|gözü tok olmak',
          'Aldatıcı gösterişle kandırmak “göz boyamak”tır.',
        ),
        (
          'Kâşif, tehlikeyi bilerek yola çıktı.',
          'göze almak',
          'gözden kaçırmak|göz boyamak|gözü açılmak',
          'Bir riski bilerek kabul etmek “göze almak”tır.',
        ),
        (
          'Hattat, küçük bir hatayı fark etmedi.',
          'gözden kaçırmak',
          'göze almak|göz dikmek|gözüne girmek',
          'Fark etmemek “gözden kaçırmak”tır.',
        ),
        (
          'Usta, işin bütün inceliklerini öğrenmişti.',
          'püf noktasını bilmek',
          'işi savsaklamak|iş işten geçmek|işi düşmek',
          'Bir işin inceliği onun “püf noktası”dır.',
        ),
        (
          'İki komşu, aralarındaki küslüğü bitirip barıştı.',
          'buzları eritmek',
          'buz kesmek|buz üstüne yazmak|soğuk almak',
          'Soğukluğu gidermek “buzları eritmek”tir.',
        ),
        (
          'Çırak, söylenen işi yapmamak için sürekli bahane buldu.',
          'ipe un sermek',
          'ipin ucunu kaçırmak|ip atlamak|ipi göğüslemek',
          'Bahanelerle işten kaçmak “ipe un sermek”tir.',
        ),
      ],
    ),
    wordList(
      't7-saying-medium',
      _sayings,
      Difficulty.medium,
      prompt: 'Bu olay hangi atasözüyle özetlenir?',
      hint: 'Olayın sonunda çıkarılacak dersi düşün.',
      note: answerNote,
      entries: const [
        (
          'Köylüler birlik olunca koca kayayı yoldan çekti.',
          'Birlikten kuvvet doğar',
          'Ateş düştüğü yeri yakar|Su testisi su yolunda kırılır|Ne ekersen onu biçersin',
          'Birlikte olan güçlenir.',
        ),
        (
          'Yıllarca herkese yardım eden Ada, darda kalınca bütün köy koştu.',
          'Ne ekersen onu biçersin',
          'Mum dibine ışık vermez|Birlikten kuvvet doğar|Her kuşun eti yenmez',
          'İyilik eden iyilik bulur.',
        ),
        (
          'Kasabanın terzisi, kendi yırtık ceketini hiç dikmedi.',
          'Terzi kendi söküğünü dikemez',
          'Ne ekersen onu biçersin|Ateş düştüğü yeri yakar|Demir tavında dövülür',
          'İnsan bazen başkasına yaptığını kendine yapamaz.',
        ),
        (
          'Fırsat geldiğinde hemen karar verdi. Bir gün geç kalsa kervan '
              'gidecekti.',
          'Demir tavında dövülür',
          'Mum dibine ışık vermez|Birlikten kuvvet doğar|Terzi kendi söküğünü dikemez',
          'Her iş zamanında yapılmalıdır.',
        ),
        (
          'Selden herkes söz etti ama asıl acıyı evi yıkılan aile çekti.',
          'Ateş düştüğü yeri yakar',
          'Demir tavında dövülür|Ne ekersen onu biçersin|Birlikten kuvvet doğar',
          'Acıyı en çok, başına gelen duyar.',
        ),
        (
          'Bütün köyün derdine çare bulan bilge, kendi oğluna söz '
              'geçiremedi.',
          'Mum dibine ışık vermez',
          'Demir tavında dövülür|Ateş düştüğü yeri yakar|Birlikten kuvvet doğar',
          'Kişi, bazen en yakınlarına yararlı olamaz.',
        ),
        (
          'Komşu tarlaya her gün emek verdi, orası yeşerdi. Bizimki ot içinde kaldı.',
          'Bakarsan bağ, bakmazsan dağ olur',
          'Ateş düştüğü yeri yakar|Mum dibine ışık vermez|Her kuşun eti yenmez',
          'Emek verilen şey güzelleşir.',
        ),
      ],
    ),
    wordList(
      't7-saying-hard',
      _sayings,
      Difficulty.hard,
      prompt: 'Buna anlamca en yakın atasözü hangisidir?',
      hint: 'İki atasözünün verdiği öğüt aynı olmalı.',
      note: pairNote,
      entries: const [
        (
          '“Damlaya damlaya göl olur.”',
          'Azı bilmeyen çoğu bulamaz',
          'Dost acı söyler|Dereyi görmeden paça sıvanmaz|Körle yatan şaşı kalkar',
          'İkisi de azın birikerek çoğaldığını anlatır.',
        ),
        (
          '“Üzüm üzüme baka baka kararır.”',
          'Körle yatan şaşı kalkar',
          'Damlaya damlaya göl olur|Dost acı söyler|Keskin sirke küpüne zarar',
          'İkisi de insanın çevresinden etkilendiğini anlatır.',
        ),
        (
          '“Öfkeyle kalkan zararla oturur.”',
          'Keskin sirke küpüne zarar',
          'Dost acı söyler|Damlaya damlaya göl olur|Ağaç yaşken eğilir',
          'İkisi de öfkenin sahibine zarar verdiğini anlatır.',
        ),
        (
          '“Bir elin nesi var, iki elin sesi var.”',
          'Yalnız taş duvar olmaz',
          'Keskin sirke küpüne zarar|Dost acı söyler|Körle yatan şaşı kalkar',
          'İkisi de birlik olmayı öğütler.',
        ),
        (
          '“Acele işe şeytan karışır.”',
          'Sabreden derviş muradına ermiş',
          'Yalnız taş duvar olmaz|Dost acı söyler|Körle yatan şaşı kalkar',
          'İkisi de sabırlı davranmayı öğütler.',
        ),
        (
          '“Rüzgâr eken fırtına biçer.”',
          'Ne ekersen onu biçersin',
          'Yalnız taş duvar olmaz|Dost acı söyler|Ağaç yaşken eğilir',
          'İkisi de insanın yaptığının karşılığını bulduğunu anlatır.',
        ),
        (
          '“Son pişmanlık fayda etmez.”',
          'Geçti Bor’un pazarı',
          'Dost acı söyler|Yalnız taş duvar olmaz|Ağaç yaşken eğilir',
          'İkisi de iş işten geçtikten sonra yapılacak bir şey '
              'kalmadığını anlatır.',
        ),
      ],
    ),
    wordList(
      't7-art-easy',
      _arts,
      Difficulty.easy,
      prompt: 'Bu cümlede hangi söz sanatı vardır?',
      hint:
          '“Gibi” var mı, bir varlık insan gibi mi davranıyor, abartma mı '
          'var, karşıt sözler mi?',
      entries: const [
        (
          'Ebru teknesinde renkler birbirleriyle dans ediyordu.',
          'Kişileştirme',
          'Benzetme|Abartma|Karşıtlık',
          'Dans etmek insana özgüdür.',
        ),
        (
          'Hattatın kalemi, su gibi akıp gidiyordu.',
          'Benzetme',
          'Kişileştirme|Abartma|Karşıtlık',
          'Kalem “gibi” ile suya '
              'benzetilmiş.',
        ),
        (
          'Bu kitabı bin kere okudum, yine doyamadım.',
          'Abartma',
          'Benzetme|Kişileştirme|Karşıtlık',
          '“Bin kere” sözü çokluğu '
              'büyütüyor.',
        ),
        (
          'Karanlığın ortasında küçücük bir aydınlık doğdu.',
          'Karşıtlık',
          'Benzetme|Abartma|Kişileştirme',
          'Karanlık ile aydınlık '
              'karşıttır.',
        ),
        (
          'Eski çeşme, gelene geçene derdini döküyordu.',
          'Kişileştirme',
          'Karşıtlık|Benzetme|Abartma',
          'Dert dökmek insana özgüdür.',
        ),
        (
          'Kubbe, gökyüzüne açılmış bir avuç gibiydi.',
          'Benzetme',
          'Abartma|Karşıtlık|Kişileştirme',
          'Kubbe avuca benzetilmiş.',
        ),
        (
          'Özlemden gözyaşım sel oldu, köyü bastı.',
          'Abartma',
          'Karşıtlık|Benzetme|Kişileştirme',
          'Gözyaşının köyü basması '
              'olanaksızdır.',
        ),
      ],
    ),
    wordList(
      't7-art-medium',
      _arts,
      Difficulty.medium,
      prompt: 'Hangi cümlede kişileştirme vardır?',
      hint: 'İnsan olmayan bir varlığın insan gibi davrandığı cümleyi bul.',
      entries: const [
        (
          'Bir çini ustası dört cümle kurmuş.',
          'Lale, duvarda boyun büktü.',
          'Çini fırında pişer.|Mavi, gök gibiydi.|Lale kırmızı boyandı.',
          'Boyun bükmek, üzülen insanın davranışıdır.',
        ),
        (
          'Bir neyzen dört cümle yazmış.',
          'Ney, gurbeti anlattı.',
          'Ney kamıştan yapılır.|Sesi bal gibiydi.|Salon çok kalabalıktı.',
          'Anlatmak insana özgüdür.',
        ),
        (
          'Bir gezgin dört cümle not etmiş.',
          'Dağlar yolumuza kızdı.',
          'Dağlar karla kaplıydı.|Yol yılan gibiydi.|Kervan sabah yürüdü.',
          'Kızmak insana özgüdür.',
        ),
        (
          'Bir balıkçı dört cümle söylemiş.',
          'Deniz bugün huysuzdu.',
          'Deniz çok derindi.|Balık ayna gibiydi.|Ağlar boş çıktı.',
          'Huysuzluk insana özgü bir özelliktir.',
        ),
        (
          'Bir bahçıvan dört cümle kurmuş.',
          'Gül, bülbüle naz yaptı.',
          'Gül mayısta açar.|Bülbül dala kondu.|Dal ip gibi inceydi.',
          'Naz yapmak insana özgüdür.',
        ),
        (
          'Bir bekçi dört cümle yazmış.',
          'Gece, sırlarını sakladı.',
          'Gece saat on ikiydi.|Gök kömür gibiydi.|Kapı kilitliydi.',
          'Sır saklamak insana özgüdür.',
        ),
        (
          'Bir okur dört cümle not etmiş.',
          'Kitap beni yanına çağırdı.',
          'Kitap rafta duruyordu.|Kitap tuğla gibiydi.|Kitap iki ciltti.',
          'Çağırmak insana özgüdür.',
        ),
      ],
    ),
    wordList(
      't7-art-hard',
      _arts,
      Difficulty.hard,
      prompt: 'Benzetmede “kendisine benzetilen” hangisidir?',
      hint: 'Benzetmede özelliği daha güçlü olan, kendisine benzetilendir.',
      entries: const [
        (
          'Çocuk, tüy gibi hafifti.',
          'tüy',
          'çocuk|hafif|gibi',
          'Benzeyen çocuk, kendisine benzetilen tüy.',
        ),
        (
          'Ustanın elleri çınar kökü gibi sağlamdı.',
          'çınar kökü',
          'usta|eller|sağlam',
          'Eller, çınar köküne benzetilmiş.',
        ),
        (
          'Kilimdeki motifler bahar bahçesi gibi renkliydi.',
          'bahar bahçesi',
          'motifler|kilim|renkli',
          'Motifler bahar bahçesine benzetilmiş.',
        ),
        (
          'Minare, göğe uzanan bir kalem gibi inceydi.',
          'kalem',
          'minare|gök|ince',
          'Minare kaleme benzetilmiş.',
        ),
        (
          'Sesi kadife gibi yumuşaktı.',
          'kadife',
          'ses|yumuşak|gibi',
          'Ses kadifeye benzetilmiş.',
        ),
        (
          'Kütüphane arı kovanı gibi hareketliydi.',
          'arı kovanı',
          'kütüphane|hareketli|gibi',
          'Kütüphane arı kovanına '
              'benzetilmiş.',
        ),
        (
          'Sözleri ok gibi hedefini buldu.',
          'ok',
          'sözler|hedef|gibi',
          'Sözler oka benzetilmiş.',
        ),
      ],
    ),
    wordList(
      't7-write-easy',
      _writing,
      Difficulty.easy,
      prompt: 'Hangisi doğru yazılmıştır?',
      hint: 'Bitişik mi, ayrı mı? Sözlükteki hâlini düşün.',
      entries: const [
        (
          'Kâtip, deftere bir sözcük yazacak.',
          'herhangi',
          'her hangi|herhangı|her-hangi',
          '“Herhangi” bitişik yazılır.',
        ),
        (
          'Kâtip, listeye bir sözcük ekleyecek.',
          'pek çok',
          'pekçok|pek-çok|pekçog',
          '“Pek çok” ayrı yazılır.',
        ),
        (
          'Kâtip, tabelayı düzeltecek.',
          'ya da',
          'yada|yâda|ya-da',
          '“Ya da” ayrı yazılır.',
        ),
        (
          'Kâtip, notunu temize çekecek.',
          'birkaç',
          'bir kaç|birkaç’|bir-kaç',
          '“Birkaç” bitişik yazılır.',
        ),
        (
          'Kâtip, mektuba bir sözcük yazacak.',
          'hiç kimse',
          'hiçkimse|hiç-kimse|hiçkimsa',
          '“Hiç kimse” ayrı yazılır.',
        ),
        (
          'Kâtip, duyuruya bir sözcük ekleyecek.',
          'başıboş',
          'başı boş|başı-boş|baş ıboş',
          '“Başıboş” bitişik yazılır.',
        ),
        (
          'Kâtip, rapora bir sözcük yazacak.',
          'egzersiz',
          'egsersiz|ekzersiz|egzersis',
          'Doğru yazılışı “egzersiz”.',
        ),
      ],
    ),
    wordList(
      't7-write-medium',
      _writing,
      Difficulty.medium,
      prompt: 'Ayraçla gösterilen yere hangi işaret gelmelidir?',
      hint: 'Ara söz mü var, sıralı cümle mi, aktarılan bir söz mü?',
      entries: const [
        (
          'Sabah erkenden kalktı ( ) atını hazırladı, yola çıktı.',
          'Virgül',
          'Noktalı virgül|İki nokta|Nokta',
          'Sıralı cümleler virgülle '
              'ayrılır.',
        ),
        (
          'Sepette elma, armut ( ) sandıkta havuç, turp vardı.',
          'Noktalı virgül',
          'İki nokta|Soru işareti|Üç nokta',
          'Kendi içinde virgül olan bölümler noktalı virgülle ayrılır.',
        ),
        (
          'Mimar Sinan (1490 ( ) 1588) birçok köprü yaptı.',
          'Kısa çizgi',
          'Virgül|Nokta|Eğik çizgi',
          'İki tarih arasına kısa çizgi konur.',
        ),
        (
          'Usta “Aceleye gelmez bu iş. ( ) dedi.',
          'Kapanan tırnak',
          'Ünlem işareti|Üç nokta|İki nokta',
          'Aktarılan sözün sonunda '
              'tırnak kapanır.',
        ),
        (
          'Kapıyı açan kimdi biliyor musun ( )',
          'Soru işareti',
          'Nokta|Virgül|Ünlem işareti',
          'Cümle karşıdakine soru soruyor.',
        ),
        (
          'Ah ( ) keşke ben de orada olsaydım!',
          'Virgül',
          'Nokta|İki nokta|Noktalı virgül',
          'Ünlemden sonra cümle '
              'sürüyorsa virgül konabilir.',
        ),
        (
          'Üç şeyi severim ( ) okumak, yürümek ve susmak.',
          'İki nokta',
          'Virgül|Soru işareti|Ünlem işareti',
          'Sayılacak örneklerden önce '
              'iki nokta konur.',
        ),
      ],
    ),
    wordList(
      't7-write-hard',
      _writing,
      Difficulty.hard,
      prompt: 'Hangi cümlede yazım yanlışı yoktur?',
      hint: 'de, ki ve mi eklerine, özel adlara ve sayılara dikkat et.',
      entries: const [
        (
          'Kâtip, dört cümleden doğru olanı arıyor.',
          'Bunu sen de biliyorsun.',
          'Bunu sende biliyorsun.|Bunu sen te bilirsin.|Bunu sen’de bilirsin.',
          '“Dahi” anlamındaki de ayrı yazılır.',
        ),
        (
          'Kâtip, dört cümleyi karşılaştırıyor.',
          'Akşamki oyun güzeldi.',
          'Akşam ki oyun güzeldi.|Akşam’ki oyun güzeldi.|Akşamkı oyun güzeldi.',
          'Zaman bildiren -ki bitişik yazılır.',
        ),
        (
          'Kâtip, adresleri denetliyor.',
          'Konya’dan geldiler.',
          'Konyadan geldiler.|konya’dan geldiler.|Konya dan geldiler.',
          'Özel ada gelen ek kesmeyle ayrılır.',
        ),
        (
          'Kâtip, soru cümlelerini denetliyor.',
          'Bizi gördün mü?',
          'Bizi gördünmü?|Bizi gördün mu?|Bizi gördün’mü?',
          'Soru eki ayrı yazılır ve ünlü uyumuna girer.',
        ),
        (
          'Kâtip, teşekkür yazısını denetliyor.',
          'Türkçeyi çok severim.',
          'Türkçe’yi çok severim.|türkçeyi çok severim.|Türkçe yi severim.',
          'Dil adlarına gelen ekler kesmeyle ayrılmaz.',
        ),
        (
          'Kâtip, sıra numaralarını denetliyor.',
          '3. kapıdan girdik.',
          '3.cü kapıdan girdik.|3 üncü kapıdan girdik.|3’cü kapıdan girdik.',
          'Sıra sayısı “3.” ya da “3’üncü” yazılır.',
        ),
        (
          'Kâtip, notları denetliyor.',
          'Öyle ki kimse duymadı.',
          'Öyleki kimse duymadı.|Öyle’ki kimse duymadı.|Öyle kı kimse duymadı.',
          'Bağlaç olan ki ayrı yazılır.',
        ),
      ],
    ),
  ],
  riddle: riddles(const [
    (
      'Suyun üstüne resim yaparım, kâğıt onu alır götürür.',
      'ebru',
      'hat|çini|minyatür',
      'Ebru, su üstünde yapılır ve kâğıda alınır.',
    ),
    (
      'Kamıştım, delindim. Şimdi nefesle konuşurum.',
      'ney',
      'davul|kalem|bağlama',
      'Ney kamıştan yapılır, üflenerek çalınır.',
    ),
    (
      'Düğüm düğüm büyürüm, ayak altında yaşlanırım.',
      'halı',
      'ağ|sepet|merdiven',
      'Halı düğümlerle dokunur, yere serilir.',
    ),
    (
      'Ateşten geçerim, mavim solmaz. Duvarları süslerim.',
      'çini',
      'cam|boya|kilim',
      'Çini fırında pişer, duvarları süsler.',
    ),
    (
      'Yaşım arttıkça değerim artar. Tozumu alırsan konuşurum.',
      'eski kitap',
      'ağaç|yeni saat|mendil',
      'Eski kitaplar yıllandıkça '
          'değerlenir.',
    ),
    (
      'Beni kaybeden arar, bulan susar. Boşa harcayan pişman olur.',
      'zaman',
      'anahtar|altın|yol',
      'Boşa geçen zaman geri gelmez.',
    ),
  ]),
);

const _sayings = 'Deyimler ve atasözleri';
const _arts = 'Söz sanatları';
const _writing = 'Yazım ve noktalama';

final tenseCastle = Castle(
  id: 'turkish7-tense-garden',
  grade: 7,
  map: 'feelings',
  name: 'Zaman Bahçesi',
  region: 'Sözvadi',
  unit: 'İletişim, Okuma Kültürü, Hak ve Sorumluluklar',
  before:
      'Bahçede dün ile yarın birbirine karıştı Komutanım. Kimse olanı, '
      'olacaktan ayıramıyor!',
  after: 'Zaman yeniden akıyor Komutanım! Herkes yarını konuşuyor.',
  templates: [
    wordList(
      't7-verb-easy',
      _verbs,
      Difficulty.easy,
      prompt: 'Eylem ne zaman yapılıyor?',
      hint: 'Eylemin ekine bak: -dı, -mış, -yor, -ecek, -r.',
      entries: const [
        (
          '“Bahçıvan gülleri suladı.”',
          'geçmiş zamanda',
          'şimdiki zamanda|gelecek zamanda|geniş zamanda',
          '-dı eki geçmiş zamanı bildirir.',
        ),
        (
          '“Çocuklar şu an ağaç dikiyor.”',
          'şimdiki zamanda',
          'geçmiş zamanda|gelecek zamanda|geniş zamanda',
          '-yor eki şimdiki zamanı bildirir.',
        ),
        (
          '“Kervan yarın yola çıkacak.”',
          'gelecek zamanda',
          'geniş zamanda|şimdiki zamanda|geçmiş zamanda',
          '-acak eki gelecek zamanı bildirir.',
        ),
        (
          '“Leylekler her bahar döner.”',
          'geniş zamanda',
          'gelecek zamanda|geçmiş zamanda|şimdiki zamanda',
          '-er eki her zaman yapılanı bildirir.',
        ),
        (
          '“Gece kar yağmış.”',
          'geçmiş zamanda',
          'geniş zamanda|gelecek zamanda|şimdiki zamanda',
          '-mış eki sonradan öğrenilen geçmişi bildirir.',
        ),
        (
          '“Bekçi kapıyı kilitliyor.”',
          'şimdiki zamanda',
          'gelecek zamanda|geniş zamanda|geçmiş zamanda',
          '-yor eki şimdiki zamanı bildirir.',
        ),
        (
          '“Şenlikte ben konuşacağım.”',
          'gelecek zamanda',
          'geçmiş zamanda|geniş zamanda|şimdiki zamanda',
          '-acak eki gelecek zamanı bildirir.',
        ),
      ],
    ),
    wordList(
      't7-verb-medium',
      _verbs,
      Difficulty.medium,
      prompt: 'Eylemin anlamını etkileyen zarf hangisidir?',
      hint: 'Eyleme “Nasıl?”, “Ne zaman?”, “Ne kadar?” diye sor.',
      entries: const [
        (
          '“Küçük çocuk sessizce yürüdü.”',
          'sessizce',
          'küçük|çocuk|yürüdü',
          'Nasıl yürüdü? Sessizce.',
        ),
        (
          '“Yorgun kervan akşam geldi.”',
          'akşam',
          'yorgun|kervan|geldi',
          'Ne zaman geldi? Akşam.',
        ),
        (
          '“Yaşlı usta çok çalıştı.”',
          'çok',
          'yaşlı|usta|çalıştı',
          'Ne kadar çalıştı? Çok.',
        ),
        (
          '“Haberci atını hızlı sürdü.”',
          'hızlı',
          'haberci|atını|sürdü',
          'Nasıl sürdü? Hızlı.',
        ),
        (
          '“Beyaz güvercin yukarı uçtu.”',
          'yukarı',
          'beyaz|güvercin|uçtu',
          'Nereye doğru uçtu? Yukarı.',
        ),
        (
          '“Yeni öğrenci dün konuştu.”',
          'dün',
          'yeni|öğrenci|konuştu',
          'Ne zaman konuştu? Dün.',
        ),
        (
          '“Uzun yol yavaşça bitti.”',
          'yavaşça',
          'uzun|yol|bitti',
          'Nasıl bitti? Yavaşça.',
        ),
      ],
    ),
    wordList(
      't7-verb-hard',
      _verbs,
      Difficulty.hard,
      prompt: 'Bu cümledeki eylem ne bildirir?',
      hint: 'Zorunluluk mu, koşul mu, dilek mi, buyruk mu?',
      entries: const [
        (
          '“Kapıyı akşam olmadan kapatmalıyız.”',
          'gereklilik',
          'koşul|istek|emir',
          '-malı eki gereklilik bildirir.',
        ),
        (
          '“Yağmur dinse yola çıkarız.”',
          'koşul',
          'gereklilik|emir|istek',
          '-se eki koşul bildirir.',
        ),
        (
          '“Haydi, birlikte şarkı söyleyelim.”',
          'istek',
          'emir|koşul|gereklilik',
          '-elim eki istek bildirir.',
        ),
        (
          '“Hemen yerine otur!”',
          'emir',
          'istek|gereklilik|koşul',
          'Eylem ek almadan buyruk bildiriyor.',
        ),
        (
          '“Herkes hakkını bilmeli.”',
          'gereklilik',
          'istek|koşul|emir',
          '-meli eki gereklilik bildirir.',
        ),
        (
          '“Bu akşam size bir masal anlatayım.”',
          'istek',
          'koşul|emir|gereklilik',
          '-ayım eki istek bildirir.',
        ),
        (
          '“Çantanı al, sırada bekle.”',
          'emir',
          'koşul|gereklilik|istek',
          'İki eylem de buyruk bildiriyor.',
        ),
      ],
    ),
    wordList(
      't7-sentence-easy',
      _sentences,
      Difficulty.easy,
      prompt: 'Boşluğa hangi bağlantı sözü uygundur?',
      hint:
          'İki bölüm arasında karşıtlık mı, neden mi, sonuç mu, özet mi '
          'var?',
      entries: const [
        (
          'Okumayı çok seviyor. … her ay iki kitap bitiriyor.',
          'Bu yüzden',
          'Buna karşın|Oysa|Yoksa',
          'İkinci cümle birincinin '
              'sonucu.',
        ),
        (
          'Hava çok soğuktu. … pazar yeri doluydu.',
          'Buna karşın',
          'Bu yüzden|Çünkü|Örneğin',
          'Beklenenin tersi olmuş.',
        ),
        (
          'Acele et, … kervanı kaçırırız.',
          'yoksa',
          'örneğin|buna karşın|kısacası',
          '“Yoksa” olumsuz sonucu '
              'bildirir.',
        ),
        (
          'Tiyatroyu, müziği, resmi sever. … sanatın her dalına ilgilidir.',
          'Kısacası',
          'Oysa|Çünkü|Yoksa',
          '“Kısacası” özet yapar.',
        ),
        (
          'Bu kitabı seçtim, … dili çok sade.',
          'çünkü',
          'yoksa|oysa|kısacası',
          '“Çünkü” nedeni açıklar.',
        ),
        (
          'Herkes onu suçladı. … doğruyu söylüyordu.',
          'Oysa',
          'Örneğin|Bu yüzden|Kısacası',
          '“Oysa” karşıt durumu bildirir.',
        ),
        (
          'Eski sanatlar unutulmasın. … ebru, hat ve çini yaşatılmalı.',
          'Örneğin',
          'Yoksa|Oysa|Buna karşın',
          'İkinci cümle örnek '
              'veriyor.',
        ),
      ],
    ),
    wordList(
      't7-sentence-medium',
      _sentences,
      Difficulty.medium,
      prompt: 'Bu cümlede örtük olarak ne anlatılıyor?',
      hint: 'Söylenmeyen ama sözlerden anlaşılan bilgiyi bul.',
      entries: const [
        (
          '“Toplantıya bu kez vaktinde geldi.”',
          'Önceleri geç kalıyormuş.',
          'Toplantı iptal olmuş.|Toplantı çok uzunmuş.|İlk kez gelmiş.',
          '“Bu kez” sözü öncekilerden farkı gösterir.',
        ),
        (
          '“Artık kütüphane pazar günleri de açık.”',
          'Eskiden pazar kapalıymış.',
          'Kütüphane taşınmış.|Pazar günü boşmuş.|Kitaplar yenilenmiş.',
          '“Artık” sözü değişikliği bildirir.',
        ),
        (
          '“Resmi görünce o bile gülümsedi.”',
          'Kolay gülümsemeyen biridir.',
          'Resmi o yapmıştır.|Resim komik değildir.|Resmi görmemiştir.',
          '“Bile” sözü, ondan beklenmediğini anlatır.',
        ),
        (
          '“Nihayet köyümüze de doktor geldi.”',
          'Uzun süredir bekleniyormuş.',
          'Köyde herkes hasta.|Doktor köyde doğmuş.|Doktor hemen gitmiş.',
          '“Nihayet” sözü beklendiğini gösterir.',
        ),
        (
          '“Keşke seni dinleseydim.”',
          'Dinlemediğine pişman.',
          'Onu dinlemiş.|Onu tanımıyor.|Sözleri duymamış.',
          '“Keşke” sözü pişmanlık bildirir.',
        ),
        (
          '“Ödevini ancak akşam bitirebildi.”',
          'Bitirmesi zaman almış.',
          'Ödevi çok kolaymış.|Ödevi unutmuş.|Ödevini vermemiş.',
          '“Ancak” sözü güçlükle bitirdiğini anlatır.',
        ),
        (
          '“Kervan sensiz gitmez.”',
          'O kişi kervan için önemli.',
          'Kervan yola çıkmış.|O kişi gelmeyecek.|Kervan durmuş.',
          'Kervanın onu beklemesi önemini gösterir.',
        ),
      ],
    ),
    wordList(
      't7-sentence-hard',
      _sentences,
      Difficulty.hard,
      prompt: 'Konuşan kişi hangi ikna yolunu kullanıyor?',
      hint:
          'Uzmana mı, sayıya mı, duyguya mı, kendi yaşadığına mı '
          'dayanıyor?',
      entries: const [
        (
          '“Hekimler günde sekiz saat uyumayı öneriyor. Sen de öyle yap.”',
          'uzman görüşü',
          'sayısal veri|duygulara seslenme|kendi deneyimi',
          'Hekimlerin görüşüne dayanıyor.',
        ),
        (
          '“Geçen yıl 100 fidandan 95’i tuttu. Yine buraya dikelim.”',
          'sayısal veri',
          'kendi deneyimi|uzman görüşü|duygulara seslenme',
          'Yüzde 95’lik sonuca dayanıyor.',
        ),
        (
          '“Şu yavru kedinin gözlerine bak. Onu burada bırakabilir misin?”',
          'duygulara seslenme',
          'uzman görüşü|kendi deneyimi|sayısal veri',
          'Karşısındakinin acıma duygusuna sesleniyor.',
        ),
        (
          '“Ben de korkuyordum, bir kez denedim, geçti. Sen de dene.”',
          'kendi deneyimi',
          'sayısal veri|uzman görüşü|duygulara seslenme',
          'Kendi başından geçeni anlatıyor.',
        ),
        (
          '“Mimarlara göre bu köprü taş olursa daha uzun dayanır.”',
          'uzman görüşü',
          'duygulara seslenme|sayısal veri|kendi deneyimi',
          'Mimarların görüşüne dayanıyor.',
        ),
        (
          '“On okuldan yedisi bu yöntemi seçti.”',
          'sayısal veri',
          'uzman görüşü|duygulara seslenme|kendi deneyimi',
          'On okuldan yedisi, bir sayısal veridir.',
        ),
        (
          '“Bu bayrak için can verenleri düşün, sonra karar ver.”',
          'duygulara seslenme',
          'sayısal veri|kendi deneyimi|uzman görüşü',
          'Vatan sevgisine sesleniyor.',
        ),
      ],
    ),
    wordList(
      't7-text-easy',
      _texts,
      Difficulty.easy,
      prompt: 'Bu metnin anahtar kelimesi hangisidir?',
      hint: 'Metinden çıkarınca anlatılacak bir şey kalmayan sözcüğü bul.',
      entries: const [
        (
          'Okuyan insan başka hayatlar yaşar. Okudukça hem dünyayı hem '
              'kendini tanır.',
          'okumak',
          'dünya|yolculuk|zaman',
          'Metin okumanın kazandırdıklarını anlatıyor.',
        ),
        (
          'Hak, sorumlulukla birlikte gelir. Hakkını isteyen, başkasının '
              'hakkını da korumalıdır.',
          'hak',
          'başkası|yasa|istek',
          'Her cümlede “hak” kavramı var.',
        ),
        (
          'Dostluk aceleye gelmez. Güvenle büyür, vefayla yaşar.',
          'dostluk',
          'acele|büyümek|yaşam',
          'Metin dostluğun nasıl oluştuğunu '
              'anlatıyor.',
        ),
        (
          'Hat sanatında harf yalnızca okunmaz, seyredilir. Hattat harfe can '
              'verir.',
          'hat sanatı',
          'seyirci|okul|kâğıt',
          'Metin hat sanatını anlatıyor.',
        ),
        (
          'Adalet terazisi dengede durmalı. Bir yanı ağır basarsa kimse '
              'güvende olmaz.',
          'adalet',
          'ağırlık|terazi|güven',
          'Terazi, adaleti anlatmak için kullanılmış.',
        ),
        (
          'Ekrandan okurken gözümüz çabuk yorulur. Dijital okumada ara vermek '
              'gerekir.',
          'dijital okuma',
          'göz sağlığı|ara verme|yorgunluk',
          'Metin, ekrandan okumayı anlatıyor.',
        ),
        (
          'Özgürlük, istediğini yapmak değildir. Başkasının özgürlüğünün '
              'başladığı yerde durmaktır.',
          'özgürlük',
          'başkası|istek|yer',
          'Metin özgürlüğün sınırını anlatıyor.',
        ),
      ],
    ),
    wordList(
      't7-text-medium',
      _texts,
      Difficulty.medium,
      prompt: 'Yazar düşüncesini hangi yolla geliştiriyor?',
      hint: 'Tanım mı, örnek mi, karşılaştırma mı, tanık gösterme mi?',
      entries: const [
        (
          'Ebru, yoğunlaştırılmış su üstünde boyalarla yapılan geleneksel bir '
              'sanattır.',
          'tanımlama',
          'karşılaştırma|örnekleme|tanık gösterme',
          '“Ebru nedir?” sorusuna '
              'yanıt veriyor.',
        ),
        (
          'Tiyatroda oyuncu seyirciyle göz gözedir. Sinemada ise araya perde '
              'girer.',
          'karşılaştırma',
          'tanımlama|tanık gösterme|örnekleme',
          'Tiyatro ile sinemanın '
              'farkı anlatılıyor.',
        ),
        (
          'Bazı hayvanlar kışı uyuyarak geçirir. Ayı, kirpi ve yarasa '
              'bunlardandır.',
          'örnekleme',
          'karşılaştırma|tanık gösterme|tanımlama',
          'Kış uykusuna yatan '
              'hayvanlar örnek verilmiş.',
        ),
        (
          'Okumanın önemini Prof. Dr. Ada Yılmaz şöyle anlatıyor: “Okuyan '
              'çocuk soru sormayı öğrenir.”',
          'tanık gösterme',
          'örnekleme|karşılaştırma|tanımlama',
          'Bir uzmanın sözü '
              'aktarılmış.',
        ),
        (
          'Demokrasi, halkın kendi kendini yönettiği yönetim biçimidir.',
          'tanımlama',
          'tanık gösterme|örnekleme|karşılaştırma',
          '“Demokrasi nedir?” sorusuna yanıt veriyor.',
        ),
        (
          'Mektup günler sonra ulaşırdı. Bugünün iletileri ise bir saniyede '
              'karşı tarafta.',
          'karşılaştırma',
          'örnekleme|tanımlama|tanık gösterme',
          'Mektup ile bugünün '
              'iletileri karşılaştırılmış.',
        ),
        (
          'Türk sanatı çok renklidir. Çini, minyatür, tezhip bunun güzel '
              'yansımalarıdır.',
          'örnekleme',
          'tanımlama|tanık gösterme|karşılaştırma',
          'Sanat dalları örnek '
              'olarak sayılmış.',
        ),
      ],
    ),
    wordList(
      't7-text-hard',
      _texts,
      Difficulty.hard,
      prompt: 'Bu metinden hangisi çıkarılamaz?',
      hint: 'Üç şıkkın dayanağını metinde bul. Dayanağı olmayan cevaptır.',
      entries: const [
        (
          'Kütüphane sabah dokuzda açılır. Öğrenciler ücretsiz üye olur, aynı '
              'anda üç kitap alabilir.',
          'Kitaplar bir ayda geri verilir.',
          'Öğrenciler para ödemez.|Sabah sekizde kapalıdır.|İki kitap da alınabilir.',
          'Metinde geri verme süresi yok.',
        ),
        (
          'Usta, çırağına önce süpürge verdi, bir yıl sonra çekiç. Çırak '
              'şikâyet etmedi.',
          'Çırak ustanın oğludur.',
          'Çırak sabırlıdır.|İşe temizlikle başlamış.|Çekici sonra almış.',
          'Akrabalıkla ilgili bilgi yok.',
        ),
        (
          'Ada nehrin iki yakasını da tanır. Kışın kuzeyde, yazın güneyde '
              'oturur.',
          'Ada nehirden korkar.',
          'Ada iki ayrı yerde yaşar.|Yazın güneydedir.|Nehrin çevresini bilir.',
          'Korkuyla ilgili bir söz yok.',
        ),
        (
          'Şenliğe beş köy katıldı. En kalabalık grup bizimkiydi, ama ödülü '
              'komşular aldı.',
          'Şenlik iki gün sürdü.',
          'Köyümüz ödül almadı.|Birden çok köy katıldı.|Bizim grup kalabalıktı.',
          'Metinde süreyle ilgili bilgi yok.',
        ),
        (
          'Eski köprü onarıldı. Artık arabalar değil, yalnızca yayalar '
              'geçiyor.',
          'Köprü tahtadan yapılmış.',
          'Köprü bozulmuştu.|Eskiden araba geçerdi.|Yayalar geçebilir.',
          'Köprünün neyden yapıldığı söylenmiyor.',
        ),
        (
          'Can bu hafta üç kitap okudu. Geçen hafta yalnızca bir kitap '
              'okuyabilmişti.',
          'Can roman okumayı sever.',
          'Can iki haftada dört kitap okudu.|Bu hafta daha çok okudu.|Geçen hafta da okudu.',
          'Kitapların türü söylenmiyor.',
        ),
        (
          'Çeşmenin üstünde 1742 yazıyor. Suyu bugün de akıyor, köylüler '
              'testilerini dolduruyor.',
          'Çeşmeyi bir vezir yaptırmış.',
          'Çeşme çok eskidir.|Çeşme hâlâ kullanılıyor.|Üstünde yazı vardır.',
          'Kimin yaptırdığı söylenmiyor.',
        ),
      ],
    ),
  ],
  riddle: riddles(const [
    (
      'Dünün çocuğu, yarının annesiyim. Hep buradayım ama hiç durmam.',
      'bugün',
      'gece|yaz|saat',
      'Bugün, dün ile yarının arasındadır.',
    ),
    (
      'Terazim var ama tartmam yük. Gözüm bağlı ama görürüm hakkı.',
      'adalet',
      'pazarcı|bekçi|kuyumcu',
      'Adalet, gözü bağlı ve terazili '
          'anlatılır.',
    ),
    (
      'Verildikçe çoğalır, tutulmazsa itibar azalır.',
      'söz',
      'para|su|kitap',
      'Verilen söz tutulmalıdır.',
    ),
    (
      'Herkesin hakkıyım, başkasınınkinin başladığı yerde biterim.',
      'özgürlük',
      'uyku|yol|bahçe',
      'Özgürlüğün sınırı başkasının '
          'özgürlüğüdür.',
    ),
    (
      'Beni kazanmak yıllar, kaybetmek bir an sürer.',
      'güven',
      'altın|yarış|oyun',
      'Güven zor kazanılır, kolay yitirilir.',
    ),
    (
      'Arkana bakınca görürsün beni ama dönemezsin bana.',
      'geçmiş',
      'gölge|sırt|köy',
      'Geçmişe bakılır ama dönülmez.',
    ),
  ]),
);

const _verbs = 'Zaman, kip ve zarflar';
const _sentences = 'Cümlede anlam ve ikna';
const _texts = 'Metni çözümleme';
