import '../domain/progress.dart';
import '../domain/question.dart';
import 'feeling_castle.dart';
import 'fraction_castle.dart';
import 'grade6_maths.dart';
import 'grade6_turkish.dart';
import 'grade7_maths.dart';
import 'grade7_turkish.dart';
import 'grade8_maths.dart';
import 'grade8_turkish.dart';
import 'harbour_castles.dart';
import 'number_castle.dart';
import 'science_castles.dart';
import 'social_castles.dart';
import 'word_castle.dart';

/// The castles of the first chapter, four for each school year. The player may
/// start with any of them. Subjects alternate, so the next castle always feels
/// different.
final castles = <Castle>[
  fractionCastle,
  wordCastle,
  numberCastle,
  feelingCastle,
  factorCastle,
  sayingCastle,
  unknownCastle,
  meaningCastle,
  zeroCastle,
  eloquenceCastle,
  balanceCastle,
  tenseCastle,
  powerCastle,
  clauseCastle,
  slopeCastle,
  insightCastle,
];

/// The science and social studies castles of the second chapter.
final laterCastles = <Castle>[...scienceCastles, ...socialCastles];

/// The first chapter of one school year.
List<Castle> castlesOf(int grade) => [
  for (final castle in castles)
    if (castle.grade == grade) castle,
];

/// The castles of a school year that have questions of their own.
List<Castle> subjectCastlesOf(int grade) => [
  ...castlesOf(grade),
  for (final castle in laterCastles)
    if (castle.grade == grade) castle,
];

/// The last castle of a school year.
Castle harbourOf(int grade) =>
    harbourCastles.firstWhere((castle) => castle.grade == grade);

bool _allFreed(Progress progress, List<Castle> castles) =>
    castles.every((castle) => progress.castle(castle.id).freed);

/// Whether the first four castles of the player's year are free.
bool firstChapterDone(Progress progress) =>
    _allFreed(progress, castlesOf(progress.grade!));

/// The castles with questions of their own that the player can reach. The first
/// chapter opens the science and social studies castles.
List<Castle> openSubjects(Progress progress) => firstChapterDone(progress)
    ? subjectCastlesOf(progress.grade!)
    : castlesOf(progress.grade!);

/// Every castle the player can march to. Once all others are free, the harbour
/// opens.
List<Castle> openCastles(Progress progress) => [
  ...openSubjects(progress),
  if (_allFreed(progress, subjectCastlesOf(progress.grade!)))
    harbourOf(progress.grade!),
];

/// The school subject of a castle, as parents and teachers know it.
String subjectOf(Castle castle) => switch (castle.id) {
  final id when id.startsWith('math') => 'Matematik',
  final id when id.startsWith('science') => 'Fen Bilimleri',
  final id when id.startsWith('social') =>
    castle.grade == 8 ? 'İnkılap Tarihi' : 'Sosyal Bilgiler',
  _ => 'Türkçe',
};

Castle? castleById(String id) {
  for (final castle in [...castles, ...laterCastles, ...harbourCastles]) {
    if (castle.id == id) return castle;
  }
  return null;
}
