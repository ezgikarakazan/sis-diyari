import '../domain/question.dart';
import 'concepts.dart';
import 'pickers.dart';

/// Science castles of Işıkgöl, one for each school year. Every question is a
/// draft waiting for teacher approval.
final scienceCastles = [
  Castle(
    id: 'science5-light-lake',
    grade: 5,
    map: 'light',
    name: 'Gölge Kulesi',
    region: 'Işıkgöl',
    unit: 'Gökyüzü, Işık ve Madde',
    before:
        'Göldeki fener ışığını yitirdi Komutanım. Herkes gölgesinden korkuyor!',
    after: 'Fener yandı Komutanım! Göl yeniden ayna gibi parlıyor.',
    templates: [
      ...conceptTopic(
        's5-sky',
        'Güneş, Dünya ve Ay',
        hint: 'Kim kimin çevresinde dolanıyor, ne kadar sürüyor? Onu düşün.',
        concepts: const [
          (
            'Güneş',
            'Kendi ışığını yayan, orta büyüklükte bir yıldızdır.',
            'Dünya’mızı ısıtır ve aydınlatır. Yüzeyinde leke denen koyu yerler '
                'vardır.',
          ),
          (
            'Ay',
            'Dünya’nın doğal uydusudur.',
            'Astronotlar 1969’da yüzeyinde yürüdü ve kraterlerini yakından '
                'gördü.',
          ),
          (
            'dönme hareketi',
            'Bir gök cisminin kendi ekseni çevresindeki hareketidir.',
            'Dünya’da gece ile gündüz birbirini izler.',
          ),
          (
            'dolanma hareketi',
            'Bir gök cisminin başka bir gök cisminin çevresindeki '
                'hareketidir.',
            'Dünya bir yılda Güneş’in çevresinde bir tur atar.',
          ),
          (
            'dolunay',
            'Ay’ın bize bakan yüzünün tamamen aydınlık göründüğü evredir.',
            'Bu gece Ay parlak, yusyuvarlak bir tepsi gibi görünüyor.',
          ),
          (
            'yeni ay',
            'Ay’ın bize bakan yüzünün karanlık kaldığı evredir.',
            'Gökyüzü bulutsuz ama bu gece Ay hiç görünmüyor.',
          ),
          (
            'krater',
            'Gök taşlarının çarpmasıyla oluşan çukurdur.',
            'Ay’ın yüzeyinde teleskopla yuvarlak çukurlar görüyoruz.',
          ),
        ],
        reasoningHint: 'Gökyüzünün bir modelini gözünün önüne getir.',
        reasoning: const [
          (
            'Dünya’da gece ve gündüz neden oluşur?',
            'Dünya kendi ekseninde döner.',
            'Güneş geceleri söner.|Ay Güneş’in önüne geçer.|Dünya Ay’ın '
                'çevresinde dolanır.',
            'Dünya döndükçe Güneş’e bakan yüzü değişir. Bakan yüzde gündüz '
                'olur.',
          ),
          (
            'Ay’ın hep aynı yüzünü görmemizin nedeni nedir?',
            'Dönme ve dolanma süresi eşittir.',
            'Ay hiç hareket etmez.|Ay’ın arka yüzü yoktur.|Ay Dünya’dan '
                'büyüktür.',
            'Ay kendi çevresindeki dönüşünü ve Dünya çevresindeki turunu aynı '
                'sürede tamamlar.',
          ),
          (
            'Ay ışığı aslında nereden gelir?',
            'Ay, Güneş’in ışığını yansıtır.',
            'Ay kendi ışığını üretir.|Ay’da ateş yanar.|Işık Dünya’dan gelir.',
            'Ay bir ışık kaynağı değildir. Güneş’ten gelen ışığı yansıtır.',
          ),
          (
            'Yeni aydan yaklaşık iki hafta sonra hangi evre görülür?',
            'Dolunay',
            'Yeni ay|İlk dördün|Son dördün',
            'Yeni ay, ilk dördün, dolunay, son dördün diye sıralanır. Aradaki '
                'süre birer haftadır.',
          ),
          (
            'Dünya, Güneş ve Ay büyükten küçüğe nasıl sıralanır?',
            'Güneş, Dünya, Ay',
            'Dünya, Güneş, Ay|Ay, Dünya, Güneş|Güneş, Ay, Dünya',
            'Güneş ikisinden de çok büyüktür. Ay ise Dünya’dan küçüktür.',
          ),
          (
            'Ay’daki ayak izleri neden uzun süre bozulmaz?',
            'Ay’da rüzgâr ve yağmur yoktur.',
            'Ay’ın yüzeyi demirdendir.|Ay’da hep gecedir.|Ay hiç dönmez.',
            'Ay’ın atmosferi yok denecek kadar incedir. İzleri silecek rüzgâr '
                've yağmur olmaz.',
          ),
          (
            'Güneş, Ay’dan çok büyük olduğu hâlde neden aynı boyda görünür?',
            'Güneş çok daha uzaktadır.',
            'Güneş gündüz küçülür.|Ay gece büyür.|Güneş daha hızlıdır.',
            'Uzaktaki cisimler küçük görünür. Güneş, Ay’dan çok daha uzaktadır.',
          ),
        ],
      ),
      ...conceptTopic(
        's5-light',
        'Işık ve gölge',
        hint:
            'Işık cisme gelince ne yapıyor: geçiyor mu, dönüyor mu, '
            'takılıyor mu?',
        concepts: const [
          (
            'saydam madde',
            'Işığın neredeyse tamamını geçiren maddedir.',
            'Temiz pencere camından bahçeyi net görüyoruz.',
          ),
          (
            'yarı saydam madde',
            'Işığın bir bölümünü geçiren maddedir.',
            'Buzlu camın arkasındaki kişi yalnızca bulanık seçiliyor.',
          ),
          (
            'opak madde',
            'Işığı geçirmeyen maddedir.',
            'Tahta kapının arkasında kimin durduğunu göremiyoruz.',
          ),
          (
            'ışığın yansıması',
            'Işığın bir yüzeye çarpıp geri dönmesidir.',
            'Durgun gölün yüzünde dağın görüntüsü beliriyor.',
          ),
          (
            'ışık kaynağı',
            'Çevresine kendi ışığını yayan varlıktır.',
            'Mum, ateş böceği ve Güneş karanlıkta kendiliğinden görünür.',
          ),
          (
            'tam gölge',
            'Işığın hiç ulaşamadığı karanlık bölgedir.',
            'Elimizi lambanın önüne tutunca duvarda koyu bir el şekli çıkıyor.',
          ),
          (
            'ışın',
            'Işığın izlediği yolu göstermek için çizilen oklu doğrudur.',
            'Deftere fenerden duvara giden düz bir ok çiziyoruz.',
          ),
        ],
        reasoningHint: 'Işık düz bir çizgi boyunca yayılır. Çizerek dene.',
        reasoning: const [
          (
            'Cismi ışık kaynağına yaklaştırırsak duvardaki gölgesi ne olur?',
            'Büyür.',
            'Küçülür.|Kaybolur.|Renklenir.',
            'Cisim kaynağa yaklaşınca daha çok ışığın önünü keser.',
          ),
          (
            'Öğle vakti gölgemiz neden sabahkinden kısadır?',
            'Güneş ışığı daha dik gelir.',
            'Güneş daha uzaktadır.|Havada daha çok toz vardır.|Güneş daha '
                'yavaş döner.',
            'Işık ne kadar dik gelirse gölge o kadar kısalır.',
          ),
          (
            'Kıvrılmış bir borudan mum ışığını neden göremeyiz?',
            'Işık doğrusal yayılır.',
            'Mum boruda söner.|Boru ışığı üretir.|Işık boruda yavaşlar.',
            'Işık düz çizgide ilerler, kıvrımı dönemez.',
          ),
          (
            'Güneş’ten gelen ışığı çok yansıtan giysi hangisidir?',
            'Beyaz tişört',
            'Siyah tişört|Koyu mavi ceket|Kahverengi palto',
            'Açık renkler ışığı daha çok yansıtır, koyu renkler daha çok '
                'soğurur.',
          ),
          (
            'Gölge oluşması için hangileri gerekir?',
            'Işık kaynağı ve opak cisim',
            'İki saydam cisim|Ayna ve su|Yalnızca karanlık oda',
            'Opak cisim ışığı engeller, arkasında gölge oluşur.',
          ),
          (
            'Kendisi ışık saçmayan bir topu nasıl görürüz?',
            'Ondan yansıyan ışık göze gelir.',
            'Gözümüz ışık yayar.|Top ışık üretir.|Top gözümüze yaklaşır.',
            'Işık kaynağı olmayan cisimleri, yansıttıkları ışık sayesinde '
                'görürüz.',
          ),
          (
            'Düz aynaya hangi açıyla gelen ışık, hangi açıyla yansır?',
            'Aynı açıyla yansır.',
            'İki katı açıyla yansır.|Yarı açıyla yansır.|Hiç yansımaz.',
            'Gelme açısı ile yansıma açısı birbirine eşittir.',
          ),
        ],
      ),
      ...conceptTopic(
        's5-matter',
        'Maddenin hâl değişimi',
        hint:
            'Madde ısı mı alıyor, ısı mı veriyor? Hangi hâlden hangi hâle '
            'geçiyor?',
        concepts: const [
          (
            'erime',
            'Katı maddenin ısı alarak sıvıya dönüşmesidir.',
            'Dondurma güneşte külahtan aşağı akıyor.',
          ),
          (
            'donma',
            'Sıvı maddenin ısı vererek katıya dönüşmesidir.',
            'Buzluğa konan su kalıbın biçimini alıp sertleşiyor.',
          ),
          (
            'buharlaşma',
            'Sıvı maddenin ısı alarak gaza dönüşmesidir.',
            'Çamaşırlar ipte kuruyor, su birikintisi yavaşça yok oluyor.',
          ),
          (
            'yoğuşma',
            'Gaz maddenin ısı vererek sıvıya dönüşmesidir.',
            'Soğuk şişenin dışında küçük su damlaları beliriyor.',
          ),
          (
            'süblimleşme',
            'Katı maddenin sıvı olmadan gaza dönüşmesidir.',
            'Dolaptaki naftalin hiç ıslanmadan küçülüp yok oluyor.',
          ),
          (
            'kırağılaşma',
            'Gaz maddenin sıvı olmadan katıya dönüşmesidir.',
            'Çok soğuk bir gecenin sabahında otların üstü buz kristalleriyle '
                'kaplı.',
          ),
          (
            'genleşme',
            'Maddenin ısı alınca hacminin artmasıdır.',
            'Yazın elektrik telleri uzayıp sarkıyor.',
          ),
        ],
        reasoningHint:
            'Isı, sıcak maddeden soğuk maddeye geçer. Sıcaklık ise ölçülen '
            'değerdir.',
        reasoning: const [
          (
            'Kaynayan saf suyun altı açık kalırsa sıcaklığı ne olur?',
            'Değişmez.',
            'Hızla artar.|Yarıya düşer.|Sıfıra iner.',
            'Saf madde hâl değiştirirken sıcaklığı sabit kalır.',
          ),
          (
            '80 °C’lik su ile 20 °C’lik su karıştı. Hangisi olabilir?',
            '45 °C',
            '10 °C|85 °C|100 °C',
            'Son sıcaklık, başlangıçtaki iki sıcaklığın arasında bir değerdir.',
          ),
          (
            'Isı ile sıcaklık arasındaki fark nedir?',
            'Isı enerjidir, sıcaklık değildir.',
            'İkisi tamamen aynıdır.|Sıcaklık kaloriyle ölçülür.|Isı '
                'termometreyle ölçülür.',
            'Isı aktarılan enerjidir. Sıcaklık termometreyle ölçülür.',
          ),
          (
            'Tren rayları arasında neden boşluk bırakılır?',
            'Raylar yazın genleşir.',
            'Raylar yazın büzülür.|Raylar hafiflesin diye.|Raylar erimesin '
                'diye.',
            'Isınan metal genleşir. Boşluk olmazsa raylar eğrilir.',
          ),
          (
            'Buz erirken çevresinden ne alır?',
            'Isı',
            'Su buharı|Işık|Hava',
            'Erime ısı alan bir hâl değişimidir.',
          ),
          (
            'Denizden buharlaşan su yağmura nasıl dönüşür?',
            'Yükseklerde soğuyup yoğuşur.',
            'Yükseklerde ısınıp erir.|Rüzgârda süblimleşir.|Bulutta kaynar.',
            'Su buharı yükselince soğur, yoğuşarak damla olur.',
          ),
          (
            'Sıkışan metal kapağı açmak için ne yaparız?',
            'Kapağa sıcak su tutarız.',
            'Kapağı buzda bekletiriz.|Kavanozu sallarız.|Kapağı boyarız.',
            'Isınan metal kapak genleşir ve gevşer.',
          ),
        ],
      ),
    ],
    riddle: riddles(const [
      (
        'Sen durunca dururum, koşunca koşarım. Işık sönünce kaybolurum.',
        'gölge',
        'ayna|rüzgâr|yankı',
        'Gölge cismi izler, ışık olmayınca oluşmaz.',
      ),
      (
        'Ayda bir kez yusyuvarlak olurum, bir kez de hiç görünmem.',
        'Ay',
        'Güneş|Venüs|Mars',
        'Ay’ın evreleri dolunay ile yeni ay arasında değişir.',
      ),
      (
        'Suyum ama elinle tutarsın. Isınınca parmaklarının arasından kaçarım.',
        'buz',
        'buhar|sis|çiy',
        'Buz, suyun katı hâlidir ve ısınınca erir.',
      ),
      (
        'Karşıma geçersin, sana seni gösteririm. Sağ elini sol sanırım.',
        'ayna',
        'gölge|pencere|fener',
        'Ayna ışığı düzgün yansıtır, görüntüde sağ ile sol yer değiştirir.',
      ),
      (
        'Kendi ışığım var, gündüz beni görürsün. Bana çıplak gözle bakma!',
        'Güneş',
        'Ay|Dünya|Mars',
        'Güneş bir yıldızdır. Ona doğrudan bakmak göze zarar verir.',
      ),
    ]),
  ),
  Castle(
    id: 'science6-light-lake',
    grade: 6,
    map: 'light',
    name: 'Nabız Kalesi',
    region: 'Işıkgöl',
    unit: 'Vücudumuz, Uzay ve Madde',
    before:
        'Hekim nabzı nereden sayacağını unuttu Komutanım. Bütün köy hasta '
        'sanıyor kendini!',
    after: 'Hekim gülümsüyor Komutanım! Göl kıyısında herkes nefes aldı.',
    templates: [
      ...conceptTopic(
        's6-body',
        'Vücudumuzdaki sistemler',
        hint: 'Bu parça ne taşıyor, neyi koruyor ya da neyi süzüyor?',
        concepts: const [
          (
            'kalp',
            'Kasılıp gevşeyerek kanı vücuda pompalayan organdır.',
            'Koşunca göğsümüzde hızlı hızlı çarpıyor.',
          ),
          (
            'akciğer',
            'Havadaki oksijenin kana geçtiği organdır.',
            'Derin nefes alınca iki yanda balon gibi doluyor.',
          ),
          (
            'böbrek',
            'Kanı süzerek idrar oluşturan organdır.',
            'Fasulye biçimindedir ve belimizin iki yanında bulunur.',
          ),
          (
            'ince bağırsak',
            'Besinlerin sindiriminin tamamlanıp kana geçtiği organdır.',
            'Yaklaşık altı metre uzunluğunda, kıvrım kıvrım bir borudur.',
          ),
          (
            'alyuvar',
            'Kanda oksijen taşıyan, kana kırmızı rengini veren hücredir.',
            'Kan testinde sayısı az çıkan kişi çabuk yoruluyor.',
          ),
          (
            'akyuvar',
            'Vücudu mikroplara karşı savunan kan hücresidir.',
            'Grip olunca kandaki savaşçıların sayısı artıyor.',
          ),
          (
            'eklem',
            'Kemiklerin birbirine bağlandığı yerdir.',
            'Diz ve dirseğimiz sayesinde bükülüp doğrulabiliyoruz.',
          ),
        ],
        reasoningHint: 'Sistemler birlikte çalışır. Biri ötekine ne veriyor?',
        reasoning: const [
          (
            'Koşarken neden daha hızlı nefes alırız?',
            'Kaslar daha çok oksijen ister.',
            'Mide daha çok çalışır.|Kemikler uzar.|Kan azalır.',
            'Çalışan kaslar daha çok enerji, bunun için daha çok oksijen '
                'kullanır.',
          ),
          (
            'Kirli kanı temizlenmesi için akciğere götüren dolaşım hangisi?',
            'Küçük kan dolaşımı',
            'Büyük kan dolaşımı|Lenf dolaşımı|Sindirim',
            'Küçük dolaşım kalp ile akciğer arasındadır.',
          ),
          (
            'Besinlerin yolculuğu hangi sırayla olur?',
            'Ağız, yutak, yemek borusu, mide',
            'Ağız, mide, yutak, bağırsak|Mide, ağız, yutak, bağırsak|Yutak, '
                'ağız, mide, bağırsak',
            'Besin ağızdan yutağa, oradan yemek borusuyla mideye iner.',
          ),
          (
            'Kaburgaların en önemli görevi hangisidir?',
            'Kalbi ve akciğeri korur.',
            'Besinleri sindirir.|Oksijen taşır.|İdrar oluşturur.',
            'Göğüs kafesi içindeki organları darbelerden korur.',
          ),
          (
            'Sarp dağda yaşayanların kanında hangi hücre daha çoktur?',
            'Alyuvar',
            'Akyuvar|Kan pulcuğu|Kas hücresi',
            'Yüksekte oksijen azdır. Vücut onu taşımak için daha çok alyuvar '
                'yapar.',
          ),
          (
            'Parmağımız kesilince kanamayı durduran nedir?',
            'Kan pulcukları',
            'Alyuvarlar|Akyuvarlar|Kemik iliği',
            'Kan pulcukları kanın pıhtılaşmasını sağlar.',
          ),
          (
            'Çok su içtiğimizde böbrekler ne yapar?',
            'Daha çok idrar oluşturur.',
            'Suyu akciğere yollar.|Çalışmayı bırakır.|Suyu kemikte saklar.',
            'Böbrekler vücuttaki su miktarını dengeler, fazlasını dışarı atar.',
          ),
        ],
      ),
      ...conceptTopic(
        's6-space',
        'Güneş sistemi ve tutulmalar',
        hint: 'Gezegenleri Güneş’ten uzaklığına göre aklından sırala.',
        concepts: const [
          (
            'Merkür',
            'Güneş’e en yakın ve en küçük gezegendir.',
            'Bir yılı yalnızca 88 Dünya günü sürüyor.',
          ),
          (
            'Venüs',
            'Kalın atmosferi yüzünden en sıcak olan gezegendir.',
            'Halk arasında Çoban Yıldızı denir, akşam göğünde parlar.',
          ),
          (
            'Mars',
            'Yüzeyindeki demirli toprak yüzünden kızıl görünen gezegendir.',
            'Uzay araçları onun kızıl çölünde su izi arıyor.',
          ),
          (
            'Jüpiter',
            'Güneş sisteminin en büyük gezegenidir.',
            'Üzerinde Büyük Kırmızı Leke denen dev bir fırtına dönüyor.',
          ),
          (
            'Satürn',
            'Buz ve kayadan oluşan belirgin halkalarıyla tanınan gezegendir.',
            'Küçük bir teleskopla bile çevresindeki geniş halka seçiliyor.',
          ),
          (
            'Güneş tutulması',
            'Ay’ın Güneş ile Dünya arasına girmesiyle oluşur.',
            'Öğle vakti gökyüzü birkaç dakika karardı, kuşlar sustu.',
          ),
          (
            'Ay tutulması',
            'Dünya’nın Güneş ile Ay arasına girmesiyle oluşur.',
            'Dolunay gecesi Ay yavaşça karardı ve kızıla döndü.',
          ),
        ],
        reasoningHint: 'Güneş, Dünya ve Ay’ı yan yana dizip çiz.',
        reasoning: const [
          (
            'Güneş tutulması hangi evrede olabilir?',
            'Yeni ay',
            'Dolunay|İlk dördün|Son dördün',
            'Ay, Güneş ile Dünya’nın arasında olmalıdır. Bu yeni ay evresidir.',
          ),
          (
            'Her dolunayda neden Ay tutulması olmaz?',
            'Ay’ın yörüngesi eğiktir.',
            'Ay her ay küçülür.|Güneş hareket eder.|Dünya durur.',
            'Yörünge eğik olduğu için üçü her ay tam aynı çizgiye gelmez.',
          ),
          (
            'Güneş’e yakınlığa göre ilk dört gezegen hangisi?',
            'Merkür, Venüs, Dünya, Mars',
            'Venüs, Merkür, Mars, Dünya|Mars, Dünya, Venüs, Merkür|Merkür, '
                'Mars, Dünya, Venüs',
            'Sıra Merkür, Venüs, Dünya, Mars, Jüpiter, Satürn, Uranüs, Neptün '
                'diye sürer.',
          ),
          (
            'Asteroit kuşağı hangi iki gezegenin arasındadır?',
            'Mars ile Jüpiter',
            'Dünya ile Mars|Venüs ile Dünya|Jüpiter ile Satürn',
            'Kuşak, iç gezegenlerle dış gezegenleri ayırır.',
          ),
          (
            'Dış gezegenlerin ortak özelliği hangisidir?',
            'Büyüktürler ve halkaları vardır.',
            'Kayalıktırlar.|Hiç uyduları yoktur.|Güneş’e yakındırlar.',
            'Jüpiter, Satürn, Uranüs ve Neptün’ün hepsinde halka ve çok sayıda '
                'uydu vardır.',
          ),
          (
            'Merkür Güneş’e daha yakınken neden Venüs daha sıcaktır?',
            'Venüs’ün atmosferi ısıyı tutar.',
            'Venüs kendi ışığını yayar.|Venüs daha küçüktür.|Merkür buzdandır.',
            'Venüs’ün kalın atmosferi sera gibi davranır.',
          ),
          (
            'Güneş tutulmasını nasıl izlemeliyiz?',
            'Özel koruyucu gözlükle',
            'Çıplak gözle|Dürbünle|Güneş gözlüğüyle',
            'Güneş’e doğrudan bakmak gözde kalıcı hasar yapar. Sıradan güneş '
                'gözlüğü yetmez.',
          ),
        ],
      ),
      ...conceptTopic(
        's6-density',
        'Tanecikler ve yoğunluk',
        hint: 'Tanecikler ne kadar yakın, ne kadar hareketli? Onu düşün.',
        concepts: const [
          (
            'katı',
            'Tanecikleri çok yakın ve düzenli olan, yalnızca titreşen hâldir.',
            'Taşı hangi kaba koyarsak koyalım biçimi değişmiyor.',
          ),
          (
            'sıvı',
            'Tanecikleri birbiri üstünden kayan, kabının biçimini alan hâldir.',
            'Süt bardakta bardak, şişede şişe biçimini alıyor.',
          ),
          (
            'gaz',
            'Tanecikleri birbirinden uzak olan, sıkıştırılabilen hâldir.',
            'Pompanın ucunu kapatıp bastırınca içindeki hava daralıyor.',
          ),
          (
            'yoğunluk',
            'Birim hacimdeki madde miktarıdır.',
            'Zeytinyağı suyun üstünde kalıyor, demir çivi dibe batıyor.',
          ),
          (
            'kütle',
            'Maddenin eşit kollu teraziyle ölçülen miktarıdır.',
            'Manavda elmalar tartıldı ve 2 kilogram geldi.',
          ),
          (
            'hacim',
            'Maddenin boşlukta kapladığı yerdir.',
            'Taşı dolu bardağa atınca su taştı.',
          ),
          (
            'ısı yalıtımı',
            'Isı geçişini yavaşlatmak için alınan önlemdir.',
            'Evin duvarları köpükle kaplandı, kışın daha az yakıt harcandı.',
          ),
        ],
        reasoningHint: 'Yoğunluk, kütlenin hacme bölünmesiyle bulunur.',
        reasoning: const [
          (
            'Kütlesi 60 g, hacmi 20 cm³ olan cismin yoğunluğu kaç g/cm³?',
            '3',
            '40|80|1200',
            '60 ÷ 20 = 3 g/cm³.',
          ),
          (
            'Yoğunluğu 0,8 g/cm³ olan cisim suda ne yapar?',
            'Yüzer.',
            'Dibe batar.|Erir.|Buharlaşır.',
            'Suyun yoğunluğu 1 g/cm³’tür. Daha az yoğun olan cisim yüzer.',
          ),
          (
            'Buzun su üstünde yüzmesi göldeki balıklara nasıl yarar?',
            'Alttaki su sıvı kalır.',
            'Balıklar buzu yer.|Su tamamen donar.|Göl daha tuzlu olur.',
            'Buz yüzeyde kalıp alttaki suyu soğuktan korur.',
          ),
          (
            'Demir küpü ikiye bölersek yoğunluğu ne olur?',
            'Değişmez.',
            'Yarıya iner.|İki katına çıkar.|Sıfır olur.',
            'Kütle de hacim de yarıya iner, oran aynı kalır.',
          ),
          (
            'Tencerenin sapı neden plastik ya da tahtadan yapılır?',
            'Isıyı kötü iletir.',
            'Isıyı iyi iletir.|Daha ağırdır.|Isınca erir.',
            'Isıyı iyi iletmeyen maddeler elimizin yanmasını önler.',
          ),
          (
            'Çift camın arasındaki hava ne işe yarar?',
            'Isı kaybını azaltır.',
            'Camı ağırlaştırır.|Işığı durdurur.|Camı renklendirir.',
            'Durgun hava ısıyı kötü iletir.',
          ),
          (
            'Aynı hacimli üç cisimden hangisi en yoğundur?',
            'Kütlesi en büyük olan',
            'Kütlesi en küçük olan|Rengi en koyu olan|Yüzeyi en düz olan',
            'Hacimler eşitse kütlesi büyük olanın yoğunluğu da büyüktür.',
          ),
        ],
      ),
    ],
    riddle: riddles(const [
      (
        'Hiç dinlenmem, sen uyurken bile çalışırım. Heyecanlanınca hızlanırım.',
        'kalp',
        'mide|kemik|böbrek',
        'Kalp yaşam boyu atar, heyecanda hızlanır.',
      ),
      (
        'Kızıl bir çölüm, ama gökyüzünde gezerim. Komşun Dünya’dır.',
        'Mars',
        'Venüs|Satürn|Neptün',
        'Mars, demirli toprağı yüzünden kızıl görünür.',
      ),
      (
        'Beni göremezsin ama balonu ben doldururum. Sıkıştırırsan küçülürüm.',
        'hava',
        'su|taş|kum',
        'Hava bir gazdır, sıkıştırılabilir.',
      ),
      (
        'Yüzük takarım ama parmağım yok.',
        'Satürn',
        'Merkür|Mars|Ay',
        'Satürn halkalarıyla tanınır.',
      ),
      (
        'Vücudunu ayakta tutarım. İçimde kan hücreleri yapılır.',
        'kemik',
        'kas|deri|sinir',
        'Kemik iliğinde kan hücreleri üretilir.',
      ),
    ]),
  ),
  Castle(
    id: 'science7-light-lake',
    grade: 7,
    map: 'light',
    name: 'Mercek Kulesi',
    region: 'Işıkgöl',
    unit: 'Hücre, Enerji ve Karışımlar',
    before:
        'Bilginler mikroskoba tersinden bakıyor Komutanım. Küçük şeyler '
        'büsbütün kayboldu!',
    after: 'Mercekler temizlendi Komutanım! Bir damla suda koca bir dünya var.',
    templates: [
      ...conceptTopic(
        's7-cell',
        'Hücre ve bölünmesi',
        hint: 'Her parçanın hücrede bir görevi var. Görevi neyse adını bul.',
        concepts: const [
          (
            'çekirdek',
            'Hücreyi yöneten, kalıtım bilgisini taşıyan bölümdür.',
            'Hücrenin beyni gibidir, bütün buyruklar ondan çıkar.',
          ),
          (
            'hücre zarı',
            'Madde giriş çıkışını denetleyen seçici geçirgen yapıdır.',
            'Hücrenin kapı bekçisi gibidir, her maddeyi içeri almaz.',
          ),
          (
            'mitokondri',
            'Hücreye enerji üreten organeldir.',
            'Çok çalışan kas hücrelerinde sayısı fazladır.',
          ),
          (
            'kloroplast',
            'Bitki hücresinde fotosentez yapan yeşil organeldir.',
            'Yaprağa yeşil rengini verir, ışıkla besin üretir.',
          ),
          (
            'ribozom',
            'Protein sentezleyen en küçük organeldir.',
            'Hücrenin protein fabrikası gibi çalışır.',
          ),
          (
            'mitoz',
            'Bir hücreden aynı özellikte iki hücre oluşturan bölünmedir.',
            'Dizimizdeki yara yeni hücrelerle kapanıyor.',
          ),
          (
            'mayoz',
            'Üreme hücrelerini oluşturan, dört hücre veren bölünmedir.',
            'Kardeşler aynı anne babadan olsa da birbirinden farklıdır.',
          ),
        ],
        reasoningHint: 'Mitoz büyüme ve onarım, mayoz üreme içindir.',
        reasoning: const [
          (
            'Bitki hücresinde olup hayvan hücresinde olmayan hangisi?',
            'Hücre duvarı',
            'Hücre zarı|Çekirdek|Mitokondri',
            'Hücre duvarı bitki hücresine dayanıklılık verir.',
          ),
          (
            '46 kromozomlu hücre mitoz geçirirse yeni hücrelerde kaç olur?',
            '46',
            '23|92|12',
            'Mitozda kromozom sayısı değişmez.',
          ),
          (
            '46 kromozomlu hücre mayoz geçirirse yeni hücrelerde kaç olur?',
            '23',
            '46|92|12',
            'Mayozda kromozom sayısı yarıya iner.',
          ),
          (
            'Bir hücre art arda üç kez mitoz geçirirse kaç hücre olur?',
            '8',
            '3|6|9',
            'Her bölünmede sayı iki katına çıkar: 2, 4, 8.',
          ),
          (
            'Küçükten büyüğe doğru sıra hangisidir?',
            'Hücre, doku, organ, sistem',
            'Doku, hücre, organ, sistem|Organ, doku, sistem, hücre|Hücre, '
                'organ, doku, sistem',
            'Hücreler dokuyu, dokular organı, organlar sistemi oluşturur.',
          ),
          (
            'Kromozom sayısının nesiller boyu aynı kalmasını ne sağlar?',
            'Mayoz ve döllenme',
            'Yalnızca mitoz|Fotosentez|Solunum',
            'Mayozda yarıya inen sayı, döllenmeyle yeniden tamamlanır.',
          ),
          (
            'Hücre teorisine göre hangisi doğrudur?',
            'Bütün canlılar hücreden oluşur.',
            'Hücreler cansızdan oluşur.|Bitkilerin hücresi yoktur.|Her canlı '
                'tek hücrelidir.',
            'Canlının en küçük yapı ve görev birimi hücredir.',
          ),
        ],
      ),
      ...conceptTopic(
        's7-energy',
        'Kuvvet, iş ve enerji',
        hint: 'Cisim hareket mi ediyor, yüksekte mi duruyor, gerilmiş mi?',
        concepts: const [
          (
            'kinetik enerji',
            'Hareket eden cismin sahip olduğu enerjidir.',
            'Yokuş aşağı hızla giden bisiklet durmakta zorlanıyor.',
          ),
          (
            'çekim potansiyel enerjisi',
            'Yüksekte duran cismin sahip olduğu enerjidir.',
            'Rafın en üstündeki saksı düşerse büyük gürültü çıkarır.',
          ),
          (
            'esneklik potansiyel enerjisi',
            'Gerilen ya da sıkıştırılan cismin sahip olduğu enerjidir.',
            'Yay gerildi, bırakılınca ok fırlayacak.',
          ),
          (
            'ağırlık',
            'Cisme etki eden kütle çekim kuvvetidir.',
            'Dinamometreye asılan çanta 30 newton gösterdi.',
          ),
          (
            'kütle',
            'Bulunduğu yere göre değişmeyen madde miktarıdır.',
            'Astronot Ay’da da eşit kollu terazide 70 kilogram geliyor.',
          ),
          (
            'fiziksel iş',
            'Kuvvetin cisme kendi doğrultusunda yol aldırmasıdır.',
            'Market arabası itiliyor ve üç metre ilerliyor.',
          ),
          (
            'sürtünme kuvveti',
            'Hareketi zorlaştıran, enerjiyi ısıya çeviren kuvvettir.',
            'Ellerimizi birbirine sürünce avuçlarımız ısınıyor.',
          ),
        ],
        reasoningHint: 'Enerji yok olmaz, bir türden ötekine dönüşür.',
        reasoning: const [
          (
            'Hangisinde fiziksel anlamda iş yapılmaz?',
            'Duvarı itip oynatamamak',
            'Çantayı yerden kaldırmak|Kutuyu ittirip kaydırmak|Çekmeceyi çekip '
                'açmak',
            'Cisim yol almadıysa iş yapılmamıştır.',
          ),
          (
            'Ağaçtan düşen elmada hangi dönüşüm olur?',
            'Potansiyel enerji kinetiğe',
            'Kinetik enerji potansiyele|Isı enerjisi ışığa|Ses enerjisi '
                'kinetiğe',
            'Elma alçaldıkça potansiyel enerjisi azalır, hızı artar.',
          ),
          (
            'Astronotun Ay’daki ağırlığı Dünya’dakine göre nasıldır?',
            'Daha azdır.',
            'Daha çoktur.|Aynıdır.|Sıfırdır.',
            'Ay’ın çekimi Dünya’nınkinin yaklaşık altıda biridir.',
          ),
          (
            'Aynı hızla giden araçlardan hangisinin kinetik enerjisi büyük?',
            'Kütlesi büyük olanın',
            'Kütlesi küçük olanın|Rengi koyu olanın|Yolu uzun olanın',
            'Kinetik enerji kütle ve hız arttıkça artar.',
          ),
          (
            '20 N kuvvetle 3 m itilen kutuda yapılan iş kaç jouledür?',
            '60',
            '17|23|600',
            'İş = kuvvet × yol = 20 × 3 = 60 joule.',
          ),
          (
            'Sporcu paraşütünü neden açar?',
            'Hava direncini artırmak için',
            'Ağırlığını artırmak için|Kütlesini azaltmak için|Hızını artırmak '
                'için',
            'Geniş yüzey daha çok hava direnciyle karşılaşır, düşüş yavaşlar.',
          ),
          (
            'Salıncak en alt noktadan geçerken hangisi en büyüktür?',
            'Kinetik enerjisi',
            'Potansiyel enerjisi|Kütlesi|Yüksekliği',
            'En altta yükseklik en az, hız en çoktur.',
          ),
        ],
      ),
      ...conceptTopic(
        's7-mixture',
        'Saf maddeler ve karışımlar',
        hint: 'İçinde kaç çeşit tanecik var? Birbirinden kolay ayrılır mı?',
        concepts: const [
          (
            'element',
            'Tek cins atomdan oluşan saf maddedir.',
            'Saf altının içinde altından başka atom bulunmaz.',
          ),
          (
            'bileşik',
            'Farklı atomların belirli oranda birleştiği saf maddedir.',
            'Saf su, hidrojen ve oksijenden oluşur, formülü H₂O’dur.',
          ),
          (
            'homojen karışım',
            'Her yerinde aynı özelliği gösteren karışımdır.',
            'Tuzlu suyun her yudumu aynı tadı veriyor.',
          ),
          (
            'heterojen karışım',
            'Her yerinde aynı özelliği göstermeyen karışımdır.',
            'Salatada kimi kaşıkta domates, kimi kaşıkta salatalık çıkıyor.',
          ),
          (
            'damıtma',
            'Sıvıyı buharlaştırıp yoğuşturarak ayırma yöntemidir.',
            'Deniz suyu kaynatılıyor, buharı soğutulup içme suyu elde '
                'ediliyor.',
          ),
          (
            'mıknatısla ayırma',
            'Demir gibi maddeleri çekerek ayırma yöntemidir.',
            'Kuma karışan demir tozları hurdalıkta böyle toplanıyor.',
          ),
          (
            'süzme',
            'Katı ile sıvıyı gözenekli bir araçla ayırma yöntemidir.',
            'Haşlanan makarnanın suyu delikli kapta akıtılıyor.',
          ),
        ],
        reasoningHint: 'Çözünen, çözen ve sıcaklık. Hangisi değişiyor?',
        reasoning: const [
          (
            'Şekeri çayda daha hızlı çözmek için ne yaparız?',
            'Çayı karıştırırız.',
            'Çayı soğuturuz.|Büyük kesme şeker atarız.|Çayı bekletiriz.',
            'Karıştırmak, ısıtmak ve küçük parça kullanmak çözünmeyi '
                'hızlandırır.',
          ),
          (
            'Tuzlu suya tuz eklenip çözülürse ne olur?',
            'Çözelti derişik olur.',
            'Çözelti seyrelir.|Çözelti element olur.|Çözelti saf olur.',
            'Çözünen miktarı arttıkça çözelti daha derişik olur.',
          ),
          (
            'Zeytinyağı ile suyu hangi araçla ayırırız?',
            'Ayırma hunisi',
            'Mıknatıs|Elek|Terazi',
            'İki sıvı karışmaz ve yoğunlukları farklıdır. Alttaki su musluktan '
                'alınır.',
          ),
          (
            'Atomun merkezinde hangileri bulunur?',
            'Proton ve nötron',
            'Yalnızca elektron|Elektron ve proton|Elektron ve nötron',
            'Çekirdekte proton ile nötron vardır, elektronlar çevresindedir.',
          ),
          (
            'Elementi başka elementten ayıran sayı hangisidir?',
            'Proton sayısı',
            'Nötron sayısı|Molekül sayısı|Kütle sayısı',
            'Atomun cinsini proton sayısı belirler.',
          ),
          (
            'Cam şişeleri geri dönüşüme atmak ne sağlar?',
            'Ham madde tasarrufu',
            'Daha çok çöp|Daha çok enerji harcama|Daha az cam',
            'Eski cam eritilip yeniden kullanılır, doğal kaynak korunur.',
          ),
          (
            'Tuzlu sudan tuzu geri almanın yolu hangisidir?',
            'Suyu buharlaştırmak',
            'Suyu süzgeçten geçirmek|Mıknatıs tutmak|Suyu elemek',
            'Su buharlaşınca tuz kapta kalır. Çözünmüş tuz süzgece takılmaz.',
          ),
        ],
      ),
    ],
    riddle: riddles(const [
      (
        'Canlının en küçük tuğlasıyım. Beni görmek için mikroskop gerekir.',
        'hücre',
        'doku|kemik|kum tanesi',
        'Bütün canlılar hücrelerden oluşur.',
      ),
      (
        'Yoktan var olmam, varken yok olmam. Yalnızca kılık değiştiririm.',
        'enerji',
        'ses|gölge|buhar',
        'Enerji yok olmaz, bir türden ötekine dönüşür.',
      ),
      (
        'Işığı yerim, şekeri yaparım. Yaprağın yeşili benim.',
        'kloroplast',
        'ribozom|çekirdek|koful',
        'Kloroplastlar ışıkla besin üretir.',
      ),
      (
        'Sudayım ama görünmem. Tadıma bakan beni hemen bulur.',
        'tuz',
        'kum|yağ|taş',
        'Tuz suda çözünür, tanecikleri görünmez olur.',
      ),
      (
        'Seni yere bağlarım ama ipim yok. Ay’da gücüm azalır.',
        'yer çekimi',
        'sürtünme|rüzgâr|mıknatıs',
        'Kütle çekimi bizi yerde tutar. Ay’da daha zayıftır.',
      ),
    ]),
  ),
  Castle(
    id: 'science8-light-lake',
    grade: 8,
    map: 'light',
    name: 'Sarmal Kule',
    region: 'Işıkgöl',
    unit: 'DNA, Basınç ve Makineler',
    before:
        'Kuledeki sarmal merdiven çözüldü Komutanım. Kimse basamakların '
        'eşini bulamıyor!',
    after: 'Basamaklar eşleşti Komutanım! Kule yeniden göğe uzanıyor.',
    templates: [
      ...conceptTopic(
        's8-dna',
        'DNA ve genetik',
        hint: 'Küçükten büyüğe düşün: nükleotit, gen, DNA, kromozom.',
        concepts: const [
          (
            'gen',
            'DNA’nın bir özelliği belirleyen görev birimidir.',
            'Göz rengimizin bilgisi DNA’nın küçük bir bölümünde saklıdır.',
          ),
          (
            'nükleotit',
            'DNA’nın fosfat, şeker ve bazdan oluşan yapı birimidir.',
            'Sarmal merdivenin her basamağının yarısı bir tanesidir.',
          ),
          (
            'kromozom',
            'DNA’nın proteinlerle paketlenmiş hâlidir.',
            'İnsanın vücut hücresinde bunlardan 46 tane vardır.',
          ),
          (
            'mutasyon',
            'Kalıtım bilgisinde meydana gelen değişikliktir.',
            'Radyasyona uğrayan bitkinin çiçeğinin rengi değişti.',
          ),
          (
            'modifikasyon',
            'Çevrenin etkisiyle oluşan, kalıtılmayan değişikliktir.',
            'Yazın güneşte kalınca tenimiz bronzlaşıyor.',
          ),
          (
            'adaptasyon',
            'Canlının yaşama şansını artıran kalıtsal uyumudur.',
            'Kutup ayısının beyaz kürkü onu karda gizliyor.',
          ),
          (
            'biyoteknoloji',
            'Canlılardan yararlanarak yeni ürünler geliştirme alanıdır.',
            'Bakterilere insülin ürettiriliyor, şeker hastaları kullanıyor.',
          ),
        ],
        reasoningHint:
            'Adenin timinle, guanin sitozinle eşleşir. Baskın özellik büyük '
            'harfle yazılır.',
        reasoning: const [
          (
            'DNA’nın bir zincirinde ATGC varsa karşısında ne vardır?',
            'TACG',
            'ATGC|GCTA|CGAT',
            'A ile T, G ile C eşleşir.',
          ),
          (
            '100 adenin bulunan DNA’da kaç timin vardır?',
            '100',
            '50|200|25',
            'Her adeninin karşısında bir timin bulunur.',
          ),
          (
            'Aa ile Aa çaprazlanırsa aa olma olasılığı kaçtır?',
            '%25',
            '%50|%75|%100',
            'AA, Aa, Aa ve aa olur. Dörtte biri aa’dır.',
          ),
          (
            'AA ile aa çaprazlanırsa yavruların genotipi ne olur?',
            'Hepsi Aa',
            'Hepsi AA|Yarısı aa|Hepsi aa',
            'Bir ebeveynden A, ötekinden a gelir.',
          ),
          (
            'Akraba evliliği neden risklidir?',
            'Çekinik hastalıklar ortaya çıkar.',
            'Kromozom sayısı artar.|DNA kısalır.|Baskın genler yok olur.',
            'Aynı çekinik geni taşıma olasılığı akrabalarda daha yüksektir.',
          ),
          (
            'İnsanda bebeğin cinsiyetini hangi hücre belirler?',
            'Babanın üreme hücresi',
            'Annenin üreme hücresi|Annenin kan hücresi|Babanın kas hücresi',
            'Anne hep X verir. Baba X ya da Y verir.',
          ),
          (
            'Hangi değişiklik yavrulara geçebilir?',
            'Üreme hücresindeki mutasyon',
            'Kaslanma|Bronzlaşma|Saçını boyatma',
            'Çevrenin yaptığı değişiklikler genlere yazılmaz.',
          ),
        ],
      ),
      ...conceptTopic(
        's8-pressure',
        'Basınç',
        hint: 'Basıncı yapan ne: katı mı, sıvı mı, hava mı?',
        concepts: const [
          (
            'katı basıncı',
            'Ağırlığın temas yüzeyine bölünmesiyle bulunur.',
            'Kar ayakkabısı giyen kişi kara daha az batıyor.',
          ),
          (
            'sıvı basıncı',
            'Derinliğe ve sıvının yoğunluğuna bağlı olan basınçtır.',
            'Havuzun dibine dalınca kulaklarımız ağrıyor.',
          ),
          (
            'açık hava basıncı',
            'Atmosferin ağırlığı nedeniyle oluşan basınçtır.',
            'Pipetle içerken meyve suyu yukarı çıkıyor.',
          ),
          (
            'barometre',
            'Açık hava basıncını ölçen araçtır.',
            'Hava tahmin istasyonunda basınç bununla ölçülüyor.',
          ),
          (
            'manometre',
            'Kapalı kaptaki gazın basıncını ölçen araçtır.',
            'Tüpün içindeki gazın basıncı bununla okunuyor.',
          ),
          (
            'pascal ilkesi',
            'Sıvıların basıncı her yöne aynen iletmesidir.',
            'Berber koltuğu küçük bir kuvvetle yukarı kaldırılıyor.',
          ),
          (
            'pascal',
            'Basıncın birimidir.',
            'Bir metrekareye bir newton etki ederse sonuç bununla yazılır.',
          ),
        ],
        reasoningHint:
            'Yüzey küçülürse katı basıncı artar. Derinlik artarsa '
            'sıvı basıncı artar.',
        reasoning: const [
          (
            'Bıçak neden bilenir?',
            'Yüzeyi küçültüp basıncı artırmak',
            'Yüzeyi büyütüp basıncı azaltmak|Ağırlığını artırmak|Kütlesini '
                'yok etmek',
            'Aynı kuvvet küçük yüzeyde daha büyük basınç yapar.',
          ),
          (
            'Barajların duvarı neden aşağıda daha kalındır?',
            'Derinde su basıncı büyüktür.',
            'Derinde su daha azdır.|Aşağısı daha sıcaktır.|Hava basıncı '
                'azalır.',
            'Sıvı basıncı derinlikle artar.',
          ),
          (
            '200 N ağırlıklı kutu 4 m² yüzeye oturuyor. Basınç kaç Pa?',
            '50',
            '196|204|800',
            '200 ÷ 4 = 50 pascal.',
          ),
          (
            'Dağa çıkınca açık hava basıncı nasıl değişir?',
            'Azalır.',
            'Artar.|Değişmez.|İki katına çıkar.',
            'Yükseldikçe üstümüzdeki hava azalır.',
          ),
          (
            'Tuğla yatıktan dik konuma getirilirse basıncı ne olur?',
            'Artar.',
            'Azalır.|Değişmez.|Sıfır olur.',
            'Ağırlık aynı kalır, yüzey küçülür.',
          ),
          (
            'Aynı derinlikte hangi sıvının basıncı en büyüktür?',
            'Yoğunluğu en büyük olanın',
            'Rengi en koyu olanın|Kabı en geniş olanın|Miktarı en çok olanın',
            'Sıvı basıncı kabın biçimine değil derinliğe ve yoğunluğa '
                'bağlıdır.',
          ),
          (
            'Ağır iş makinelerinin paletleri neden geniştir?',
            'Zemine az basınç yapsın diye',
            'Zemine çok basınç yapsın diye|Daha ağır olsun diye|Daha hızlı '
                'dönsün diye',
            'Geniş yüzey basıncı azaltır, makine toprağa gömülmez.',
          ),
        ],
      ),
      ...conceptTopic(
        's8-machine',
        'Basit makineler',
        hint: 'Kuvvet nereye uygulanıyor, yük nerede duruyor? Şeklini çiz.',
        concepts: const [
          (
            'sabit makara',
            'Yalnızca kuvvetin yönünü değiştiren, yerinde dönen makaradır.',
            'Bayrağı göndere çekerken ipi aşağı doğru çekiyoruz.',
          ),
          (
            'hareketli makara',
            'Yükle birlikte hareket eden, kuvveti yarıya indiren makaradır.',
            '100 newtonluk yük, tek makarayla 50 newtonla kaldırılıyor.',
          ),
          (
            'kaldıraç',
            'Bir destek çevresinde dönen sağlam çubuktur.',
            'Tahterevallide ağır çocuk ortaya yakın oturuyor.',
          ),
          (
            'eğik düzlem',
            'Yükü yükseğe eğimli bir yüzeyde çıkaran düzenektir.',
            'Varil kamyona bir kalas üzerinden yuvarlanıyor.',
          ),
          (
            'çıkrık',
            'Kolu ile silindiri birlikte dönen düzenektir.',
            'Kuyudan su, kolu çevrilerek ve ip sarılarak çekiliyor.',
          ),
          (
            'dişli çark',
            'Dişleri birbirine geçerek dönme hareketini ileten düzenektir.',
            'Kol saatinin içinde küçük tekerler birbirini döndürüyor.',
          ),
          (
            'kasnak',
            'Kayış ile birbirine bağlanan tekerleklerden oluşur.',
            'Dikiş makinesinde bir kayış iki tekeri birlikte döndürüyor.',
          ),
        ],
        reasoningHint: 'Kuvvetten kazanan yoldan kaybeder. İşten kazanç olmaz.',
        reasoning: const [
          (
            'Basit makineler hangisinden kazanç sağlamaz?',
            'İşten',
            'Kuvvetten|Yoldan|Hızdan',
            'Kuvvetten kazanılırsa yoldan kaybedilir. İş aynı kalır.',
          ),
          (
            'Desteğe 2 m uzaktaki 30 N yükü 3 m uzaktan kaç N dengeler?',
            '20',
            '45|30|60',
            '30 × 2 = 60. 60 ÷ 3 = 20 newton.',
          ),
          (
            'Eğik düzlem uzatılırsa gereken kuvvet ne olur?',
            'Azalır.',
            'Artar.|Değişmez.|İki katına çıkar.',
            'Yol uzar, kuvvet azalır.',
          ),
          (
            '24 dişli çark 2 tur atarsa 8 dişli çark kaç tur atar?',
            '6',
            '3|4|16',
            '24 × 2 = 48 diş. 48 ÷ 8 = 6 tur.',
          ),
          (
            'Birbirine değen iki dişli çark nasıl döner?',
            'Zıt yönlerde',
            'Aynı yönde|Yalnızca büyüğü|Yalnızca küçüğü',
            'Dişler birbirini iter, yönler ters olur.',
          ),
          (
            'Ceviz kıracağında destek nerededir?',
            'Uçta',
            'Yük ile kuvvet arasında|Kuvvetin üstünde|Hiçbir yerde',
            'Destek uçta, ceviz ortada, el öteki uçtadır.',
          ),
          (
            'Anahtarın başı neden geniştir?',
            'Az kuvvetle döndürmek için',
            'Çok kuvvet harcamak için|Daha az yol almak için|Kilidi ısıtmak '
                'için',
            'Kuvvet kolu uzadıkça gereken kuvvet azalır.',
          ),
        ],
      ),
    ],
    riddle: riddles(const [
      (
        'Sarmal bir merdivenim, basamaklarımda dört harf var.',
        'DNA',
        'RNA|ATP|SOS',
        'DNA’da adenin, timin, guanin ve sitozin bazları bulunur.',
      ),
      (
        'Bana bir dayanak ver, Dünya’yı yerinden oynatayım derler benim için.',
        'kaldıraç',
        'makara|çıkrık|dişli çark',
        'Bu söz, kaldıraçları inceleyen Arşimet’e aittir.',
      ),
      (
        'Üstünde tonlarca ağırlığım var ama beni hiç hissetmezsin.',
        'hava',
        'su|toprak|kar',
        'Açık hava basıncını vücudumuzun iç basıncı dengeler.',
      ),
      (
        'Kuyunun başında dururum. Kolumu çevirirsen kova yükselir.',
        'çıkrık',
        'kasnak|eğik düzlem|kaldıraç',
        'Çıkrık, küçük kuvvetle kovayı yukarı çeker.',
      ),
      (
        'Annenden de gelirim babandan da. Bazen baskınım, bazen çekinik.',
        'gen',
        'kan|kas|kemik',
        'Her özellik için anneden ve babadan birer gen alırız.',
      ),
    ]),
  ),
];
