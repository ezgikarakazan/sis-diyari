import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:sis_diyari/content/bakery.dart';
import 'package:sis_diyari/domain/progress.dart';

/// Reads "3/4", "2" or "1 tam 1/2" as a number.
double _read(String text) {
  var sum = 0.0;
  for (final part in text.split(' tam ')) {
    final [top, ...bottom] = part.split('/').map(int.parse).toList();
    sum += bottom.isEmpty ? top : top / bottom.single;
  }
  return sum;
}

void main() {
  test('amounts are written in lowest terms', () {
    expect(Recipe.write(6, 8), '3/4');
    expect(Recipe.write(12, 8), '1 tam 1/2');
    expect(Recipe.write(16, 8), '2');
  });

  for (final grade in Progress.grades) {
    test('year $grade: the cups can measure every recipe', () {
      final random = Random(grade);
      final texts = <String>{};
      for (var i = 0; i < 400; i++) {
        final recipe = recipeFor(grade, random);
        texts.add(recipe.text);
        expect(recipe.amount, greaterThan(0));
        expect(recipe.amount, lessThanOrEqualTo(Recipe.jarCups * recipe.parts));
        expect(recipe.cups.last, 1);
        // The explanation ends with the same amount.
        final shown = recipe.solution
            .split('= ')
            .last
            .replaceAll(' bardak.', '');
        expect(
          _read(shown),
          closeTo(recipe.amount / recipe.parts, 1e-9),
          reason: recipe.solution,
        );
        expect(_read(recipe.answer), closeTo(_read(shown), 1e-9));
      }
      expect(texts.length, greaterThan(15));
      printOnFailure(texts.join('\n'));
    });
  }
}
