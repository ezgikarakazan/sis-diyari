/// A question about a text. The first tries count.
typedef ReadingQuestion = ({
  String prompt,
  String answer,
  List<String> traps,
  String hint,
  String why,
});

/// A short text on the reading stand of the library.
class Reading {
  const Reading({
    required this.id,
    required this.grade,
    required this.title,
    required this.text,
    required this.questions,
  });

  final String id;
  final int grade;
  final String title;
  final String text;
  final List<ReadingQuestion> questions;
}

List<Reading> readingsOf(int grade) => [
  for (final reading in readings)
    if (reading.grade == grade) reading,
];

/// Every text was written for this game. All are drafts waiting for teacher
/// approval.
const readings = [
  Reading(
    id: 'read5-lantern',
    grade: 5,
    title: 'Küçük Fenerin Yolculuğu',
    text:
        'Defne o akşam değirmenden eve dönerken sis birdenbire indi. Önce '
        'ağaçlar kayboldu, sonra ayağının dibindeki yol. Defne koşmak istedi ama '
        'dedesinin sözü aklına geldi: “Siste koşan, yolu değil çukuru bulur.”\n\n'
        'Durdu, çantasından küçük fenerini çıkardı. Fenerin ışığı yalnızca üç '
        'adım ötesini aydınlatıyordu. Defne üç adım attı, durdu, sonra üç adım '
        'daha. Yol boyunca gördüğü taşları saydı, dere sesini hep sağında '
        'tuttu.\n\n'
        'Evin penceresi göründüğünde fenerin yağı bitmek üzereydi. Dedesi '
        'kapıda bekliyordu. “Bu kadar küçük bir ışıkla nasıl geldin?” diye '
        'sordu. Defne güldü: “Bütün yolu görmem gerekmedi ki dede. Üç adımı '
        'görmem yetti.”',
    questions: [
      (
        prompt: 'Defne sis inince neden koşmadı?',
        answer: 'Dedesinin öğüdünü hatırladığı için',
        traps: [
          'Ayağı burkulduğu için',
          'Fenerinin yağı bittiği için',
          'Değirmene geri döneceği için',
        ],
        hint: 'İlk paragrafın son cümlesine bak.',
        why: 'Dedesi, siste koşanın çukura düşeceğini söylemişti.',
      ),
      (
        prompt: 'Defne yolunu kaybetmemek için ne yaptı?',
        answer: 'Dere sesini hep sağında tuttu',
        traps: [
          'Ağaçlara işaret koydu',
          'Dedesine seslendi',
          'Sisin dağılmasını bekledi',
        ],
        hint: 'İkinci paragrafta neyi saydığını ve neyi dinlediğini ara.',
        why: 'Metinde “dere sesini hep sağında tuttu” deniyor.',
      ),
      (
        prompt: 'Bu metinden hangi sonucu çıkarırız?',
        answer: 'Büyük işler küçük adımlarla başarılır.',
        traps: [
          'Akşamları dışarı çıkmak yasaktır.',
          'En parlak fener en iyi fenerdir.',
          'Sis yalnızca akşamları iner.',
        ],
        hint: 'Defne’nin son sözünü düşün.',
        why:
            'Defne bütün yolu görmeden, üçer adımla eve vardı. Metnin ana fikri '
            'budur.',
      ),
    ],
  ),
  Reading(
    id: 'read5-bees',
    grade: 5,
    title: 'Arıların Haritası',
    text:
        'Bir arı bol çiçekli bir bahçe bulduğunda bunu arkadaşlarına konuşarak '
        'anlatamaz. Bunun yerine kovana döner ve dans eder.\n\n'
        'Çiçekler yakındaysa arı küçük daireler çizer. Uzaktaysa düz bir çizgide '
        'yürür, bu sırada karnını sağa sola sallar. Çizginin yönü çiçeklerin '
        'hangi tarafta olduğunu gösterir. Sallanma ne kadar uzun sürerse '
        'çiçekler o kadar uzaktadır.\n\n'
        'Kovan karanlık olduğu için öteki arılar dansı gözleriyle izlemez. Dans '
        'eden arının çevresinde toplanır, hareketlerini dokunarak anlarlar. '
        'Sonra birer birer havalanıp tarif edilen yere uçarlar. Yani arılar '
        'haritayı kâğıda değil, dansa çizer.',
    questions: [
      (
        prompt: 'Bu metin ne anlatıyor?',
        answer: 'Arıların çiçeklerin yerini nasıl haber verdiğini',
        traps: [
          'Arıların nasıl bal yaptığını',
          'Çiçeklerin nasıl açtığını',
          'Kovanların nasıl temizlendiğini',
        ],
        hint: 'Bütün paragraflarda ortak olan konuyu ara.',
        why: 'Metnin tamamı arıların yer tarif eden dansını anlatıyor.',
      ),
      (
        prompt: 'Arı karnını uzun süre sallıyorsa bu ne demektir?',
        answer: 'Çiçekler uzaktadır.',
        traps: [
          'Çiçekler çok yakındadır.',
          'Kovan tehlikededir.',
          'Arı yorulmuştur.',
        ],
        hint: 'İkinci paragrafın son cümlesini oku.',
        why: 'Sallanma uzadıkça anlatılan uzaklık da artar.',
      ),
      (
        prompt: 'Öteki arılar dansı neden dokunarak anlar?',
        answer: 'Kovanın içi karanlık olduğu için',
        traps: [
          'Arıların gözleri olmadığı için',
          'Dans çok hızlı olduğu için',
          'Kovan çok gürültülü olduğu için',
        ],
        hint: '“Olduğu için” sözünü metinde bul.',
        why: 'Metinde kovanın karanlık olduğu, bu yüzden dokundukları yazıyor.',
      ),
    ],
  ),
  Reading(
    id: 'read6-clock',
    grade: 6,
    title: 'Geri Kalan Saat',
    text:
        'Kasabanın saat kulesi her gün beş dakika geri kalırdı. Kimse bundan '
        'şikâyet etmezdi, çünkü saatçi Nuri Usta her sabah kuleye tırmanır, '
        'yelkovanı yerine getirirdi.\n\n'
        'Bir kış Nuri Usta hastalandı. İlk gün fark eden olmadı. Bir hafta sonra '
        'fırıncı ekmeği geç çıkardı, on gün sonra okul zili öğretmenden önce '
        'çalmadı. Kasabalılar kulenin altında toplanıp söylendiler: “Bu saat '
        'bozulmuş!”\n\n'
        'Çırak Elvan başını salladı. “Saat hep böyleydi,” dedi. “Bozulan saat '
        'değil, bizim fark etmediğimiz emek.” O gün kasabalılar Nuri Usta’ya '
        'sıcak çorba götürdü. Elvan ise ilk kez tek başına kuleye tırmandı.',
    questions: [
      (
        prompt: 'Saat aslında neden yıllarca doğru görünüyordu?',
        answer: 'Nuri Usta her sabah onu düzelttiği için',
        traps: [
          'Yeni ve pahalı bir saat olduğu için',
          'Kasabalılar sırayla kurduğu için',
          'Kışın daha iyi çalıştığı için',
        ],
        hint: 'İlk paragrafta usta her sabah ne yapıyor?',
        why: 'Saat her gün geri kalıyor, usta da her sabah düzeltiyordu.',
      ),
      (
        prompt: 'Elvan “bizim fark etmediğimiz emek” derken neyi anlatıyor?',
        answer: 'Nuri Usta’nın sessizce yaptığı işi',
        traps: [
          'Fırıncının ekmeği geç çıkarmasını',
          'Kulenin eski olmasını',
          'Okul zilinin çalmamasını',
        ],
        hint: 'Kasabalıların daha önce görmediği şey neydi?',
        why: 'Ustanın her günkü işi, ancak yapılmayınca fark edildi.',
      ),
      (
        prompt:
            'Kimse düzeltmezse bu saat 6 günde kaç dakika '
            'geri kalır?',
        answer: '30',
        traps: ['5', '11', '60'],
        hint: 'Saat her gün beş dakika geri kalıyor.',
        why: '6 × 5 = 30 dakika.',
      ),
    ],
  ),
  Reading(
    id: 'read6-seed',
    grade: 6,
    title: 'Tohum Ambarı',
    text:
        'Dünyanın kuzeyinde, karla kaplı bir dağın içinde büyük bir ambar '
        'vardır. İçinde altın ya da mücevher yoktur. Raflarında dünyanın dört '
        'bir yanından gelen tohumlar durur.\n\n'
        'Tohumların burada saklanmasının bir nedeni var. Bir ülkede kuraklık, '
        'sel ya da hastalık yüzünden bir bitki tamamen yok olabilir. O zaman '
        'ambarda bekleyen tohumlar yeniden ekilebilir. Dağın soğuğu, elektrik '
        'kesilse bile tohumları uzun süre uyutur.\n\n'
        'Bir avuç buğday tohumu sıradan görünebilir. Oysa o avuçta yarının '
        'ekmeği vardır. Belki de bu yüzden ambarın kapısı, bir hazine '
        'odasınınki kadar kalındır.',
    questions: [
      (
        prompt: 'Tohumlar bu ambarda neden saklanıyor?',
        answer: 'Yok olan bitkiler yeniden ekilebilsin diye',
        traps: [
          'Daha pahalıya satılsın diye',
          'Karda daha hızlı büyüsünler diye',
          'Müzede sergilensinler diye',
        ],
        hint: 'İkinci paragraf “neden” sorusunu cevaplıyor.',
        why: 'Bir bitki yok olursa ambardaki tohumları ekilebilir.',
      ),
      (
        prompt: '“Tohumları uzun süre uyutur” sözü ne anlama gelir?',
        answer: 'Tohumlar bozulmadan bekler.',
        traps: [
          'Tohumlar gece büyür.',
          'Tohumlar bir daha filizlenmez.',
          'Tohumlar suda saklanır.',
        ],
        hint: 'Uyuyan biri sonra uyanabilir. Tohum için bunu düşün.',
        why: 'Söz mecazdır. Soğukta tohumlar filizlenmeden, bozulmadan bekler.',
      ),
      (
        prompt: 'Yazar tohumları neden hazineye benzetiyor?',
        answer: 'Gelecekte insanları doyuracakları için',
        traps: [
          'Altın gibi parladıkları için',
          'Çok ağır oldukları için',
          'Bulmaları çok zor olduğu için',
        ],
        hint: '“Yarının ekmeği” sözüne dikkat et.',
        why: 'Tohumların değeri, ileride ekmek olabilmelerinden gelir.',
      ),
    ],
  ),
  Reading(
    id: 'read7-bridge',
    grade: 7,
    title: 'İki Kıyının Köprüsü',
    text:
        'Irmağın iki yakasında iki köy vardı. İki köy de bir köprü istiyordu, '
        'ama ikisi de köprünün karşı kıyıdan başlatılmasını savunuyordu. “Onlar '
        'daha kalabalık,” diyordu bir köy. “Onların taşı daha bol,” diyordu '
        'öteki. Tartışma üç yaz sürdü.\n\n'
        'Dördüncü yaz, mühendis Zehra iki köye de aynı mektubu yolladı: “Yarın '
        'gün doğarken köprünün sizin yarınıza başlıyorum. Karşı taraf çoktan '
        'başladı.” Ertesi sabah iki kıyıda da çekiç sesleri duyuldu. Kimse geride '
        'kalmak istemiyordu.\n\n'
        'Köprü sonbaharda ortada birleşti. Köylüler gerçeği öğrenince önce '
        'kızdılar, sonra güldüler. Zehra kilit taşını yerleştirirken “Mektupta '
        'yanlış bir şey yoktu,” dedi. “İkiniz de gerçekten başladınız. Yalnızca '
        'biraz erken yazmışım.”',
    questions: [
      (
        prompt: 'Köprü üç yaz boyunca neden yapılamadı?',
        answer: 'İki köy de işe ötekinin başlamasını beklediği için',
        traps: [
          'Irmak çok derin olduğu için',
          'Mühendis bulunamadığı için',
          'Taş ocakları kapandığı için',
        ],
        hint: 'İki köyün savunduğu ortak düşünceyi bul.',
        why: 'İki köy de köprünün karşı kıyıdan başlatılmasını istiyordu.',
      ),
      (
        prompt: 'Zehra’nın mektubu nasıl işe yaradı?',
        answer: 'Köylerde geride kalmama isteği uyandırdı.',
        traps: [
          'Köylere para sözü verdi.',
          'Köyleri cezayla korkuttu.',
          'Köylerin yerini değiştirdi.',
        ],
        hint: 'İkinci paragrafın son cümlesi nedeni söylüyor.',
        why: 'İki köy de karşı tarafın başladığını sanınca hemen işe koyuldu.',
      ),
      (
        prompt: 'Zehra için hangisi söylenebilir?',
        answer: 'Sorunlara zekice çözümler bulur.',
        traps: [
          'Çabuk öfkelenir.',
          'Başkalarının işine karışmaz.',
          'Kararlarını kolayca değiştirir.',
        ],
        hint: 'Yaptıklarından yola çıkarak onu bir cümleyle tanıt.',
        why:
            'Üç yıllık tartışmayı tek bir mektupla bitirmesi zekâsını '
            'gösteriyor.',
      ),
    ],
  ),
  Reading(
    id: 'read7-silence',
    grade: 7,
    title: 'Sessizliğin Ölçüsü',
    text:
        'Ormanın sessiz olduğunu söyleriz, ama bu doğru değildir. Dikkatle '
        'dinlersek yaprakların hışırtısını, uzaktaki bir ağaçkakanı, toprağın '
        'altında kımıldayan böcekleri duyarız. Orman susmaz, yalnızca '
        'bağırmaz.\n\n'
        'Şehirde ise tersi olur. Motor sesleri, kornalar ve bildirimler öyle '
        'yoğundur ki kulağımız kendini korumak için çoğunu duymazdan gelir. '
        'Gürültünün içinde yaşayan kişi, bir süre sonra ince sesleri ayırt '
        'edemez olur.\n\n'
        'Bana göre haftada bir saat telefonu kapatıp bir ağacın altında oturmak '
        'bu yüzden gereklidir. Bu saat boşa geçmiş sayılmaz. Kulağımız dinlenir, '
        'aklımız da kendi sesini yeniden duyar.',
    questions: [
      (
        prompt: '“Orman susmaz, yalnızca bağırmaz” sözüyle ne anlatılıyor?',
        answer: 'Ormanda hafif ama pek çok ses vardır.',
        traps: [
          'Ormanda hiç ses yoktur.',
          'Ormandaki hayvanlar tehlikelidir.',
          'Orman şehirden daha gürültülüdür.',
        ],
        hint: 'Bu sözden önceki cümlede hangi sesler sayılıyor?',
        why: 'Hışırtı, ağaçkakan ve böcekler hafif de olsa hep duyulur.',
      ),
      (
        prompt: 'Aşağıdakilerden hangisi yazarın kişisel görüşüdür?',
        answer: 'Haftada bir saat ağacın altında oturmak gereklidir.',
        traps: [
          'Şehirde motor sesleri vardır.',
          'Ormanda ağaçkakanlar yaşar.',
          'Böcekler toprağın altında yaşar.',
        ],
        hint: '“Bana göre” sözünü ara.',
        why:
            '“Bana göre” diye başlayan ve kanıtlanamayan cümle görüş '
            'bildirir.',
      ),
      (
        prompt: 'Metne göre gürültü içinde yaşayan kişiye ne olur?',
        answer: 'İnce sesleri ayırt edemez.',
        traps: [
          'Daha iyi duymaya başlar.',
          'Sessizlikten korkar.',
          'Müzikten zevk almaz.',
        ],
        hint: 'İkinci paragrafın sonuna bak.',
        why: 'Metinde “ince sesleri ayırt edemez olur” deniyor.',
      ),
    ],
  ),
  Reading(
    id: 'read8-map',
    grade: 8,
    title: 'Eksik Harita',
    text:
        'Haritacı Sami Bey, çırağına yıllarca üzerinde çalıştığı haritayı '
        'gösterdi. Dağlar, ırmaklar, en küçük patikalar bile yerli yerindeydi. '
        'Yalnızca kuzeyde, avuç içi kadar bir yer bembeyazdı.\n\n'
        '“Burayı bitirmemişsiniz,” dedi çırak. Sami Bey gülümsedi: “Bitirdim. '
        'Oraya hiç gitmedim, ben de öyle yazdım.” Çırak şaşırdı. Çarşıdaki '
        'haritalarda böyle yerlere ejderhalar, uydurma adalar çizilirdi. Hepsi '
        'dolu, hepsi süslüydü.\n\n'
        '“O haritalar daha güzel görünür,” dedi usta. “Ama yolcu ejderhayı görüp '
        'geri döner, belki de orada bir köy vardır. Beyaz yer ise başka bir şey '
        'söyler: Buraya kimse bakmadı. Sen bakabilirsin.” Ertesi bahar çırak '
        'kuzeye doğru yola çıktı. Yanına bir de kalem almıştı.',
    questions: [
      (
        prompt: 'Haritadaki beyaz yer neyi gösteriyor?',
        answer: 'Ustanın bilmediği yeri açıkça kabul ettiğini',
        traps: [
          'Ustanın haritayı aceleyle bitirdiğini',
          'Kuzeyde karların hiç erimediğini',
          'Haritanın zamanla silindiğini',
        ],
        hint: 'Usta “ben de öyle yazdım” derken neyi yazmış oluyor?',
        why: 'Gitmediği yeri uydurmak yerine boş bıraktı.',
      ),
      (
        prompt: 'Metnin ana fikri hangisidir?',
        answer: 'Bilmediğini kabul etmek, öğrenmenin yolunu açar.',
        traps: [
          'Süslü işler her zaman daha değerlidir.',
          'Uzak yerlere tek başına gidilmemelidir.',
          'Her usta işini çırağına bırakmalıdır.',
        ],
        hint: 'Beyaz yer çırağı neye yöneltti?',
        why: 'Boş bırakılan yer, çırağı gidip görmeye çağırdı.',
      ),
      (
        prompt: '“Yanına bir de kalem almıştı” cümlesinden ne çıkarılabilir?',
        answer: 'Çırak haritayı tamamlamak istiyor.',
        traps: [
          'Çırak ustasına mektup yazacak.',
          'Çırak ejderha çizmek istiyor.',
          'Çırak bir daha dönmeyecek.',
        ],
        hint: 'Bir haritacı çırağı gördüğü yeri ne yapar?',
        why: 'Kalem, boş yeri göreceklerine göre çizeceğini sezdiriyor.',
      ),
    ],
  ),
  Reading(
    id: 'read8-yeast',
    grade: 8,
    title: 'Görünmeyen Aşçılar',
    text:
        'Bir ekmeği kestiğinizde içindeki küçük boşlukları görürsünüz. Bu '
        'boşlukları açan, gözle göremediğimiz canlılardır: mayalar.\n\n'
        'Maya hücreleri hamurdaki şekerle beslenir ve bu sırada karbondioksit '
        'gazı çıkarır. Gaz, hamurun esnek yapısından kaçamaz. Kabarcıklar '
        'büyüdükçe hamur da kabarır. Ortam ılıksa maya hızlı çalışır, soğuksa '
        'yavaşlar. Fırının yüksek sıcaklığında ise ölür, ama açtığı boşluklar '
        'yerinde kalır.\n\n'
        'İnsanlar binlerce yıl boyunca mayayı tanımadan mayalı ekmek yaptı. '
        'Hamurun neden kabardığını bilmiyorlardı, ama ılık bir köşede '
        'beklettiklerinde daha iyi sonuç aldıklarını görmüşlerdi. Bilim çoğu '
        'zaman böyle başlar: Önce dikkat edilir, sonra “Neden?” diye sorulur.',
    questions: [
      (
        prompt: 'Hamurun kabarmasının doğrudan nedeni nedir?',
        answer: 'Mayanın çıkardığı gazın hamurda birikmesi',
        traps: [
          'Fırının mayayı öldürmesi',
          'Hamurdaki şekerin erimesi',
          'Hamurun soğukta bekletilmesi',
        ],
        hint: 'İkinci paragraftaki neden-sonuç zincirini izle.',
        why: 'Gaz hamurdan kaçamaz, kabarcıklar büyür ve hamur kabarır.',
      ),
      (
        prompt: 'Hamur buzdolabına konursa ne beklenir?',
        answer: 'Daha yavaş kabarır.',
        traps: ['Hemen pişer.', 'Daha hızlı kabarır.', 'İçindeki şeker artar.'],
        hint: 'Metne göre maya soğukta nasıl çalışır?',
        why: 'Ortam soğudukça maya yavaşlar, gaz da daha az çıkar.',
      ),
      (
        prompt: 'Son paragrafta asıl anlatılmak istenen nedir?',
        answer: 'Bilimin gözlem ve merakla başladığı',
        traps: [
          'Eski ekmeklerin daha lezzetli olduğu',
          'Mayanın yeni bulunmuş bir canlı olduğu',
          'Ekmeğin evde yapılması gerektiği',
        ],
        hint: 'Paragrafın son cümlesini kendi sözlerinle söyle.',
        why:
            'Önce dikkat etmek, sonra neden diye sormak bilimin başlangıcıdır.',
      ),
    ],
  ),
];
