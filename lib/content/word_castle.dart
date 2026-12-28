import 'dart:math';

import '../domain/question.dart';

/// The first castle of Sözvadi. Every question is a draft waiting for teacher
/// approval.
final wordCastle = Castle(
  id: 'turkish5-play-square',
  name: 'Oyun Meydanı',
  region: 'Sözvadi',
  unit: 'Oyun Dünyası',
  before:
      'Meydanda oyunlar durdu Komutanım. Haberci kelimeleri unutmuş. Ben de '
      'şeyi… hah, kelimeleri!',
  after:
      'Meydan yine cıvıl cıvıl Komutanım! Haberci bütün kelimelerini geri '
      'aldı.',
  templates: [
    QuestionTemplate(
      id: 'idiom-easy',
      topic: 'Deyimler',
      difficulty: Difficulty.easy,
      build: (r) => _idiomMeaning(r),
    ),
    QuestionTemplate(
      id: 'idiom-medium',
      topic: 'Deyimler',
      difficulty: Difficulty.medium,
      build: (r) => _idiomForSituation(r),
    ),
    QuestionTemplate(
      id: 'idiom-hard',
      topic: 'Deyimler',
      difficulty: Difficulty.hard,
      build: (r) => _similarIdioms(r),
    ),
    QuestionTemplate(
      id: 'word-easy',
      topic: 'Eş, zıt ve eş sesli sözcükler',
      difficulty: Difficulty.easy,
      build: (r) => _synonym(r),
    ),
    QuestionTemplate(
      id: 'word-medium',
      topic: 'Eş, zıt ve eş sesli sözcükler',
      difficulty: Difficulty.medium,
      build: (r) => _antonym(r),
    ),
    QuestionTemplate(
      id: 'word-hard',
      topic: 'Eş, zıt ve eş sesli sözcükler',
      difficulty: Difficulty.hard,
      build: (r) => _homonym(r),
    ),
    QuestionTemplate(
      id: 'spelling-easy',
      topic: 'Yazım ve noktalama',
      difficulty: Difficulty.easy,
      build: (r) => _punctuation(r),
    ),
    QuestionTemplate(
      id: 'spelling-medium',
      topic: 'Yazım ve noktalama',
      difficulty: Difficulty.medium,
      build: (r) => _spelling(r),
    ),
    QuestionTemplate(
      id: 'spelling-hard',
      topic: 'Yazım ve noktalama',
      difficulty: Difficulty.hard,
      build: (r) => _suffixes(r),
    ),
  ],
  riddle: _riddle,
);

// ---- Idioms ----

/// Meanings must stay clearly different, because they are each other's traps.
const _idioms = [
  (
    idiom: 'etekleri tutuşmak',
    scene: 'Kapının kapanacağını duyan habercinin etekleri tutuştu.',
    situation: 'Oyuncu, sırasının geldiğini duyunca çok telaşlandı.',
    meaning: 'Çok telaşlanmak',
  ),
  (
    idiom: 'kulak misafiri olmak',
    scene: 'Nöbetçi, iki ustanın konuşmasına kulak misafiri oldu.',
    situation: 'Çırak, yanındakilerin konuşmasını katılmadan duydu.',
    meaning: 'Yanındaki konuşmayı duymak',
  ),
  (
    idiom: 'göz kulak olmak',
    scene: 'Ablası, oyun boyunca kardeşine göz kulak oldu.',
    situation: 'Okçu, küçük çocukları oyun boyunca koruyup gözetti.',
    meaning: 'Koruyup gözetmek',
  ),
  (
    idiom: 'ağzı kulaklarına varmak',
    scene: 'Ödülü görünce takımın ağzı kulaklarına vardı.',
    situation: 'Yarışı kazanan çocuk çok sevindi.',
    meaning: 'Çok sevinmek',
  ),
  (
    idiom: 'burnundan solumak',
    scene: 'Oyunu bozulan kaptan burnundan soluyordu.',
    situation: 'Haksızlığa uğrayan oyuncu çok öfkelendi.',
    meaning: 'Çok öfkelenmek',
  ),
  (
    idiom: 'dört gözle beklemek',
    scene: 'Çocuklar şenliği dört gözle bekliyordu.',
    situation: 'Köylüler bayramın gelmesini sabırsızlıkla bekledi.',
    meaning: 'Sabırsızlıkla beklemek',
  ),
  (
    idiom: 'kolları sıvamak',
    scene: 'Meydanı onarmak için herkes kolları sıvadı.',
    situation: 'Usta, yeni salıncağı yapmak için hemen işe girişti.',
    meaning: 'Bir işe girişmek',
  ),
  (
    idiom: 'dil dökmek',
    scene: 'Oyuna katılsın diye arkadaşına uzun uzun dil döktü.',
    situation: 'Çocuk, babasını ikna etmek için güzel sözler söyledi.',
    meaning: 'İkna etmeye çalışmak',
  ),
  (
    idiom: 'kulak asmamak',
    scene: 'Hakem uyardı ama oyuncu hiç kulak asmadı.',
    situation: 'Çırak, ustasının öğüdüne hiç önem vermedi.',
    meaning: 'Söylenene önem vermemek',
  ),
  (
    idiom: 'taş kesilmek',
    scene: 'Sisi karşısında gören nöbetçi taş kesildi.',
    situation: 'Okçu, şaşkınlıktan olduğu yerde donup kaldı.',
    meaning: 'Şaşkınlıktan donup kalmak',
  ),
];

Question _idiomMeaning(Random r) {
  final entry = _pick(r, _idioms);
  return _words(
    r,
    scene: entry.scene,
    prompt: '“${_capital(entry.idiom)}” ne demektir?',
    answer: entry.meaning,
    traps: _others(r, _idioms, entry, (e) => e.meaning),
    hint: 'Sözcüklere tek tek bakma. Bu cümlede ne olmuş, onu düşün.',
    solution: '“${_capital(entry.idiom)}” deyiminin anlamı budur.',
  );
}

Question _idiomForSituation(Random r) {
  final entry = _pick(r, _idioms);
  return _words(
    r,
    scene: entry.situation,
    prompt: 'Bunu hangi deyim anlatır?',
    answer: _capital(entry.idiom),
    traps: _others(r, _idioms, entry, (e) => _capital(e.idiom)),
    hint: 'Cümledeki duyguyu ya da davranışı bul, sonra deyimleri dene.',
    solution: 'Anlamı: ${_small(entry.meaning)}.',
  );
}

/// Idioms built on the same word, so only the meaning can tell them apart.
const _similar = [
  (
    scene: 'Nöbetçi, geç kalan askeri gördü ama görmemiş gibi yaptı.',
    answer: 'Göz yumdu',
    traps: ['Göz kulak oldu', 'Gözden düştü', 'Göz attı'],
    why: 'Göz yummak, bir kusuru görmezden gelmektir.',
  ),
  (
    scene: 'Kâşif, haritaya kısaca ve ayrıntıya girmeden baktı.',
    answer: 'Göz attı',
    traps: ['Göz yumdu', 'Göz koydu', 'Gözden düştü'],
    why: 'Göz atmak, kısaca bakmaktır.',
  ),
  (
    scene:
        'Haberci asıl söyleyeceğini bir türlü söylemedi, hep başka şeylerden '
        'söz etti.',
    answer: 'Lafı dolandırdı',
    traps: ['Laf taşıdı', 'Lafa tuttu', 'Laf dinledi'],
    why: 'Lafı dolandırmak, söyleyeceğini açıkça söylememektir.',
  ),
  (
    scene: 'Aşçı, sürprizi soran herkese karşı sustu ve sırrı sakladı.',
    answer: 'Ağzını sıkı tuttu',
    traps: ['Ağzı açık kaldı', 'Ağız aradı', 'Ağzı kulaklarına vardı'],
    why: 'Ağzını sıkı tutmak, sır saklamaktır.',
  ),
  (
    scene: 'İki arkadaş küsmüştü. Meddah onları barıştırdı.',
    answer: 'Aralarını buldu',
    traps: ['Aralarını açtı', 'Ara verdi', 'Arada kaldı'],
    why: 'Aralarını bulmak, küsleri barıştırmaktır.',
  ),
  (
    scene: 'Demirci, köprüyü yetiştirmek için var gücüyle çalıştı.',
    answer: 'Canını dişine taktı',
    traps: ['Canı sıkıldı', 'Canı yandı', 'Can kulağıyla dinledi'],
    why: 'Canını dişine takmak, bütün gücüyle çalışmaktır.',
  ),
  (
    scene: 'Köylüler, masalın her sözünü büyük bir dikkatle dinledi.',
    answer: 'Can kulağıyla dinledi',
    traps: ['Kulak asmadı', 'Kulak misafiri oldu', 'Kulağı çınladı'],
    why: 'Can kulağıyla dinlemek, çok dikkatli dinlemektir.',
  ),
  (
    scene: 'Çırak bütün gün uğraştı ama emeği hiçbir işe yaramadı.',
    answer: 'Havanda su dövdü',
    traps: ['Ağzı sulandı', 'Suya sabuna dokunmadı', 'Baltayı taşa vurdu'],
    why: 'Havanda su dövmek, boşuna uğraşmaktır.',
  ),
];

Question _similarIdioms(Random r) {
  final entry = _pick(r, _similar);
  return _words(
    r,
    scene: entry.scene,
    prompt: 'Hangi deyim bu durumu anlatır?',
    answer: entry.answer,
    traps: entry.traps,
    hint: 'Her deyimi cümlenin yerine koy. Hangisi olanı tam anlatıyor?',
    solution: entry.why,
  );
}

// ---- Synonyms, antonyms and homonyms ----

const _synonyms = [
  ('armağan', 'hediye'),
  ('öykü', 'hikâye'),
  ('yanıt', 'cevap'),
  ('anı', 'hatıra'),
  ('konuk', 'misafir'),
  ('okul', 'mektep'),
  ('sözcük', 'kelime'),
  ('yıl', 'sene'),
  ('siyah', 'kara'),
  ('beyaz', 'ak'),
  ('doktor', 'hekim'),
  ('güz', 'sonbahar'),
];

Question _synonym(Random r) {
  final entry = _pick(r, _synonyms);
  return _words(
    r,
    scene:
        'Meydandaki tabelada “${entry.$1}” yazıyor. Haberci aynı anlama gelen '
        'öteki sözcüğü unutmuş.',
    prompt: '“${_capital(entry.$1)}” ile eş anlamlı olan hangisi?',
    answer: entry.$2,
    traps: _others(r, _synonyms, entry, (e) => e.$2),
    hint: 'Eş anlamlı sözcükler birbirinin yerine kullanılabilir.',
    solution: '“${_capital(entry.$1)}” ve “${entry.$2}” aynı anlama gelir.',
  );
}

const _antonyms = [
  (
    word: 'cömert',
    scene: 'Meydandaki fırıncı çok cömert.',
    answer: 'cimri',
    traps: ['eli açık', 'kibar', 'yardımsever'],
  ),
  (
    word: 'cesur',
    scene: 'Cesur oyuncu en öne geçti.',
    answer: 'korkak',
    traps: ['yürekli', 'güçlü', 'hızlı'],
  ),
  (
    word: 'çalışkan',
    scene: 'Çalışkan çırak erkenden uyandı.',
    answer: 'tembel',
    traps: ['gayretli', 'akıllı', 'neşeli'],
  ),
  (
    word: 'kalabalık',
    scene: 'Meydan sabahtan beri kalabalık.',
    answer: 'tenha',
    traps: ['gürültülü', 'geniş', 'dolu'],
  ),
  (
    word: 'taze',
    scene: 'Sepette taze ekmek var.',
    answer: 'bayat',
    traps: ['sıcak', 'yeni', 'lezzetli'],
  ),
  (
    word: 'derin',
    scene: 'Köprünün altındaki su derin.',
    answer: 'sığ',
    traps: ['geniş', 'soğuk', 'uzun'],
  ),
  (
    word: 'karmaşık',
    scene: 'Oyunun kuralları karmaşık.',
    answer: 'basit',
    traps: ['karışık', 'uzun', 'eski'],
  ),
  (
    word: 'usta',
    scene: 'Topaçta usta bir oyuncu arıyoruz.',
    answer: 'acemi',
    traps: ['becerikli', 'yaşlı', 'hünerli'],
  ),
];

Question _antonym(Random r) {
  final entry = _pick(r, _antonyms);
  return _words(
    r,
    scene: entry.scene,
    prompt: '“${_capital(entry.word)}” sözcüğünün zıt anlamlısı hangisi?',
    answer: entry.answer,
    traps: entry.traps,
    hint: 'Zıt anlam, tam tersi demektir. Benzer anlamlılara aldanma.',
    solution: '“${_capital(entry.word)}” ile “${entry.answer}” zıt anlamlıdır.',
  );
}

const _homonyms = [
  (
    clue: 'Hem bir sayı hem de başının ön tarafı.',
    answer: 'yüz',
    traps: ['bin', 'alın', 'kol'],
  ),
  (
    clue: 'Hem binilen bir hayvan hem de “fırlat” demek.',
    answer: 'at',
    traps: ['tay', 'tut', 'deve'],
  ),
  (
    clue: 'Hem sıcak içilir hem de küçük bir akarsu.',
    answer: 'çay',
    traps: ['süt', 'dere', 'ırmak'],
  ),
  (
    clue: 'Hem bir çiçek hem de “kahkaha at” demek.',
    answer: 'gül',
    traps: ['lale', 'koş', 'papatya'],
  ),
  (
    clue: 'Hem bir kuş hem de “toprağı aç” demek.',
    answer: 'kaz',
    traps: ['ördek', 'kuğu', 'ek'],
  ),
  (
    clue: 'Hem yılın bir ayı hem de üstünde yemek pişer.',
    answer: 'ocak',
    traps: ['mart', 'fırın', 'tencere'],
  ),
  (
    clue: 'Hem bir mevsim hem de “kaleminle not al” demek.',
    answer: 'yaz',
    traps: ['kış', 'çiz', 'oku'],
  ),
  (
    clue: 'Hem gökten buz olarak yağar hem de “boş” sözcüğünün zıddı.',
    answer: 'dolu',
    traps: ['kar', 'yağmur', 'geniş'],
  ),
];

Question _homonym(Random r) {
  final entry = _pick(r, _homonyms);
  return _words(
    r,
    scene: 'Oyun tahtasında bir ipucu var: “${entry.clue}”',
    prompt: 'İki anlama da uyan sözcük hangisi?',
    answer: entry.answer,
    traps: entry.traps,
    hint: 'İki yarıya da uymalı. Yalnızca birine uyan sözcük tuzaktır.',
    solution:
        'Yazılışı aynı, anlamı farklı olan böyle sözcüklere eş sesli denir.',
  );
}

// ---- Spelling and punctuation ----

const _sentences = [
  ('Topu kim sakladı', 'Soru işareti'),
  ('Oyun saat kaçta başlayacak', 'Soru işareti'),
  ('Hangi takım birinci oldu', 'Soru işareti'),
  ('Çocuklar meydanda toplandı', 'Nokta'),
  ('Salıncak ağacın altında duruyor', 'Nokta'),
  ('Oyun iki kişiyle oynanır', 'Nokta'),
  ('Yaşasın, kazandık', 'Ünlem işareti'),
  ('Eyvah, ip koptu', 'Ünlem işareti'),
  ('Hey, durun', 'Ünlem işareti'),
];

const _marks = ['Nokta', 'Soru işareti', 'Ünlem işareti', 'Virgül'];

Question _punctuation(Random r) {
  final entry = _pick(r, _sentences);
  return _words(
    r,
    scene: 'Sis, tabelanın sonundaki işareti silmiş: “${entry.$1} ( )”',
    prompt: 'Sona hangi işaret gelmeli?',
    answer: entry.$2,
    traps: [
      for (final mark in _marks)
        if (mark != entry.$2) mark,
    ],
    hint:
        'Cümle bir şey mi soruyor, bir duyguyu mu haykırıyor, bilgi mi '
        'veriyor?',
    solution: switch (entry.$2) {
      'Soru işareti' => 'Soru soran cümlenin sonuna soru işareti gelir.',
      'Nokta' => 'Bilgi veren, tamamlanmış cümlenin sonuna nokta gelir.',
      _ => 'Sevinç, korku, seslenme anlatan cümlenin sonuna ünlem gelir.',
    },
  );
}

const _spellings = [
  ('herkes', ['herkez', 'her kes', 'herkeş']),
  ('yalnız', ['yanlız', 'yalınız', 'yannız']),
  ('yanlış', ['yalnış', 'yannış', 'yanlıs']),
  ('birçok', ['bir çok', 'birçog', 'pirçok']),
  ('hiçbir', ['hiç bir', 'hiçbi', 'hiçpir']),
  ('kılavuz', ['klavuz', 'kılavus', 'kilavuz']),
  ('sürpriz', ['süpriz', 'sürpiriz', 'süprüz']),
  ('eşofman', ['eşortman', 'aşofman', 'eşofmen']),
  ('orijinal', ['orjinal', 'orijinel', 'oricinal']),
  ('şoför', ['şöför', 'şöfor', 'şofer']),
];

Question _spelling(Random r) {
  final entry = _pick(r, _spellings);
  return _words(
    r,
    scene:
        'Haberci aynı sözcüğü dört ayrı levhaya yazmış. Yalnızca biri '
        'doğru.',
    prompt: 'Hangisi doğru yazılmış?',
    answer: entry.$1,
    traps: entry.$2,
    hint:
        'Sözcüğü yavaşça, hece hece söyle. Bitişik mi, ayrı mı, onu da '
        'düşün.',
    solution: 'Doğru yazılışı “${entry.$1}”.',
  );
}

const _blanks = [
  (
    sentence: '… oyuna katılır mısın?',
    answer: 'Sen de',
    traps: ['Sende', 'Sen te', 'Sen’de'],
    why: '“Dahi” anlamındaki de ayrı yazılır.',
  ),
  (
    sentence: 'Ali geldi, … geldi.',
    answer: 'Ayşe de',
    traps: ['Ayşede', 'Ayşe te', 'Ayşe’de'],
    why: '“Dahi” anlamındaki de ayrı yazılır.',
  ),
  (
    sentence: 'Kayıp top dünden beri … duruyor.',
    answer: 'sende',
    traps: ['sen de', 'sen’de', 'sente'],
    why: 'Bulunma bildiren -de bitişik yazılır.',
  ),
  (
    sentence: 'İpler … duruyor.',
    answer: 'çantada',
    traps: ['çanta da', 'çanta’da', 'çantata'],
    why: 'Bulunma bildiren -da bitişik yazılır.',
  ),
  (
    sentence: 'Meydanda oyun …?',
    answer: 'başladı mı',
    traps: ['başladımı', 'başladı’mı', 'başla dımı'],
    why: 'Soru eki mı ayrı yazılır.',
  ),
  (
    sentence: 'Bu oyunu …?',
    answer: 'sevdin mi',
    traps: ['sevdinmi', 'sevdin’mi', 'sev dinmi'],
    why: 'Soru eki mi ayrı yazılır.',
  ),
  (
    sentence: '… yarışma yarınmış.',
    answer: 'Duydum ki',
    traps: ['Duydumki', 'Duydum’ki', 'Duy dumki'],
    why: 'Bağlaç olan ki ayrı yazılır.',
  ),
  (
    sentence: '… bayrak dalgalanıyor.',
    answer: 'Kaledeki',
    traps: ['Kalede ki', 'Kale deki', 'Kalede’ki'],
    why: 'Yer bildiren sözcüğe gelen -ki bitişik yazılır.',
  ),
];

Question _suffixes(Random r) {
  final entry = _pick(r, _blanks);
  return _words(
    r,
    scene: 'Mektubun bir yeri sislenmiş: “${entry.sentence}”',
    prompt: 'Boşluğa hangisi gelmeli?',
    answer: entry.answer,
    traps: entry.traps,
    hint:
        'Eki cümleden çıkar. Cümle bozulmuyorsa ayrı yazılır. Soru eki her '
        'zaman ayrıdır.',
    solution: entry.why,
  );
}

// ---- Gate riddle ----

const _riddles = [
  (
    clue: 'Güneşte peşinden gelirim, karanlıkta kaybolurum.',
    answer: 'gölge',
    traps: ['rüzgâr', 'yıldız', 'yankı'],
  ),
  (
    clue: 'Dağa seslenirsin, seni taklit ederim. Ağzım yok ama konuşurum.',
    answer: 'yankı',
    traps: ['rüzgâr', 'gölge', 'nehir'],
  ),
  (
    clue: 'Yapraklarım var ama ağaç değilim. Konuşmam ama çok şey anlatırım.',
    answer: 'kitap',
    traps: ['çiçek', 'orman', 'davul'],
  ),
  (
    clue: 'Üstümde dağlar var ama taş yok, nehirler var ama su yok.',
    answer: 'harita',
    traps: ['deniz', 'bulut', 'ova'],
  ),
  (
    clue: 'Saklarsan yaşarım, herkese anlatırsan yok olurum.',
    answer: 'sır',
    traps: ['masal', 'şarkı', 'haber'],
  ),
  (
    clue: 'Senindir ama senden çok başkaları söyler.',
    answer: 'adın',
    traps: ['gölgen', 'evin', 'sancağın'],
  ),
  (
    clue:
        'Yerimden kımıldamam ama seni hem yukarı çıkarırım hem aşağı '
        'indiririm.',
    answer: 'merdiven',
    traps: ['köprü', 'kapı', 'kuş'],
  ),
];

Question _riddle(Random r) {
  final entry = _pick(r, _riddles);
  return _words(
    r,
    scene: 'Unutturan fısıldıyor: “${entry.clue}”',
    prompt: 'Ben kimim?',
    answer: entry.answer,
    traps: entry.traps,
    hint: 'Her şıkkı bilmecenin bütün cümlelerinde dene.',
    solution: 'Bilmecenin her cümlesi buna uyuyor.',
  );
}

// ---- Helpers ----

T _pick<T>(Random r, List<T> items) => items[r.nextInt(items.length)];

/// Three answers taken from the other entries.
List<String> _others<T>(
  Random r,
  List<T> all,
  T entry,
  String Function(T) read,
) =>
    ([...all]
          ..remove(entry)
          ..shuffle(r))
        .take(3)
        .map(read)
        .toList();

Question _words(
  Random r, {
  required String scene,
  required String prompt,
  required String answer,
  required List<String> traps,
  required String hint,
  required String solution,
}) => Question(
  scene: scene,
  prompt: prompt,
  answer: answer,
  choices: [answer, ...traps]..shuffle(r),
  hint: hint,
  solution: solution,
);

/// Turkish casing: i becomes İ, and İ becomes i.
String _capital(String text) {
  final first = text[0] == 'i' ? 'İ' : text[0].toUpperCase();
  return first + text.substring(1);
}

String _small(String text) {
  final first = switch (text[0]) {
    'İ' => 'i',
    'I' => 'ı',
    final other => other.toLowerCase(),
  };
  return first + text.substring(1);
}
