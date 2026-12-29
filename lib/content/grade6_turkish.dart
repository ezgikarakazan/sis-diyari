import '../domain/question.dart';
import 'pickers.dart';

/// Turkish castles of year six. Every question is a draft waiting for teacher
/// approval.
final sayingCastle = Castle(
  id: 'turkish6-saying-square',
  grade: 6,
  map: 'words',
  name: 'Söz Meydanı',
  region: 'Sözvadi',
  unit: 'Dilimizin Zenginliği',
  before:
      'Meydandaki ustalar atasözlerini yarım söylüyor Komutanım. Sözün '
      'gerisini sis yutmuş!',
  after: 'Meydan yine söz ustalarıyla dolu Komutanım! Hepsi sizi övüyor.',
  templates: [
    wordList(
      't6-saying-easy',
      _sayings,
      Difficulty.easy,
      prompt: 'Buraya hangi deyim uygundur?',
      hint: 'Kişinin ne hissettiğini ya da ne yaptığını tek sözle anlat.',
      note: answerNote,
      entries: const [
        (
          'Çırak ilk günden ustanın sevgisini ve güvenini kazandı.',
          'gözüne girmek',
          'gözden düşmek|göz yummak|gözü korkmak',
          '“Gözüne girmek”, birinin sevgi ve güvenini kazanmaktır.',
        ),
        (
          'Nöbetçi, yapılan iyiliği hiç unutmadı ve hep minnet duydu.',
          'gönül borcu duymak',
          'gönül kırmak|gönlü olmak|gönlünü almak',
          '“Gönül borcu”, bir iyiliğe karşı duyulan minnettir.',
        ),
        (
          'Herkes konuştu ama hiçbir işe başlanmadı.',
          'lafta kalmak',
          'laf dinlemek|lafı uzatmak|laf taşımak',
          'Söylenen yapılmadıysa iş “lafta kalmıştır”.',
        ),
        (
          'Aşçı, sofraya beklenenden çok konuk gelince ne yapacağını bilemedi.',
          'eli ayağına dolaşmak',
          'el üstünde tutmak|eli açık olmak|el atmak',
          'Telaştan ne yapacağını bilememek “eli ayağına dolaşmak”tır.',
        ),
        (
          'Haberci, kötü haberi vermeden önce sözü uzattı, asıl konuya gelmedi.',
          'ağzında gevelemek',
          'ağız birliği etmek|ağzı kapalı olmak|ağzı sulanmak',
          'Açıkça söylemeyip lafı dolandırmak “ağzında gevelemek”tir.',
        ),
        (
          'Kardeşler, küçük bir oyuncak yüzünden büyük bir kavga çıkardı.',
          'pireyi deve yapmak',
          'devede kulak kalmak|deveye hendek atlatmak|pire gibi olmak',
          'Küçük bir olayı büyütmek “pireyi deve yapmak”tır.',
        ),
        (
          'Bekçi, iki dostundan hangisine yardım edeceğine karar veremedi.',
          'iki cami arasında kalmak',
          'iki yakası bir araya gelmek|iki ayağını bir pabuca sokmak|iki eli kanda olmak',
          'İki seçenek arasında kararsız kalmak “iki cami arasında kalmak”la anlatılır.',
        ),
      ],
    ),
    wordList(
      't6-saying-medium',
      _sayings,
      Difficulty.medium,
      prompt: 'Bu olayı hangi atasözü anlatır?',
      hint: 'Atasözünün asıl anlamını düşün, sözcüklere takılma.',
      note: answerNote,
      entries: const [
        (
          'Köylüler her gün azar azar taş taşıdı. Yıl sonunda koca bir köprü '
              'yükseldi.',
          'Damlaya damlaya göl olur',
          'Acele işe şeytan karışır|Ağaç yaşken eğilir|Bal tutan parmağını yalar',
          'Azar azar biriken şeyler büyük sonuçlar verir.',
        ),
        (
          'Usta, çırağına mesleği on yaşındayken öğretmeye başladı.',
          'Ağaç yaşken eğilir',
          'Damlaya damlaya göl olur|Komşu komşunun külüne muhtaç|Taşıma suyla değirmen dönmez',
          'Eğitim küçük yaşta daha kolaydır.',
        ),
        (
          'Tek başına kaldıramadığı kütüğü üç arkadaşıyla kolayca kaldırdı.',
          'Bir elin nesi var, iki elin sesi',
          'Sakla samanı, gelir zamanı|Ağaç yaşken eğilir|Son pişmanlık fayda etmez',
          'Birlikte çalışınca iş kolaylaşır.',
        ),
        (
          'Çadırı aceleyle kurdu. Gece rüzgârda çadır başına yıkıldı.',
          'Acele işe şeytan karışır',
          'Damlaya damlaya göl olur|İşleyen demir ışıldar|Rüzgâr eken fırtına biçer',
          'Aceleyle yapılan iş çoğu zaman bozuk olur.',
        ),
        (
          'Eski halatı atmadı. İki yıl sonra köprüyü o halat kurtardı.',
          'Sakla samanı, gelir zamanı',
          'Acele işe şeytan karışır|Bir elin nesi var, iki elin sesi|Dost kara günde belli olur',
          'Bugün gereksiz görünen şey bir gün işe yarayabilir.',
        ),
        (
          'Hastalanınca kapısını yalnızca iki arkadaşı çaldı.',
          'Dost kara günde belli olur',
          'Ağaç yaşken eğilir|İşleyen demir ışıldar|Sakla samanı, gelir zamanı',
          'Gerçek dost, zor günde yanında olandır.',
        ),
        (
          'Emekli usta her gün çalışmayı sürdürdü, elleri hiç uyuşmadı.',
          'İşleyen demir ışıldar',
          'Dost kara günde belli olur|Acele işe şeytan karışır|Bir elin nesi var, iki elin sesi',
          'Çalışan insan gücünü ve becerisini korur.',
        ),
      ],
    ),
    wordList(
      't6-saying-hard',
      _sayings,
      Difficulty.hard,
      prompt: 'Bu atasözü en çok neyi öğütler?',
      hint: 'Sözü söyleyen kişi karşısındakine ne yapmasını istiyor?',
      note: adviceNote,
      entries: const [
        (
          '“Ayağını yorganına göre uzat.”',
          'gelirine göre harcamayı',
          'erken yatmayı|sağlığını korumayı|çok çalışmayı',
          'Yorgan burada eldeki imkândır. Gider, gelire uymalıdır.',
        ),
        (
          '“Bin bilsen de bir bilene danış.”',
          'başkasının fikrini almayı',
          'çok kitap okumayı|bildiğini saklamayı|az konuşmayı',
          'İnsan ne kadar bilse de danışmaktan zarar görmez.',
        ),
        (
          '“Bugünün işini yarına bırakma.”',
          'işi ertelememeyi',
          'yarını düşünmemeyi|az iş yapmayı|erken kalkmayı',
          'Ertelenen iş birikir ve zorlaşır.',
        ),
        (
          '“Tatlı dil yılanı deliğinden çıkarır.”',
          'güzel konuşmayı',
          'hayvanları sevmeyi|az yemeyi|korkusuz olmayı',
          'Güzel söz, en zor kişiyi bile yumuşatır.',
        ),
        (
          '“Üzüm üzüme baka baka kararır.”',
          'arkadaşını iyi seçmeyi',
          'bahçeye özen göstermeyi|sabırlı olmayı|sık sık gezmeyi',
          'İnsan, birlikte olduğu kişilere benzer.',
        ),
        (
          '“Dikensiz gül olmaz.”',
          'kusurları hoş görmeyi',
          'çiçek yetiştirmeyi|dikkatli yürümeyi|güzele aldanmamayı',
          'Her güzel şeyin zor bir yanı da vardır.',
        ),
        (
          '“Çobansız koyunu kurt kapar.”',
          'başsız kalmamayı',
          'hayvan beslemeyi|gece gezmemeyi|yalnız çalışmayı',
          'Yönetimsiz topluluk kolayca zarar görür.',
        ),
      ],
    ),
    wordList(
      't6-art-easy',
      _arts,
      Difficulty.easy,
      prompt: 'İnsana ait özellik neye verilmiş?',
      hint: 'İnsan gibi davranan ama insan olmayan varlığı bul.',
      entries: const [
        (
          'Rüzgâr, köyün kapılarını tek tek çalıp masal anlattı.',
          'rüzgâra',
          'kapılara|köye|masala',
          'Masal anlatmak insana özgüdür. Bunu '
              'rüzgâr yapıyor.',
        ),
        (
          'Güneş bugün bize küsmüş, bulutların ardına saklandı.',
          'güneşe',
          'bulutlara|bize|bugüne',
          'Küsmek insana özgüdür. Küsen, güneş.',
        ),
        (
          'Yaşlı çınar, meydandaki çocukların gülüşünü dinliyordu.',
          'çınara',
          'çocuklara|meydana|gülüşe',
          'Dinleyen, çınar ağacı.',
        ),
        (
          'Dere, taşların arasından şarkı söyleyerek geçti.',
          'dereye',
          'taşlara|şarkıya|geceye',
          'Şarkı söyleyen, dere.',
        ),
        (
          'Kalem, defterin üstünde yorulup uyuyakaldı.',
          'kaleme',
          'deftere|uykuya|masaya',
          'Yorulup uyuyan, kalem.',
        ),
        (
          'Kandil, bütün gece karanlıkla inatlaştı.',
          'kandile',
          'geceye|sabaha|inada',
          'İnatlaşan, kandil.',
        ),
        (
          'Eski kapı, her açılışta derdini söylüyordu.',
          'kapıya',
          'derde|açılışa|eve',
          'Derdini söyleyen, kapı.',
        ),
      ],
    ),
    wordList(
      't6-art-medium',
      _arts,
      Difficulty.medium,
      prompt: 'Bu cümlede hangi söz sanatı vardır?',
      hint:
          'Benzetme mi var, abartma mı, karşıtlık mı, yoksa insan gibi '
          'davranan bir varlık mı?',
      entries: const [
        (
          'Çocuğun gözleri iki yıldız gibi parlıyordu.',
          'Benzetme',
          'Abartma|Kişileştirme|Karşıtlık',
          'Gözler “gibi” ile yıldıza '
              'benzetilmiş.',
        ),
        (
          'Açlıktan bir fırın ekmek yiyebilirim.',
          'Abartma',
          'Benzetme|Kişileştirme|Karşıtlık',
          'Bir fırın ekmeği kimse '
              'yiyemez. Durum olduğundan büyük gösterilmiş.',
        ),
        (
          'Papatyalar sabah güneşine gülümsedi.',
          'Kişileştirme',
          'Benzetme|Abartma|Karşıtlık',
          'Gülümsemek insana özgüdür.',
        ),
        (
          'Akşam ağlayan çocuk, sabah gülerek uyandı.',
          'Karşıtlık',
          'Benzetme|Kişileştirme|Abartma',
          'Ağlamak ile gülmek karşıt '
              'kavramlardır.',
        ),
        (
          'Dedemin sakalı pamuk gibi yumuşaktı.',
          'Benzetme',
          'Kişileştirme|Abartma|Karşıtlık',
          'Sakal, pamuğa benzetilmiş.',
        ),
        (
          'Sesini duyurmak için dağları yerinden oynattı.',
          'Abartma',
          'Kişileştirme|Benzetme|Karşıtlık',
          'Ses, dağı yerinden '
              'oynatamaz.',
        ),
        (
          'Dışı soğuk, içi sıcacık bir kaleydi burası.',
          'Karşıtlık',
          'Abartma|Kişileştirme|Benzetme',
          'Soğuk ile sıcak, dış ile iç '
              'karşıttır.',
        ),
      ],
    ),
    wordList(
      't6-art-hard',
      _arts,
      Difficulty.hard,
      prompt: 'Benzetmenin yönü (ortak özellik) nedir?',
      hint: 'İki varlığın hangi özelliği ortak?',
      entries: const [
        (
          'Ordu, sel gibi vadiye aktı.',
          'durdurulamaması',
          'ıslaklığı|bulanıklığı|sessizliği',
          'Sel de ordu da önünde '
              'durulmaz biçimde ilerler.',
        ),
        (
          'Ustanın sözleri altın değerindeydi.',
          'kıymetli olması',
          'sarı olması|ağır olması|parlak olması',
          'Söz, değeri bakımından '
              'altına benzetilmiş.',
        ),
        (
          'Mektup, elimde bir kuş gibi titriyordu.',
          'titremesi',
          'uçması|renkli olması|ötmesi',
          'Cümlede söylenen ortak özellik '
              'titremektir.',
        ),
        (
          'Bekçi, gece boyunca kaya gibi yerinden kıpırdamadı.',
          'hareketsizliği',
          'sertliği|ağırlığı|rengi',
          '“Yerinden kıpırdamadı” sözü ortak özelliği veriyor.',
        ),
        (
          'Haber, ateş gibi bir anda bütün köye yayıldı.',
          'hızla yayılması',
          'sıcak olması|yakması|ışık vermesi',
          '“Bir anda yayıldı” sözü '
              'ortak özelliği veriyor.',
        ),
        (
          'Köyün yolları örümcek ağı gibi birbirine karışıyordu.',
          'karmaşık olması',
          'ince olması|yapışkan olması|beyaz olması',
          'Yollar ağ gibi iç içe geçmiş.',
        ),
        (
          'Ninemin hafızası sandık gibiydi, içinden her şey çıkardı.',
          'çok şey saklaması',
          'tahtadan olması|kilitli olması|eski olması',
          'Sandık da hafıza da çok şey saklar.',
        ),
      ],
    ),
    wordList(
      't6-write-easy',
      _writing,
      Difficulty.easy,
      prompt: 'Boşluğa hangisi gelmelidir?',
      hint: 'Eki cümleden çıkar. Anlam bozulmuyorsa ayrı yazılır.',
      entries: const [
        (
          '“… bizimle gelir misin?”',
          'Sen de',
          'Sende|Sen’de|Sen te',
          '“Dahi” anlamındaki de ayrı yazılır.',
        ),
        (
          '“Anahtar … kalmış.”',
          'evde',
          'ev de|ev’de|evte',
          'Bulunma anlamı katan -de bitişik yazılır.',
        ),
        (
          '“Öyle güzel … bakmaya doyamadım.”',
          'ki',
          'kı|’ki|-ki',
          'Cümleleri bağlayan ki ayrı yazılır.',
        ),
        (
          '“… kitap daha kalın.”',
          'Raftaki',
          'Rafta ki|Raf taki|Rafta’ki',
          'Yer bildiren -ki bitişik yazılır.',
        ),
        (
          '“Yarın yola …?”',
          'çıkacak mıyız',
          'çıkacakmıyız|çıkacak mı yız|çıkacak’mıyız',
          'Soru eki ayrı, ondan sonraki ek bitişik yazılır.',
        ),
        (
          '“Kitap da defter … çantada.”',
          'de',
          '’de|-de|te',
          '“Dahi” anlamındaki de ayrı yazılır ve te olmaz.',
        ),
        (
          '“Bu köprüyü sen … yaptın?”',
          'mi',
          'mı|’mi|-mi',
          'Soru eki ayrı yazılır ve önündeki sözcüğe uyar.',
        ),
      ],
    ),
    wordList(
      't6-write-medium',
      _writing,
      Difficulty.medium,
      prompt: 'Ayraçla gösterilen yere hangi işaret gelmelidir?',
      hint: 'Sıralama mı var, açıklama mı, biten bir cümle mi, alıntı mı?',
      entries: const [
        (
          'Çantasına ekmek ( ) peynir ve su koydu.',
          'Virgül',
          'Nokta|İki nokta|Ünlem işareti',
          'Eş görevli sözcükler virgülle '
              'ayrılır.',
        ),
        (
          'Komutan şöyle dedi ( ) “Yola çıkıyoruz.”',
          'İki nokta',
          'Virgül|Nokta|Üç nokta',
          'Alıntıdan önce iki nokta konur.',
        ),
        (
          'Pazardan elma, armut, üzüm ( ) aldık. Saymakla bitmez.',
          'Üç nokta',
          'İki nokta|Soru işareti|Virgül',
          'Örneklerin sürdüğünü '
              'üç nokta gösterir.',
        ),
        (
          'Evet ( ) ben de seninle geliyorum.',
          'Virgül',
          'Nokta|İki nokta|Soru işareti',
          'Onay bildiren sözcükten sonra '
              'virgül konur.',
        ),
        (
          'O ( ) köyün en eski çınarıydı.',
          'Virgül',
          'Üç nokta|İki nokta|Ünlem işareti',
          'Zamir olan “o”yu sonraki '
              'sözcükten virgül ayırır.',
        ),
        (
          'Kapıyı kimin açtığını bilmiyorum ( )',
          'Nokta',
          'Soru işareti|Virgül|İki nokta',
          'Cümle soru sormuyor, bilgi '
              'veriyor.',
        ),
        (
          'Şu iki şeyi unutma ( ) sabır ve dikkat.',
          'İki nokta',
          'Virgül|Nokta|Ünlem işareti',
          'Açıklama yapılacaksa iki nokta '
              'konur.',
        ),
      ],
    ),
    wordList(
      't6-write-hard',
      _writing,
      Difficulty.hard,
      prompt: 'Hangisi doğru yazılmıştır?',
      hint: 'Özel adlara gelen ekleri, birleşik sözcükleri ve sayıları düşün.',
      entries: const [
        (
          'Tabelacı, şehrin adını dört biçimde yazmış.',
          'Ankara’ya',
          'Ankaraya|ankara’ya|Ankara ya',
          'Özel ada gelen ek kesme '
              'işaretiyle ayrılır.',
        ),
        (
          'Haberci, bayram tarihini not etmiş.',
          '29 Ekim 1923',
          '29 ekim 1923|29 Ekim, 1923|29. ekim 1923',
          'Belirli bir tarihte '
              'ay adı büyük harfle başlar.',
        ),
        (
          'Aşçı, yemek listesine bir sözcük ekleyecek.',
          'zeytinyağı',
          'zeytin yağı|zeytin-yağı|zeytinyağ’ı',
          'Zeytinyağı bitişik '
              'yazılır.',
        ),
        (
          'Bekçi, saat kulesine yazı asacak.',
          'her gün',
          'hergün|her-gün|hergun',
          '“Her gün” ayrı yazılır.',
        ),
        (
          'Usta, çırağına not bırakmış.',
          'birdenbire',
          'birden bire|bir denbire|birden-bire',
          'Birdenbire bitişik '
              'yazılır.',
        ),
        (
          'Kütüphaneci, rafa etiket yapıştıracak.',
          'ilkbahar',
          'ilk bahar|ilk-bahar|İlk Bahar',
          'İlkbahar bitişik yazılır.',
        ),
        (
          'Haberci, mektubun sonuna bir söz ekleyecek.',
          'hoşça kal',
          'hoşçakal|hoşcakal|hoşca kal',
          '“Hoşça kal” ayrı yazılır.',
        ),
      ],
    ),
  ],
  riddle: riddles(const [
    (
      'Kanadım yok ama uçarım. Ağızdan çıkınca geri dönmem.',
      'söz',
      'kuş|rüzgâr|duman',
      'Ağızdan çıkan söz geri alınmaz.',
    ),
    (
      'Benden alırsın ama eksilmem. Kapağım var ama kilidim yok.',
      'kitap',
      'sandık|kuyu|cüzdan',
      'Kitaptan ne kadar öğrensen de eksilmez.',
    ),
    (
      'Dört mevsim aynı elbiseyi giyerim. Süsüm iğneden.',
      'çam ağacı',
      'kirpi|kaktüs|terzi',
      'Çam yaprağını dökmez, yaprakları iğne gibidir.',
    ),
    (
      'Her dili konuşurum, hiç okula gitmedim.',
      'yankı',
      'papağan|öğretmen|radyo',
      'Yankı, söyleneni aynen geri verir.',
    ),
    (
      'Yazarken kısalırım, sustukça uzun kalırım.',
      'kalem',
      'defter|silgi|mum',
      'Kurşun kalem yazdıkça kısalır.',
    ),
    (
      'Yolcuyu taşırım, yerimden kalkmam.',
      'yol',
      'at|gemi|araba',
      'Yol yolcuyu götürür ama kendisi durur.',
    ),
  ]),
);

const _sayings = 'Deyimler ve atasözleri';
const _arts = 'Söz sanatları';
const _writing = 'Yazım ve noktalama';

final meaningCastle = Castle(
  id: 'turkish6-meaning-garden',
  grade: 6,
  map: 'feelings',
  name: 'Anlam Bahçesi',
  region: 'Sözvadi',
  unit: 'İletişim ve Sosyal İlişkiler',
  before:
      'Bahçedekiler konuşuyor ama kimse kimseyi anlamıyor Komutanım. '
      'Sözlerin anlamı sise karışmış!',
  after: 'Herkes birbirini anlıyor Komutanım! Bahçede yeniden sohbet var.',
  templates: [
    wordList(
      't6-sentence-easy',
      _sentences,
      Difficulty.easy,
      prompt: 'Bu cümle neyi bildirir?',
      hint: '“Niçin?”, “Hangi amaçla?” ve “Hangi koşulla?” sorularını dene.',
      entries: const [
        (
          'Yağmur yağdığı için şenlik ertelendi.',
          'neden-sonuç',
          'amaç-sonuç|koşul|karşılaştırma',
          'Erteleme gerçekleşmiş, nedeni '
              'yağmur.',
        ),
        (
          'Kaleyi görmek için tepeye çıktı.',
          'amaç-sonuç',
          'neden-sonuç|koşul|karşılaştırma',
          'Tepeye çıkmanın amacı kaleyi '
              'görmek.',
        ),
        (
          'Erken gelirsen birlikte yola çıkarız.',
          'koşul',
          'neden-sonuç|amaç-sonuç|karşılaştırma',
          'Yola çıkmak erken '
              'gelmeye bağlı.',
        ),
        (
          'Bu yol ötekinden daha kısa.',
          'karşılaştırma',
          'koşul|amaç-sonuç|neden-sonuç',
          '“Daha” sözü iki yolu '
              'karşılaştırıyor.',
        ),
        (
          'Çok yorulduğundan erken uyudu.',
          'neden-sonuç',
          'koşul|karşılaştırma|amaç-sonuç',
          'Erken uyumanın nedeni '
              'yorgunluk.',
        ),
        (
          'Sesini duyurmak üzere kürsüye yürüdü.',
          'amaç-sonuç',
          'karşılaştırma|neden-sonuç|koşul',
          '“Üzere” burada amaç '
              'bildiriyor.',
        ),
        (
          'Geri getirmek şartıyla kitabı alabilirsin.',
          'koşul',
          'amaç-sonuç|karşılaştırma|neden-sonuç',
          '“Şartıyla” sözü koşul '
              'bildirir.',
        ),
      ],
    ),
    wordList(
      't6-sentence-medium',
      _sentences,
      Difficulty.medium,
      prompt: 'Hangisi kişisel görüş (öznel yargı) bildirir?',
      hint: 'Kanıtlanabilen cümle nesneldir. Kişiden kişiye değişeni ara.',
      entries: const [
        (
          'Kütüphaneci, köprüyle ilgili dört not bulmuş.',
          'Köprü çok zarif görünüyor.',
          'Köprü 1650’de yapıldı.|Köprünün altı gözü var.|Köprü taştan yapıldı.',
          'Zarif bulmak kişiden kişiye değişir.',
        ),
        (
          'Haberci, şenlikle ilgili dört cümle yazmış.',
          'Şenlik çok eğlenceliydi.',
          'Şenlik üç gün sürdü.|Şenliğe 200 kişi geldi.|Şenlik ekimde yapıldı.',
          'Eğlenceli bulmak kişisel bir görüştür.',
        ),
        (
          'Defterde bir kitapla ilgili dört cümle var.',
          'Kitabın dili akıcı.',
          'Kitap 120 sayfa.|Kitap üç bölümdür.|Kitap mayısta basıldı.',
          'Akıcılık okura göre değişir.',
        ),
        (
          'Rehber, dağla ilgili dört cümle söyledi.',
          'Dağın havası büyüleyici.',
          'Dağın zirvesi karlı.|Dağ 2.300 metre.|Dağda iki göl var.',
          '“Büyüleyici” kişisel bir beğenidir.',
        ),
        (
          'Aşçı, çorbayla ilgili dört cümle kurdu.',
          'Çorba harika olmuş.',
          'Çorbada mercimek var.|Çorba bir saatte pişti.|Çorba dört kişilik.',
          'Harika bulmak kişiye göre değişir.',
        ),
        (
          'Bekçi, kuleyle ilgili dört cümle not etti.',
          'Kule insana güven veriyor.',
          'Kule 40 metre.|Kulenin iki kapısı var.|Kule 90 basamaklı.',
          'Güven duymak kişisel bir duygudur.',
        ),
        (
          'Ressam, tabloyla ilgili dört cümle söyledi.',
          'Tablodaki mavi iç açıcı.',
          'Tabloda üç gemi var.|Tablo bir metre.|Tablo yağlı boya.',
          'İç açıcı bulmak öznel bir yargıdır.',
        ),
      ],
    ),
    wordList(
      't6-sentence-hard',
      _sentences,
      Difficulty.hard,
      prompt: 'Bu cümleden kesin olarak ne çıkarılır?',
      hint: 'Tahmin etme. Yalnızca cümlenin söylediğine bak.',
      entries: const [
        (
          'Elif de bu yıl yarışmaya katıldı.',
          'Katılan başkaları da var.',
          'Elif yarışmayı kazandı.|Elif ilk kez katıldı.|Yarışma her yıl yapılır.',
          '“De” sözü, Elif’ten başka katılanlar olduğunu gösterir.',
        ),
        (
          'Usta artık her sabah yürüyor.',
          'Eskiden her sabah yürümezdi.',
          'Usta hastalandı.|Usta uzakta oturuyor.|Usta koşmayı sevmez.',
          '“Artık” sözü, önceden durumun farklı olduğunu anlatır.',
        ),
        (
          'Kervan yine geç kaldı.',
          'Kervan daha önce de geç kaldı.',
          'Kervan yolunu kaybetti.|Kervan her gün gelir.|Kervan çok yüklü.',
          '“Yine” sözü, bunun önceden de olduğunu gösterir.',
        ),
        (
          'Yalnızca Can kapıyı açabildi.',
          'Başka kimse kapıyı açamadı.',
          'Can çok güçlü.|Kapı kilitliydi.|Can kapıyı kırdı.',
          '“Yalnızca” sözü ötekilerin açamadığını anlatır.',
        ),
        (
          'Mektup sonunda ulaştı.',
          'Mektup bekleniyordu.',
          'Mektup kaybolmuştu.|Mektup çok uzundu.|Mektup kötü haberdi.',
          '“Sonunda” sözü beklendiğini anlatır.',
        ),
        (
          'Ada bu kez soruyu doğru yanıtladı.',
          'Ada önceden yanlış yanıtlamış.',
          'Soru çok kolaydı.|Ada en çalışkan öğrenci.|Ada yardım aldı.',
          '“Bu kez” sözü, öncekinin farklı olduğunu gösterir.',
        ),
        (
          'Bekçi bile sesi duymadı.',
          'Bekçinin duyması beklenirdi.',
          'Ses çok yüksekti.|Bekçi uyuyordu.|Bekçi sağırdı.',
          '“Bile” sözü, bekçiden duymasının beklendiğini anlatır.',
        ),
      ],
    ),
    wordList(
      't6-form-easy',
      _forms,
      Difficulty.easy,
      prompt: 'Bu sözcüğün kökü hangisidir?',
      hint: 'Ekleri sondan başlayarak çıkar. Anlamlı en küçük parça köktür.',
      entries: const [
        (
          'Tabelada “gözlükçü” yazıyor.',
          'göz',
          'gözlük|gö|gözl',
          'göz-lük-çü. Kök “göz”.',
        ),
        (
          'Tabelada “yolculuk” yazıyor.',
          'yol',
          'yolcu|yo|yolcul',
          'yol-cu-luk. Kök “yol”.',
        ),
        (
          'Tabelada “bilgisiz” yazıyor.',
          'bil',
          'bilgi|bilg|bi',
          'bil-gi-siz. Kök “bil-”.',
        ),
        (
          'Tabelada “kitaplık” yazıyor.',
          'kitap',
          'kit|kitaplı|kita',
          'kitap-lık. Kök “kitap”.',
        ),
        (
          'Tabelada “sevinçli” yazıyor.',
          'sev',
          'sevinç|sevin|se',
          'sev-in-ç-li. Kök “sev-”.',
        ),
        (
          'Tabelada “balıkçılar” yazıyor.',
          'balık',
          'bal|balıkçı|balı',
          'balık-çı-lar. “Bal” ile anlam bağı yoktur.',
        ),
        (
          'Tabelada “başlangıç” yazıyor.',
          'baş',
          'başla|başlan|ba',
          'baş-la-n-gıç. Kök “baş”.',
        ),
      ],
    ),
    wordList(
      't6-form-medium',
      _forms,
      Difficulty.medium,
      prompt: 'Bu sözcükte hangi ses olayı olmuştur?',
      hint: 'Sözcüğün eksiz hâlini söyle. Hangi ses değişti ya da düştü?',
      entries: const [
        (
          'kitap + ı → kitabı',
          'ünsüz yumuşaması',
          'ünlü düşmesi|ünsüz benzeşmesi|ünlü daralması',
          'p sesi b olmuş, yani yumuşamış.',
        ),
        (
          'burun + um → burnum',
          'ünlü düşmesi',
          'ünsüz yumuşaması|ünsüz benzeşmesi|ünlü daralması',
          'İkinci hecedeki u düşmüş.',
        ),
        (
          'sokak + da → sokakta',
          'ünsüz benzeşmesi',
          'ünlü düşmesi|ünsüz yumuşaması|ünlü daralması',
          'Sert k sesinden sonra d, t olmuş.',
        ),
        (
          'başla + yor → başlıyor',
          'ünlü daralması',
          'ünlü düşmesi|ünsüz yumuşaması|ünsüz benzeşmesi',
          'a sesi -yor ekinden önce ı olmuş.',
        ),
        (
          'ağaç + ın → ağacın',
          'ünsüz yumuşaması',
          'ünlü daralması|ünlü düşmesi|ünsüz benzeşmesi',
          'ç sesi c olmuş.',
        ),
        (
          'oğul + u → oğlu',
          'ünlü düşmesi',
          'ünlü daralması|ünsüz benzeşmesi|ünsüz yumuşaması',
          'İkinci hecedeki u düşmüş.',
        ),
        (
          'kitap + cı → kitapçı',
          'ünsüz benzeşmesi',
          'ünsüz yumuşaması|ünlü düşmesi|ünlü daralması',
          'Sert p sesinden sonra c, ç olmuş.',
        ),
      ],
    ),
    wordList(
      't6-form-hard',
      _forms,
      Difficulty.hard,
      prompt: 'Boşluğa anlamca en uygun söz hangisidir?',
      hint:
          'İki bölüm birbirine karşıt mı, biri ötekinin nedeni mi, yoksa '
          'örneği mi?',
      entries: const [
        (
          'Çok çalıştı, … sınavı geçemedi.',
          'ne var ki',
          'bu yüzden|örneğin|çünkü',
          'İki bölüm karşıt. “Ne var ki” '
              'karşıtlık bildirir.',
        ),
        (
          'Yol kapalıydı, … geri döndük.',
          'bu nedenle',
          'oysa|örneğin|ne var ki',
          'Dönmenin nedeni yolun kapalı olması.',
        ),
        (
          'Onu suçladık, … hiçbir suçu yoktu.',
          'oysa',
          'çünkü|böylece|örneğin',
          '“Oysa” beklenenin tersini bildirir.',
        ),
        (
          'Kışlık yiyecekleri sever, … tarhana ve turşuyu.',
          'özellikle',
          'fakat|bu yüzden|oysa',
          '“Özellikle” öne çıkanları gösterir.',
        ),
        (
          'Erken kalktık. … güneşin doğuşunu gördük.',
          'Böylece',
          'Oysa|Ne var ki|Örneğin',
          '“Böylece” sonucu bildirir.',
        ),
        (
          'Göçmen kuşlar uzun yol gider. … leylekler Afrika’ya uçar.',
          'Örneğin',
          'Oysa|Böylece|Ne var ki',
          'İkinci cümle birincinin '
              'örneği.',
        ),
        (
          'Ne yağmur dindi … rüzgâr.',
          'ne de',
          've|ya da|hem de',
          '“Ne … ne de …” iki olumsuzu bağlar.',
        ),
      ],
    ),
    wordList(
      't6-text-easy',
      _texts,
      Difficulty.easy,
      prompt: 'Bu metnin konusu nedir?',
      hint: 'Metin baştan sona neden söz ediyor?',
      entries: const [
        (
          'Arılar çiçekten çiçeğe konar. Böylece çiçek tozlarını taşır ve '
              'bitkilerin çoğalmasını sağlar.',
          'arıların doğaya katkısı',
          'balın yapılışı|çiçeklerin renkleri|kışın arılar',
          'İki cümle de arıların bitkilere yararını anlatıyor.',
        ),
        (
          'Eskiden mektuplar günlerce yolda kalırdı. Bugün bir ileti saniyeler '
              'içinde ulaşıyor.',
          'haberleşmenin değişimi',
          'postacıların işi|mektup yazma kuralları|yolların uzunluğu',
          'Metin, haberleşmenin eskisiyle yenisini anlatıyor.',
        ),
        (
          'Çınar yüzlerce yıl yaşar. Geniş gövdesi ve gölgesiyle meydanların '
              'süsüdür.',
          'çınar ağacı',
          'köy meydanları|yaz sıcakları|orman yangınları',
          'Her cümle çınarı anlatıyor.',
        ),
        (
          'İyi bir dinleyici konuşanın yüzüne bakar, sözünü kesmez, '
              'anlamadığını sorar.',
          'iyi dinlemenin özellikleri',
          'güzel konuşma|göz sağlığı|soru türleri',
          'Metin, iyi dinleyicinin davranışlarını sayıyor.',
        ),
        (
          'Kuyu suyu damlaya damlaya azaldı. Köylüler artık suyu kaplarla '
              'ölçerek kullanıyor.',
          'suyun özenli kullanımı',
          'kuyu kazmak|kap yapımı|yağmur çeşitleri',
          'Metin, azalan suyun ölçülü kullanımını anlatıyor.',
        ),
        (
          'Türküler dilden dile dolaşır. Her yörede biraz değişir, ama aynı '
              'duyguyu taşır.',
          'türkülerin yayılması',
          'çalgı yapımı|yöre yemekleri|dans figürleri',
          'Metin, türkülerin nasıl dolaştığını anlatıyor.',
        ),
        (
          'Robotlar bugün fabrikalarda, hastanelerde, hatta denizin dibinde '
              'çalışıyor.',
          'robotların kullanıldığı yerler',
          'robotların tarihi|denizde yaşam|hastane kuralları',
          'Cümle, robotların çalıştığı yerleri sayıyor.',
        ),
      ],
    ),
    wordList(
      't6-text-medium',
      _texts,
      Difficulty.medium,
      prompt: 'Bu metnin ana düşüncesi nedir?',
      hint: 'Yazar bize en çok ne söylemek istiyor?',
      entries: const [
        (
          'Mucit yüz kez denedi, yüz kez yanıldı. Yüz birincide kandil yandı.',
          'Başarı vazgeçmemekle gelir.',
          'Kandil yapmak kolaydır.|Mucitler yalnız çalışır.|Yanılmak kötüdür.',
          'Sonuca götüren, denemeyi sürdürmesidir.',
        ),
        (
          'Her sözcük bir anahtardır. Ne kadar çok sözcük bilirsek o kadar çok '
              'kapı açarız.',
          'Sözcük bilmek ufku açar.',
          'Anahtarlar kaybolur.|Kapılar kapalı olmalı.|Az konuşmak iyidir.',
          'Sözcük, yeni kapılar açan bir anahtara benzetilmiş.',
        ),
        (
          'Büyük lider, askerlerinden önce uyanır, onlardan sonra uyurdu.',
          'Lider önce kendisi çalışır.',
          'Az uyumak sağlıklıdır.|Askerler geç kalkar.|Lider emir verir.',
          'Liderin örnek oluşu anlatılıyor.',
        ),
        (
          'İnternetteki her bilgi doğru değildir. Kimin yazdığına ve kaynağına '
              'bakmak gerekir.',
          'Bilginin kaynağı sorgulanmalı.',
          'İnternet kapatılmalı.|Herkes yazı yazmalı.|Kitaplar pahalıdır.',
          'Yazar, kaynağa bakmayı öneriyor.',
        ),
        (
          'Komşu köyün yemekleri, oyunları başkaydı. Tanıdıkça onları da '
              'sevdik.',
          'Farklılıkları tanımak güzeldir.',
          'Yemekler hep aynıdır.|Komşu köy uzaktır.|Oyun oynamak yorucudur.',
          'Tanıdıkça sevmek, farklılığın güzelliğini anlatıyor.',
        ),
        (
          'Küçük bir “Nasılsın?” sorusu, bazen bütün günü değiştirir.',
          'İlgi göstermek değerlidir.',
          'Soru sormak ayıptır.|Günler çok uzundur.|Selam vermek zordur.',
          'Küçük bir ilginin etkisi anlatılıyor.',
        ),
        (
          'Bu topraklar kolay kazanılmadı. Her karışında bir emek, bir fedakârlık '
              'var.',
          'Vatanın değeri bilinmelidir.',
          'Toprak çok pahalıdır.|Çiftçilik zordur.|Yollar uzundur.',
          'Emek ve fedakârlık, vatanın değerini anlatıyor.',
        ),
      ],
    ),
    wordList(
      't6-text-hard',
      _texts,
      Difficulty.hard,
      prompt: 'Bu metinden hangisi çıkarılabilir?',
      hint: 'Metinde doğrudan yazmayan sonucu bul.',
      entries: const [
        (
          'Ece, herkesin alkışladığı resme uzun uzun baktı ve “Ben burada '
              'acele görüyorum.” dedi.',
          'Ece çoğunluğa uymuyor.',
          'Ece resmi kendi yaptı.|Ece resmi çok beğendi.|Ece resme bakmadı.',
          'Herkes beğenirken Ece kendi düşüncesini söylüyor.',
        ),
        (
          'Dede, eski saati her akşam kurdu. Saat artık doğru göstermiyordu ama '
              'o kurmayı bırakmadı.',
          'Saatin dedede anısı var.',
          'Dede zamanı bilmiyor.|Saat yeni alınmış.|Dede saat satıyor.',
          'Çalışmayan saati kurması, ona bağlılığını gösterir.',
        ),
        (
          'Kaptan fırtınada gülümsedi. Tayfalar da kürekleri daha sıkı tuttu.',
          'Kaptan onlara güven verdi.',
          'Fırtına bitmişti.|Tayfalar kaptana kızdı.|Kaptan korkuyordu.',
          'Gülümsemesi tayfaların cesaretini artırdı.',
        ),
        (
          'Mert, kazandığı ödülü masaya koydu ve hocasının elini öptü.',
          'Mert hocasına minnettar.',
          'Mert ödülü beğenmedi.|Mert hocasından korkuyor.|Mert yarışı kaybetti.',
          'El öpmesi, başarısında hocasının payını gösterir.',
        ),
        (
          'Yeni gelen çocuk teneffüste duvara yaslandı, ötekilerin oyununu '
              'izledi.',
          'Çocuk yalnız hissediyor.',
          'Çocuk oyunu biliyor.|Çocuk çok kızgın.|Çocuk okulu yönetiyor.',
          'Oyuna katılmayıp uzaktan izliyor.',
        ),
        (
          'Bahçıvan kuruyan gülü sökmedi. Dibini suladı, toprağını kabarttı.',
          'Bahçıvan umudunu yitirmedi.',
          'Bahçıvan gülü sevmiyor.|Gül çiçek açtı.|Bahçıvan çok yorgun.',
          'Bakmayı sürdürmesi umudunu gösterir.',
        ),
        (
          'Ada, mektubu okudu, katladı, sonra yeniden açıp okudu.',
          'Mektup onu etkiledi.',
          'Mektup boştu.|Ada okuma bilmiyor.|Mektup kayboldu.',
          'Yeniden okuması, etkilendiğini gösterir.',
        ),
      ],
    ),
  ],
  riddle: riddles(const [
    (
      'Herkeste birer tane var. Paylaşınca küçülmem, büyürüm.',
      'sevgi',
      'ekmek|gölge|sır',
      'Sevgi paylaştıkça büyür.',
    ),
    (
      'Konuşurken yoksam kavga çıkar. Adım da bende saklı.',
      'saygı',
      'ses|soru|selam',
      'Saygının olmadığı yerde kavga çıkar.',
    ),
    (
      'İki kulak bana hizmet eder, dil beni bozar.',
      'sessizlik',
      'müzik|haber|masal',
      'Konuşunca sessizlik bozulur.',
    ),
    (
      'Yüzüme bakarsın, kendini ararsın. Kırılırsam uğursuz derler.',
      'ayna',
      'su|cam|resim',
      'Aynaya bakan kendini görür.',
    ),
    (
      'Kapım yok, pencerem yok. İçine girersin ama çıkmak istemezsin.',
      'rüya',
      'mağara|kuyu|orman',
      'Güzel rüyadan uyanmak istemeyiz.',
    ),
    (
      'Söylenir ama yazılmaz, bakılır ama tutulmaz. Yüzde görünürüm.',
      'duygu',
      'kaş|yazı|ter',
      'Duygular yüzümüzden okunur.',
    ),
  ]),
);

const _sentences = 'Cümlede anlam';
const _forms = 'Kök, ek ve ses olayları';
const _texts = 'Okuduğunu anlama';
