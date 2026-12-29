import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:sis_diyari/audio/voice.dart';
import 'package:sis_diyari/content/castles.dart';
import 'package:sis_diyari/content/word_book.dart';
import 'package:sis_diyari/domain/progress.dart';

void main() {
  test('questions only teach words that are in the book', () {
    final random = Random(4);
    for (final castle in castles) {
      for (final template in castle.templates) {
        final words = {for (final note in template.notes) note.word};
        for (var i = 0; i < 60; i++) {
          final word = template.build(random).word;
          expect(word == null, words.isEmpty, reason: template.id);
          if (word != null) expect(words, contains(word));
        }
      }
    }
  });

  test('every school year has a word book', () {
    for (final grade in Progress.grades) {
      final notes = wordBook(grade).values.expand((notes) => notes).toList();
      expect(notes.length, greaterThan(10));
      for (final (:word, :meaning) in notes) {
        expect(word.trim(), word);
        expect(word, isNot(matches(RegExp('[“”.]'))));
        expect(word, isNotEmpty);
        expect(meaning, endsWith('.'));
      }
      expect(wordCount(Progress(words: {notes.first.word}), grade), (
        1,
        notes.length,
      ));
    }
  });

  test('signs are read as words', () {
    expect(Voice.spoken('3/4 × 2'), '3 bölü 4 çarpı 2');
    expect(Voice.spoken('1 tam 1/2 bardak'), '1 tam 1 bölü 2 bardak');
    expect(Voice.spoken('2⁻³ = 1/8'), '2 üssü eksi 3 eşittir 1 bölü 8');
    expect(Voice.spoken('12.500 kişi.'), '12500 kişi.');
    expect(Voice.spoken('ekmek ( ) su'), 'ekmek boşluk su');
    expect(Voice.spoken('Çalıştı, … geçti.'), 'Çalıştı, boşluk geçti.');
  });
}
