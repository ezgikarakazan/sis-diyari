import '../domain/question.dart';
import 'feeling_castle.dart';
import 'fraction_castle.dart';
import 'grade6_maths.dart';
import 'grade6_turkish.dart';
import 'grade7_maths.dart';
import 'grade7_turkish.dart';
import 'grade8_maths.dart';
import 'grade8_turkish.dart';
import 'number_castle.dart';
import 'word_castle.dart';

/// Every castle in the game, four for each school year. The player may start
/// with any of them. Subjects alternate, so the next castle always feels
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

/// The castles of one school year.
List<Castle> castlesOf(int grade) => [
  for (final castle in castles)
    if (castle.grade == grade) castle,
];

Castle? castleById(String id) {
  for (final castle in castles) {
    if (castle.id == id) return castle;
  }
  return null;
}
