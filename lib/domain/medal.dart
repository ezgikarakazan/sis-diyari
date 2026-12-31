import 'farm.dart';
import 'progress.dart';

/// Badges for the badge book. They are worked out from what is saved, so none
/// can be missed.
enum Medal {
  spark('Kıvılcım', '10 doğru cevap', 10, _right),
  lantern('Bilgi kandili', '100 doğru cevap', 100, _right),
  sage('Bilge', '500 doğru cevap', 500, _right),
  poet('Söz ustası', 'Söz defterine 25 söz yaz', 25, _words),
  reader('Kitap kurdu', 'Kütüphanede 2 metin oku', 2, _read),
  archer('Keskin nişancı', '5 talim bitir', 5, _drills),
  region('İlk adım', '1 bölge kurtar', 1, _regions),
  castle('Kale fatihi', '1 kale kurtar', 1, _castles),
  land('Diyarın kahramanı', '4 kale kurtar', 4, _castles),
  horizon('Ufkun ötesi', '8 kale kurtar', 8, _castles),
  friend('Sis dağıtan', 'Unutturan’ın adını bul', 1, _names),
  harvest('İlk hasat', '1 ekin topla', 1, _picked),
  farmer('Usta çiftçi', '30 ekin topla', 30, _picked),
  sale('İlk satış', 'Pazarda 1 satış', 1, _sold),
  merchant('Usta tüccar', 'Pazarda 25 satış', 25, _sold),
  feast('Bol sofra', '3 sofra kur', 3, _meals),
  baker('Usta fırıncı', '10 tepsi ekmek pişir', 10, _baked),
  herd('Çiftlik sahibi', '6 hayvan al', 6, _animals),
  teacher('Köy öğretmeni', '5 ders ver', 5, _lessons),
  scientist('Genç bilgin', '6 deney yap', 6, _experiments),
  loyal('Sadık komutan', '4 haftalık görev bitir', 4, _quests),
  hunter('Hazine avcısı', '4 gizli sandık aç', 4, _chests),
  builder('Köy kurucusu', '5 bina kur', 5, _buildings),
  architect('Baş mimar', '6 kez bina yükselt', 6, _upgrades),
  siege('Büyük Kuşatma', '1 deneme bitir', 1, _exams);

  const Medal(this.label, this.task, this.goal, this._count);

  final String label;
  final String task;
  final int goal;
  final int Function(Progress) _count;

  int reached(Progress progress) {
    final count = _count(progress);
    return count < goal ? count : goal;
  }

  bool isEarned(Progress progress) => _count(progress) >= goal;
}

int _right(Progress p) => p.countOf(Count.right);
int _words(Progress p) => p.words.length;
int _read(Progress p) => p.read.length;
int _drills(Progress p) => p.countOf(Count.drills);
int _regions(Progress p) => p.regionsFreed;
int _castles(Progress p) =>
    p.castles.values.where((castle) => castle.freed).length;
int _names(Progress p) =>
    p.endingsSeen.where((year) => year > Progress.secondEnding).length;
int _picked(Progress p) => p.countOf(Count.picked);
int _sold(Progress p) => p.countOf(Count.sold);
int _meals(Progress p) => p.countOf(Count.meals);
int _baked(Progress p) => p.countOf(Count.baked);
int _animals(Progress p) =>
    [for (final animal in Animal.values) p.farm.pen(animal).count]
        .fold(0, (sum, n) => sum + n);
int _buildings(Progress p) => p.buildings.length;
int _upgrades(Progress p) => p.upgrades.values.fold(0, (sum, n) => sum + n);
int _lessons(Progress p) => p.countOf(Count.lessons);
int _experiments(Progress p) => p.countOf(Count.experiments);
int _quests(Progress p) => p.countOf(Count.quests);
int _chests(Progress p) => p.chests.length;
int _exams(Progress p) => p.exams.length;
