import 'dart:math';

import '../domain/progress.dart';
import '../domain/question.dart';
import 'castles.dart';
import 'pickers.dart';

/// A chest hidden near a castle. It shows up on the land map once enough
/// regions around that castle are free.
class Chest {
  const Chest(this.castle, this.regions);

  final Castle castle;
  final int regions;

  String get id => '${castle.id}|$regions';

  /// Every castle hides two.
  static const hiding = [3, 6];

  bool isFound(Progress progress) =>
      progress.castle(castle.id).securedRegions >= regions;
}

List<Chest> chestsOf(int grade) => [
  for (final castle in castlesOf(grade))
    for (final regions in Chest.hiding) Chest(castle, regions),
];

/// Chests that can be opened today.
List<Chest> openChests(Progress progress, int today) => [
  for (final chest in chestsOf(progress.grade!))
    if (chest.isFound(progress) && progress.canTryChest(chest.id, today)) chest,
];

/// The writing on a chest, in the shape of a castle so that a single question
/// can be asked like any other. Every riddle is a draft waiting for teacher
/// approval.
Castle chestCastle(Chest chest) => Castle(
  id: chest.id,
  grade: chest.castle.grade,
  map: chest.castle.map,
  name: 'Gizli sandık',
  region: chest.castle.region,
  unit: 'Bilmece',
  templates: const [],
  before: '',
  after: '',
  riddle: (r) => _riddle(r, chest),
);

typedef _Riddle = (
  String text,
  String answer,
  String traps,
  String hint,
  String why,
);

/// Each chest keeps its own riddle, so all eight of a year are different.
Question _riddle(Random r, Chest chest) {
  final grade = chest.castle.grade;
  final all = grade <= 6 ? _younger : _older;
  final place = chestsOf(grade).indexWhere((c) => c.id == chest.id);
  final (text, answer, traps, hint, why) =
      all[(place + (grade.isEven ? 4 : 0)) % all.length];
  return wordQuestion(
    r,
    scene: 'Sandığın üstünde bir yazı var: “$text”',
    prompt: 'Kilidi hangisi açar?',
    answer: answer,
    traps: traps.split('|'),
    hint: hint,
    solution: why,
  );
}

/// Years five and six.
const List<_Riddle> _younger = [
  (
    'Hangi sayıyla çarpılırsam onu da kendime benzetirim.',
    '0',
    '1|2|10',
    'Birkaç sayıyla çarpıp dene. Sonuç hep aynı mı?',
    'Sıfırla çarpılan her sayı sıfır olur.',
  ),
  (
    'Cümlenin en sonunda dururum. Söz bitti derim ama ne sorarım ne de bağırırım.',
    'nokta',
    'virgül|soru işareti|ünlem işareti',
    'Düz bir cümlenin sonuna ne koyarız?',
    'Biten düz cümlenin sonuna nokta konur.',
  ),
  (
    'Karanlık bir torbada 3 kırmızı, 3 mavi top var. Aynı renkten iki topu '
        'kesin almak için en az kaç top çekmelisin?',
    '3',
    '2|4|6',
    'İlk iki top farklı renkte çıkarsa üçüncüsü ne olur?',
    'Yalnızca iki renk var. Üçüncü top mutlaka öncekilerden birine uyar.',
  ),
  (
    'Ne kadar çok paylaşılırsam o kadar çoğalırım. Kütüphaneler beni saklar.',
    'bilgi',
    'altın|ekmek|mum',
    'Öteki üçü paylaşılınca azalır mı?',
    'Bilgi paylaşılınca azalmaz, onu bilenlerin sayısı artar.',
  ),
  (
    'Bugün pazartesi. Üç gün sonrasının bir gün öncesiyim.',
    'çarşamba',
    'perşembe|salı|cuma',
    'Önce üç gün ileri git, sonra bir gün geri dön.',
    'Pazartesiden üç gün sonra perşembedir, bir gün öncesi çarşambadır.',
  ),
  (
    '2, 4, 8, 16 diye yürüyoruz. Sırada ben varım.',
    '32',
    '18|20|24',
    'Her sayı öncekinin kaç katı?',
    'Her sayı öncekinin iki katı: 16 × 2 = 32.',
  ),
  (
    'Ahırda 3 tavuk ve 2 koyun var. Ayaklarını say, kilidi aç.',
    '14',
    '10|12|20',
    'Tavuğun iki, koyunun dört ayağı var.',
    '3 × 2 + 2 × 4 = 14.',
  ),
  (
    'Eş anlamlım “misafir”. Kapını çalar, sofrana otururum.',
    'konuk',
    'komşu|yolcu|akraba',
    '“Misafir” sözcüğünün yerine hangisini koyabilirsin?',
    '“Konuk” ve “misafir” eş anlamlıdır.',
  ),
  (
    'Uzun kenarım 6, kısa kenarım 4 adım. Çevremde bir tur atan kaç adım yürür?',
    '20',
    '10|16|24',
    'Dikdörtgenin dört kenarını da yürümelisin.',
    '6 + 4 + 6 + 4 = 20.',
  ),
  (
    'Hangi sayıyı benimle çarparsan çarp, hiç değişmez.',
    '1',
    '0|2|10',
    'Çarpınca sayıyı olduğu gibi bırakan hangisi?',
    'Bir ile çarpılan sayı aynı kalır.',
  ),
  (
    'Üç köşem, üç kenarım var. İç açılarımın toplamı 180 derecedir.',
    'üçgen',
    'kare|beşgen|çember',
    'Köşelerini say.',
    'Üç köşeli şekil üçgendir.',
  ),
  (
    'Bir pastayı dört eşit parçaya böldüler. Ben onlardan yalnızca biriyim.',
    'çeyrek',
    'yarım|üçte bir|bütün',
    'Dört eşit parçadan birine ne denir?',
    'Dörtte bire çeyrek de denir.',
  ),
];

/// Years seven and eight.
const List<_Riddle> _older = [
  (
    'Sıfırdan küçüğüm. Kendimle çarpılınca 49 olurum.',
    '−7',
    '7|−9|−49',
    'İki negatif sayının çarpımı pozitiftir.',
    '(−7) × (−7) = 49.',
  ),
  (
    'Fiyatım 100 altındı. Önce %50 arttı, sonra yeni fiyatım %50 azaldı.',
    '75 altın',
    '100 altın|125 altın|50 altın',
    'İkinci yüzdeyi yeni fiyat üzerinden hesapla.',
    '100 altın 150 olur, 150 altının yarısı 75 altındır.',
  ),
  (
    '3 usta bir duvarı 6 günde örüyor. Aynı hızla çalışan 2 usta kaç günde örer?',
    '9',
    '4|8|12',
    'Tek usta kalsa bu iş kaç gün sürerdi?',
    'İş 3 × 6 = 18 usta günüdür. 18 ÷ 2 = 9.',
  ),
  (
    'Yüklemim sonda değildir, yerini değiştirmiştir. Şiirler beni sever.',
    'devrik cümle',
    'kurallı cümle|isim cümlesi|soru cümlesi',
    'Kurallı cümlede yüklem nerede durur?',
    'Yüklemi sonda olmayan cümleye devrik cümle denir.',
  ),
  (
    'İki katım ile üç katımın toplamı 35 eder.',
    '7',
    '5|14|35',
    'İki kat ile üç kat birlikte kaç kat eder?',
    'Toplam beş katımdır: 35 ÷ 5 = 7.',
  ),
  (
    'İki basamaklıyım. Rakamlarımın toplamı 9, onlar basamağım birler '
        'basamağımın iki katı.',
    '63',
    '36|54|72',
    'Toplamı 9 olan rakam çiftlerini yaz.',
    '6 + 3 = 9 ve 6, 3 sayısının iki katıdır.',
  ),
  (
    'Gölü kaplayan nilüferler her gün iki katına çıkıyor. Göl 10. günde tam '
        'doldu. Yarısı kaçıncı günde doluydu?',
    '9',
    '5|6|8',
    'Son günden bir gün geriye git.',
    'Her gün iki katına çıktığına göre bir gün önce göl yarı doluydu.',
  ),
  (
    'Bir şeyi başka bir şeye bağlarım. En sevdiğim sözcük “gibi”dir.',
    'benzetme',
    'abartma|karşıtlık|kişileştirme',
    '“Aslan gibi güçlü” sözünde ne yapılmış?',
    '“Gibi” ile kurulan söz sanatı benzetmedir.',
  ),
  (
    'Saat tam üç. Akrep ile yelkovanın arasındaki açıyım.',
    '90 derece',
    '45 derece|60 derece|120 derece',
    'Tam tur 360 derece, saat on iki eşit parçadır.',
    'Her saat arası 30 derecedir: 3 × 30 = 90.',
  ),
  (
    '1, 2, 3 ve 4 yazılı kartlardan biri çekiliyor. Çift gelme olasılığıyım.',
    '1/2',
    '1/4|3/4|2/3',
    'Dört karttan kaçı çift?',
    'Dört kartın ikisi çifttir: 2/4 = 1/2.',
  ),
  (
    '2, 3, 5, 7, 11… Bizi yalnızca bir ve kendimiz böler. Sırada ben varım.',
    '13',
    '12|14|15',
    'Sıradaki asal sayıyı ara.',
    '12 bölünür. 13 yalnızca bire ve kendisine bölünür.',
  ),
  (
    'Karem kendime eşittir ama sıfır değilim.',
    '1',
    '−1|2|10',
    'Seçenekleri kendileriyle çarpıp dene.',
    '1 × 1 = 1.',
  ),
];
