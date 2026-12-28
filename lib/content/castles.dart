import '../domain/question.dart';
import 'feeling_castle.dart';
import 'fraction_castle.dart';
import 'number_castle.dart';
import 'word_castle.dart';

/// Every castle in the game. The player may start with any of them. Subjects
/// alternate, so the next castle always feels different.
final castles = <Castle>[
  fractionCastle,
  wordCastle,
  numberCastle,
  feelingCastle,
];

Castle? castleById(String id) {
  for (final castle in castles) {
    if (castle.id == id) return castle;
  }
  return null;
}
