import 'dart:math';

import '../domain/question.dart';
import 'pickers.dart';

/// The second castle of Sözvadi. Every question is a draft waiting for teacher
/// approval.
final feelingCastle = Castle(
  id: 'turkish5-feeling-garden',
  grade: 5,
  map: 'feelings',
  name: 'Duygu Bahçesi',
  region: 'Sözvadi',
  unit: 'Duygularımı Tanıyorum',
  before:
      'Bahçedekiler ne hissettiğini unutmuş Komutanım. Biri ağlıyor ama '
      'niçin ağladığını bilmiyor.',
  after:
      'Bahçe yeniden gülüyor Komutanım! Ben de çok… mutluyum. Evet, adı buydu!',
  templates: [
    QuestionTemplate(
      id: 'feeling-easy',
      topic: 'Duygular ve nedenleri',
      difficulty: Difficulty.easy,
      build: _feeling,
    ),
    QuestionTemplate(
      id: 'feeling-medium',
      topic: 'Duygular ve nedenleri',
      difficulty: Difficulty.medium,
      build: _cause,
    ),
    QuestionTemplate(
      id: 'feeling-hard',
      topic: 'Duygular ve nedenleri',
      difficulty: Difficulty.hard,
      build: _connective,
    ),
    QuestionTemplate(
      id: 'feeling-match',
      topic: 'Duygular ve nedenleri',
      difficulty: Difficulty.easy,
      build: _matchFeelings,
    ),
    QuestionTemplate(
      id: 'figurative-easy',
      topic: 'Gerçek ve mecaz anlam',
      difficulty: Difficulty.easy,
      build: _figurativeMeaning,
      notes: [
        for (final e in _figurative)
          (word: _figure(e.word), meaning: '${capital(e.answer)}. ${e.scene}'),
      ],
    ),
    QuestionTemplate(
      id: 'figurative-medium',
      topic: 'Gerçek ve mecaz anlam',
      difficulty: Difficulty.medium,
      build: _spotFigurative,
    ),
    QuestionTemplate(
      id: 'figurative-hard',
      topic: 'Gerçek ve mecaz anlam',
      difficulty: Difficulty.hard,
      build: _simile,
    ),
    QuestionTemplate(
      id: 'text-easy',
      topic: 'Okuduğunu anlama',
      difficulty: Difficulty.easy,
      build: _detail,
    ),
    QuestionTemplate(
      id: 'text-medium',
      topic: 'Okuduğunu anlama',
      difficulty: Difficulty.medium,
      build: _mainIdea,
    ),
    QuestionTemplate(
      id: 'text-hard',
      topic: 'Okuduğunu anlama',
      difficulty: Difficulty.hard,
      build: _inference,
    ),
    QuestionTemplate(
      id: 'text-order',
      topic: 'Okuduğunu anlama',
      difficulty: Difficulty.medium,
      build: _orderEvents,
    ),
  ],
  riddle: _riddle,
);

// ---- Feelings and their causes ----

/// Each situation fits one feeling only, and its traps are clearly different.
const _feelings = [
  (
    scene: 'Zeynep, uzun zamandır beklediği mektubu alınca havalara uçtu.',
    answer: 'sevinç',
    traps: ['korku', 'öfke', 'utanma'],
  ),
  (
    scene: 'Kerem, oyuncağı izinsiz alınıp kırılınca yumruklarını sıktı.',
    answer: 'öfke',
    traps: ['sevinç', 'özlem', 'gurur'],
  ),
  (
    scene: 'Karanlık mağaradan ses gelince Ece’nin elleri titredi.',
    answer: 'korku',
    traps: ['gurur', 'özlem', 'sevinç'],
  ),
  (
    scene: 'Can, uzaktaki dedesinin fotoğrafına bakıp onu görmek istedi.',
    answer: 'özlem',
    traps: ['öfke', 'korku', 'utanma'],
  ),
  (
    scene: 'Elif, yalanı ortaya çıkınca kızardı ve başını öne eğdi.',
    answer: 'utanma',
    traps: ['gurur', 'sevinç', 'özlem'],
  ),
  (
    scene: 'Deniz, haftalarca çalışıp köprüyü bitirince “Başardım!” dedi.',
    answer: 'gurur',
    traps: ['korku', 'utanma', 'özlem'],
  ),
  (
    scene: 'Kapıyı açan Mert, hiç beklemediği bir anda ağabeyini gördü.',
    answer: 'şaşkınlık',
    traps: ['öfke', 'utanma', 'kıskançlık'],
  ),
  (
    scene:
        'Herkes kardeşinin ödülünü överken Sude, “Keşke benim olsaydı.” '
        'dedi.',
    answer: 'kıskançlık',
    traps: ['korku', 'şaşkınlık', 'gurur'],
  ),
  (
    scene: 'Ali, düştüğünde elinden tutan arkadaşına “İyi ki varsın.” dedi.',
    answer: 'minnet',
    traps: ['kıskançlık', 'öfke', 'korku'],
  ),
  (
    scene: 'Yarış bitmişti. Çok çalışan ama kaybeden Ada’nın umudu kırıldı.',
    answer: 'hayal kırıklığı',
    traps: ['minnet', 'gurur', 'kıskançlık'],
  ),
];

Question _feeling(Random r) {
  final entry = pick(r, _feelings);
  return wordQuestion(
    r,
    scene: entry.scene,
    prompt: 'Burada hangi duygu anlatılıyor?',
    answer: entry.answer,
    traps: entry.traps,
    hint: 'Kendini onun yerine koy. Aynı şey sana olsa ne hissederdin?',
    solution: 'Davranışı ve sözleri bu duyguyu gösteriyor.',
    effort: _feelings.indexOf(entry),
  );
}

const _causes = [
  (
    scene: 'Yağmur çok yağdığı için şenlik ertelendi.',
    question: 'Şenlik niçin ertelendi?',
    answer: 'Çok yağmur yağdı',
    traps: ['Kimse gelmedi', 'Davul kırıldı', 'Akşam oldu'],
  ),
  (
    scene: 'Nöbetçi bütün gece uyumadığından sabah esneyip durdu.',
    question: 'Nöbetçi niçin esniyor?',
    answer: 'Gece uyumadı',
    traps: ['Canı sıkıldı', 'Karnı acıktı', 'Hava soğudu'],
  ),
  (
    scene: 'Köprü onarılınca kervanlar yeniden gelmeye başladı.',
    question: 'Kervanlar niçin yeniden geliyor?',
    answer: 'Köprü onarıldı',
    traps: ['Pazar taşındı', 'Yol uzadı', 'Yaz bitti'],
  ),
  (
    scene: 'Ayşe kapıyı sessizce kapattı, çünkü kardeşi uyuyordu.',
    question: 'Ayşe niçin sessiz davrandı?',
    answer: 'Kardeşi uyuyordu',
    traps: ['Kapı bozuktu', 'Acelesi vardı', 'Saklanıyordu'],
  ),
  (
    scene: 'Bahçıvan fidanları her gün suladı. Bu yüzden hiçbiri kurumadı.',
    question: 'Fidanlar niçin kurumadı?',
    answer: 'Her gün sulandı',
    traps: ['Çok yağmur yağdı', 'Gölgede kaldı', 'Yeni dikildi'],
  ),
  (
    scene: 'Haberci yolu bilmediği için kaleye geç vardı.',
    question: 'Haberci niçin geç kaldı?',
    answer: 'Yolu bilmiyordu',
    traps: ['Atı yoruldu', 'Geç uyandı', 'Köprü kapalıydı'],
  ),
  (
    scene: 'Kandil sönünce çocuklar birbirine sokuldu.',
    question: 'Çocuklar niçin birbirine sokuldu?',
    answer: 'Kandil söndü',
    traps: ['Oyun başladı', 'Yemek hazırdı', 'Masal bitti'],
  ),
  (
    scene: 'Usta, çırağın emeğini görmediği için çırak küstü.',
    question: 'Çırak niçin küstü?',
    answer: 'Emeği görülmedi',
    traps: ['İşi bitmedi', 'Ustası gitti', 'Çok yoruldu'],
  ),
];

Question _cause(Random r) {
  final entry = pick(r, _causes);
  return wordQuestion(
    r,
    scene: entry.scene,
    prompt: entry.question,
    answer: entry.answer,
    traps: entry.traps,
    hint: 'Cümlede önce ne olmuş, sonra bunun yüzünden ne olmuş?',
    solution: 'Neden, sonuçtan önce gerçekleşen olaydır.',
    effort: _causes.indexOf(entry),
  );
}

const _connectives = [
  ('Çok yoruldum … dinlenmeden yürüdüm.', 'ama'),
  ('Şemsiyemi aldım … hava bulutluydu.', 'çünkü'),
  ('Anahtarı kaybettik, … içeri giremedik.', 'bu yüzden'),
  ('… erken gelirsen birlikte oynarız.', 'eğer'),
  ('Küçük bir kuştu … sesi bütün vadiyi dolduruyordu.', 'ama'),
  ('Komutan gülümsedi … bütün askerler dönmüştü.', 'çünkü'),
  ('Kar yolları kapattı, … okul tatil edildi.', 'bu yüzden'),
  ('… yağmur dinerse yola çıkacağız.', 'eğer'),
];

const _connectiveWords = ['ama', 'çünkü', 'bu yüzden', 'eğer'];

Question _connective(Random r) {
  final entry = pick(r, _connectives);
  final capitalised = entry.$1.startsWith('…');
  String shape(String word) => capitalised ? capital(word) : word;
  return wordQuestion(
    r,
    scene: 'Mektupta bir sözcük silinmiş: “${entry.$1}”',
    prompt: 'Boşluğa hangisi gelmeli?',
    answer: shape(entry.$2),
    traps: [
      for (final word in _connectiveWords)
        if (word != entry.$2) shape(word),
    ],
    hint:
        'İki bölüm birbirine ters mi, biri ötekinin nedeni mi, yoksa bir '
        'koşul mu var?',
    solution: switch (entry.$2) {
      'ama' => '“Ama”, birbirine ters düşen iki durumu bağlar.',
      'çünkü' => '“Çünkü”, ardından gelen bölümün neden olduğunu gösterir.',
      'eğer' => '“Eğer”, bir koşul bildirir.',
      _ => '“Bu yüzden”, ardından gelen bölümün sonuç olduğunu gösterir.',
    },
    effort: _connectives.indexOf(entry),
  );
}

// ---- Literal and figurative meaning ----

const _figurative = [
  (
    scene: 'Yeni komşumuz çok sıcak bir insan.',
    word: 'sıcak',
    answer: 'cana yakın',
    traps: ['ateşi çıkmış', 'terlemiş', 'kalın giyinmiş'],
  ),
  (
    scene: 'Haberi duyunca bize soğuk davrandı.',
    word: 'soğuk',
    answer: 'ilgisiz',
    traps: ['üşümüş', 'ıslak', 'hasta'],
  ),
  (
    scene: 'Arkadaşına ağır sözler söyledi.',
    word: 'ağır',
    answer: 'kırıcı',
    traps: ['kilolu', 'uzun', 'yavaş yazılmış'],
  ),
  (
    scene: 'Takımın en parlak oyuncusu o.',
    word: 'parlak',
    answer: 'çok başarılı',
    traps: ['ışık saçan', 'yeni yıkanmış', 'sarı giyinen'],
  ),
  (
    scene: 'Usta bu konuda çok derin bilgiye sahip.',
    word: 'derin',
    answer: 'geniş ve ayrıntılı',
    traps: ['suyun altında', 'eski', 'karanlık'],
  ),
  (
    scene: 'Masalcının tatlı bir dili var.',
    word: 'tatlı',
    answer: 'hoşa giden',
    traps: ['şekerli', 'ballı', 'yumuşak'],
  ),
  (
    scene: 'Bu acı haber köyü sarstı.',
    word: 'acı',
    answer: 'üzücü',
    traps: ['baharatlı', 'eski', 'kısa'],
  ),
  (
    scene: 'Keskin bir zekâsı var, her şeyi hemen kavrıyor.',
    word: 'keskin',
    answer: 'çabuk anlayan',
    traps: ['kesici', 'sivri', 'tehlikeli'],
  ),
];

String _figure(String word) => '${capital(word)} (mecaz)';

Question _figurativeMeaning(Random r) {
  final entry = pick(r, _figurative);
  return wordQuestion(
    r,
    scene: entry.scene,
    prompt: '“${capital(entry.word)}” burada ne anlama geliyor?',
    answer: entry.answer,
    traps: entry.traps,
    hint: 'Sözcük burada ilk akla gelen anlamıyla kullanılmamış.',
    solution: 'Sözcük mecaz, yani benzetme yoluyla kazandığı anlamdadır.',
    effort: _figurative.indexOf(entry),
    word: _figure(entry.word),
  );
}

const _spots = [
  ('ağır', 'ağır söz', ['ağır taş', 'ağır çanta', 'ağır kapı']),
  ('sıcak', 'sıcak karşılama', ['sıcak çorba', 'sıcak su', 'sıcak fırın']),
  ('kırmak', 'kalbini kırmak', ['camı kırmak', 'dalı kırmak', 'ceviz kırmak']),
  ('ince', 'ince düşünce', ['ince ip', 'ince dal', 'ince kitap']),
  ('boş', 'boş söz', ['boş kova', 'boş oda', 'boş bardak']),
  (
    'karanlık',
    'karanlık işler',
    ['karanlık oda', 'karanlık gece', 'karanlık mağara'],
  ),
  ('yanmak', 'içi yanmak', ['odun yanmak', 'mum yanmak', 'kâğıt yanmak']),
  ('sert', 'sert bakış', ['sert tahta', 'sert ekmek', 'sert zemin']),
];

Question _spotFigurative(Random r) {
  final entry = pick(r, _spots);
  return wordQuestion(
    r,
    scene:
        'Dört çiçeğin üstünde “${entry.$1}” sözcüğü var. Yalnızca birinde '
        'mecaz anlamda kullanılmış.',
    prompt: 'Mecaz anlam hangisinde?',
    answer: entry.$2,
    traps: entry.$3,
    hint: 'Hangisini elinle tutamaz ya da gözünle göremezsin?',
    solution: '“${capital(entry.$2)}” sözünde gerçek anlam yoktur.',
    effort: _spots.indexOf(entry),
  );
}

const _similes = [
  (
    scene: 'Nöbetçi, sabaha kadar ağaç gibi dimdik durdu.',
    answer: 'dik duruşu',
    traps: ['yeşil giysisi', 'uzun boyu', 'yaprakları'],
  ),
  (
    scene: 'Haberci rüzgâr gibi koşup mektubu yetiştirdi.',
    answer: 'hızı',
    traps: ['soğukluğu', 'sesi', 'görünmezliği'],
  ),
  (
    scene: 'Kardeşimin elleri buz gibiydi.',
    answer: 'soğukluğu',
    traps: ['parlaklığı', 'sertliği', 'kayganlığı'],
  ),
  (
    scene: 'Komutan aslan gibi yürekliydi.',
    answer: 'cesareti',
    traps: ['yelesi', 'sesi', 'açlığı'],
  ),
  (
    scene: 'Çırak, ustasının anlattıklarını sünger gibi çekti.',
    answer: 'çabuk öğrenmesi',
    traps: ['ıslak olması', 'yumuşak olması', 'sessiz olması'],
  ),
  (
    scene: 'Bahçe, sis kalkınca gelin gibi süslendi.',
    answer: 'güzelliği',
    traps: ['kalabalığı', 'sessizliği', 'uzaklığı'],
  ),
  (
    scene: 'Dedem bana sırlarını açtı, kuyu gibi sustum.',
    answer: 'sır saklaması',
    traps: ['derin olması', 'karanlık olması', 'su vermesi'],
  ),
  (
    scene: 'Karınca gibi çalışan köylüler ambarı bir günde doldurdu.',
    answer: 'çalışkanlığı',
    traps: ['küçüklüğü', 'rengi', 'yuvası'],
  ),
];

Question _simile(Random r) {
  final entry = pick(r, _similes);
  return wordQuestion(
    r,
    scene: entry.scene,
    prompt: 'Benzetme hangi özellik için yapılmış?',
    answer: entry.answer,
    traps: entry.traps,
    hint: '“Gibi” sözcüğünün iki yanındakilerin ortak yönü ne?',
    solution: 'Bu cümlede iki varlığın ortak yönü budur.',
    effort: _similes.indexOf(entry),
  );
}

// ---- Understanding a text ----

Question _detail(Random r) {
  final people = ([
    ...['Elif', 'Kerem', 'Zeynep', 'Can', 'Ada', 'Mert'],
  ]..shuffle(r));
  final places = ([
    ...['bahçede', 'köprüde', 'meydanda', 'ambarda', 'kulede'],
  ]..shuffle(r));
  final things = ([
    ...['bir mektup', 'bir kandil', 'bir anahtar', 'bir düdük', 'bir harita'],
  ]..shuffle(r));
  final asked = r.nextInt(3);
  final (prompt, answer, traps) = switch (asked) {
    0 => ('Eşyayı kim buldu?', people[0], [people[1], people[2], people[3]]),
    1 => ('Eşya nerede bulundu?', places[0], [places[1], places[2], places[3]]),
    _ => (
      '${people[0]} ne buldu?',
      things[0],
      [things[1], things[2], things[3]],
    ),
  };
  return wordQuestion(
    r,
    scene:
        '${people[1]} ${places[1]} beklerken ${people[0]} ${places[0]} '
        '${things[0]} buldu. Onu hemen ${people[2]} ile paylaştı.',
    prompt: prompt,
    answer: answer,
    traps: traps,
    hint: 'Metni bir kez daha oku. Kim, nerede, ne yapmış?',
    solution: '${people[0]}, ${places[0]} ${things[0]} buldu.',
    effort: asked,
  );
}

const _ideas = [
  (
    scene:
        'Ece tek başına kütüğü kaldıramadı. Üç arkadaşı gelince kütük kolayca '
        'kalktı.',
    answer: 'Birlikte iş kolaylaşır',
    traps: ['Kütükler ağırdır', 'Yalnız kalmak iyidir', 'Orman tehlikelidir'],
  ),
  (
    scene:
        'Can yanlış yaptığını söyledi ve özür diledi. Arkadaşı ona daha çok '
        'güvendi.',
    answer: 'Dürüstlük güven kazandırır',
    traps: ['Herkes yanlış yapar', 'Özür dilemek zordur', 'Arkadaş az olmalı'],
  ),
  (
    scene:
        'Mert ilk gün düştü, ikinci gün sendeledi. Bir hafta sonra ata '
        'biniyordu.',
    answer: 'Vazgeçmeyen başarır',
    traps: ['Atlar hızlıdır', 'Düşmek acıtır', 'Bir hafta uzundur'],
  ),
  (
    scene:
        'Ada konuşan arkadaşının sözünü kesmedi. Sonunda onun niçin üzüldüğünü '
        'anladı.',
    answer: 'Dinlemek anlamayı sağlar',
    traps: ['Çok konuşmak iyidir', 'Üzülmek yanlıştır', 'Susmak kolaydır'],
  ),
  (
    scene: 'Köylüler suyu boşa akıttı. Yaz gelince kuyuda su kalmadı.',
    answer: 'Kaynaklar özenli kullanılmalı',
    traps: ['Yaz sıcak geçer', 'Kuyular derindir', 'Su her yerde bulunur'],
  ),
  (
    scene: 'Elif korktuğunu annesine anlattı. Anlatınca korkusu hafifledi.',
    answer: 'Duyguları paylaşmak rahatlatır',
    traps: ['Korkmak ayıptır', 'Anneler korkmaz', 'Geceler karanlıktır'],
  ),
  (
    scene: 'Kerem işini son güne bıraktı. Acele edince her şeyi karıştırdı.',
    answer: 'İşler ertelenmemeli',
    traps: ['Son gün eğlencelidir', 'Acele etmek iyidir', 'İşler hep zordur'],
  ),
  (
    scene:
        'Farklı sesler çıkaran çalgılar bir araya gelince güzel bir ezgi '
        'oluştu.',
    answer: 'Farklılıklar bir zenginliktir',
    traps: ['Müzik gürültüdür', 'Çalgılar pahalıdır', 'Herkes aynı olmalı'],
  ),
];

Question _mainIdea(Random r) {
  final entry = pick(r, _ideas);
  return wordQuestion(
    r,
    scene: entry.scene,
    prompt: 'Bu metin en çok neyi anlatıyor?',
    answer: entry.answer,
    traps: entry.traps,
    hint: 'Olayın bize verdiği dersi düşün, küçük ayrıntıları değil.',
    solution: 'Ana fikir, metnin bize vermek istediği düşüncedir.',
    effort: _ideas.indexOf(entry),
  );
}

const _inferences = [
  (
    scene:
        'Meydandaki herkes şemsiyesini açmıştı. Çocuklar su birikintilerinde '
        'zıplıyordu.',
    prompt: 'Hava nasıldır?',
    answer: 'yağmurlu',
    traps: ['güneşli', 'rüzgârlı', 'karlı'],
  ),
  (
    scene:
        'Ağaçlar yapraklarını dökmüş, okullar yeni açılmıştı. Leylekler çoktan '
        'gitmişti.',
    prompt: 'Hangi mevsim anlatılıyor?',
    answer: 'sonbahar',
    traps: ['ilkbahar', 'yaz', 'kış'],
  ),
  (
    scene: 'Önlüğündeki unu silkeledi, tezgâha sıcak somunları dizdi.',
    prompt: 'Bu kişinin mesleği nedir?',
    answer: 'fırıncı',
    traps: ['terzi', 'demirci', 'bahçıvan'],
  ),
  (
    scene:
        'Sude bavulunu kapattı, evin anahtarını komşusuna verdi, çiçekleri '
        'ona emanet etti.',
    prompt: 'Sude ne yapmak üzere?',
    answer: 'yolculuğa çıkmak',
    traps: ['uyumak', 'misafir ağırlamak', 'evi boyamak'],
  ),
  (
    scene:
        'Herkes fısıltıyla konuşuyor, raflardan kitap seçip masalara '
        'oturuyordu.',
    prompt: 'Burası neresidir?',
    answer: 'kütüphane',
    traps: ['pazar yeri', 'stadyum', 'fırın'],
  ),
  (
    scene: 'Horozlar öttü, ufuk kızardı, fırından ilk duman yükseldi.',
    prompt: 'Günün hangi vakti?',
    answer: 'sabah',
    traps: ['öğle', 'akşam', 'gece yarısı'],
  ),
  (
    scene:
        'Ali kapıda bekledi, saatine üç kez baktı, bir ileri bir geri '
        'yürüdü.',
    prompt: 'Ali için ne söylenebilir?',
    answer: 'sabırsızlanıyor',
    traps: ['uykusu gelmiş', 'karnı tok', 'çok eğleniyor'],
  ),
  (
    scene:
        'Pastada on mum vardı. Can hepsini bir solukta üfledi, arkadaşları '
        'alkışladı.',
    prompt: 'Ne kutlanıyor?',
    answer: 'doğum günü',
    traps: ['yılbaşı', 'hasat', 'mezuniyet'],
  ),
];

Question _inference(Random r) {
  final entry = pick(r, _inferences);
  return wordQuestion(
    r,
    scene: entry.scene,
    prompt: entry.prompt,
    answer: entry.answer,
    traps: entry.traps,
    hint: 'Metinde doğrudan yazmıyor. İpuçlarını birleştir.',
    solution: 'Metindeki ipuçlarının hepsi bunu gösteriyor.',
    effort: _inferences.indexOf(entry),
  );
}

// ---- Arranging feelings and events ----

const _signs = [
  ('Ağız kulaklarda', 'sevinç'),
  ('Yumruklar sıkılı', 'öfke'),
  ('Eller titriyor', 'korku'),
  ('Yanaklar kızarmış', 'utanma'),
  ('Gözler yaşlı', 'üzüntü'),
  ('Ağzı açık kalmış', 'şaşkınlık'),
];

Question _matchFeelings(Random r) {
  final picked = ([..._signs]..shuffle(r)).take(3);
  final pairs = {for (final (sign, feeling) in picked) sign: feeling};
  return Question.arrange(
    scene: 'Bahçedeki heykeller duygularını unutmuş.',
    prompt: 'Her heykele duygusunu ver.',
    pairs: pairs,
    shuffled: pairs.values.toList()..shuffle(r),
    hint: 'Yüzünü ve ellerini aynı şekle sok. Ne hissediyorsun?',
    solution: 'Yüzümüz ve ellerimiz çoğu zaman duygumuzu ele verir.',
  );
}

const _events = [
  ['Tohum ekildi', 'Filiz çıktı', 'Çiçek açtı', 'Meyve oldu'],
  ['Davet geldi', 'Hazırlandılar', 'Yola çıktılar', 'Şenliğe vardılar'],
  ['Bulutlar toplandı', 'Yağmur başladı', 'Yağmur dindi', 'Gökkuşağı çıktı'],
  ['Top kayboldu', 'Her yeri aradılar', 'Topu buldular', 'Oyun sürdü'],
  ['Odun toplandı', 'Ateş yakıldı', 'Çorba pişti', 'Çorba içildi'],
  ['Mektup yazıldı', 'Zarfa kondu', 'Yola çıktı', 'Sahibine ulaştı'],
  ['Küstüler', 'Konuştular', 'Barıştılar', 'Birlikte oynadılar'],
];

Question _orderEvents(Random r) {
  final events = pick(r, _events);
  return Question.arrange(
    scene: 'Masalın sayfaları karışmış. Olayları oluş sırasına koyalım.',
    prompt: 'Önce ne oldu, sonra ne oldu?',
    pairs: {for (final (i, event) in events.indexed) '${i + 1}': event},
    shuffled: [...events]..shuffle(r),
    hint: 'Hangisi olmadan ötekiler olamaz? Onunla başla.',
    solution: 'Her olay, kendinden öncekinin ardından gelir.',
    effort: _events.indexOf(events),
  );
}

// ---- Gate riddle ----

const _riddles = [
  (
    clue: 'Paylaşırsan çoğalırım, saklarsan solarım. Yüzde açan bir çiçeğim.',
    answer: 'gülümseme',
    traps: ['gözyaşı', 'uyku', 'öfke'],
  ),
  (
    clue: 'Gözden doğarım, yanaktan akarım. Hem sevinçte hem üzüntüde gelirim.',
    answer: 'gözyaşı',
    traps: ['yağmur', 'ter', 'gülümseme'],
  ),
  (
    clue: 'Gözün kapalıyken görürsün, uyanınca kaybedersin.',
    answer: 'rüya',
    traps: ['ayna', 'gölge', 'masal'],
  ),
  (
    clue: 'Karşıma geçen kendini görür. Ben kimseyi görmem.',
    answer: 'ayna',
    traps: ['pencere', 'resim', 'rüya'],
  ),
  (
    clue: 'Verirsen tutmalısın. Tutmazsan kırılırım ama elle tutulmam.',
    answer: 'söz',
    traps: ['cam', 'dal', 'ip'],
  ),
  (
    clue: 'Ne kadar uzağa gidersen o kadar büyürüm. Kavuşunca biterim.',
    answer: 'özlem',
    traps: ['gölge', 'korku', 'yol'],
  ),
  (
    clue: 'Göğsünde durmadan çalarım. Korkunca hızlanırım.',
    answer: 'kalp',
    traps: ['davul', 'saat', 'zil'],
  ),
];

Question _riddle(Random r) {
  final entry = pick(r, _riddles);
  return wordQuestion(
    r,
    scene: 'Unutturan fısıldıyor: “${entry.clue}”',
    prompt: 'Ben kimim?',
    answer: entry.answer,
    traps: entry.traps,
    hint: 'Her şıkkı bilmecenin bütün cümlelerinde dene.',
    solution: 'Bilmecenin her cümlesi buna uyuyor.',
  );
}
