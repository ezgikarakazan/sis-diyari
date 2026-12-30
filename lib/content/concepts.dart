import '../domain/question.dart';
import 'pickers.dart';

/// A term, what it means, and an example that belongs to it alone among the
/// terms of its topic.
typedef Concept = (String term, String meaning, String example);

/// The three levels of a topic that is about ideas rather than sums: the
/// meaning of a term, an example of it, and a question that needs reasoning.
List<QuestionTemplate> conceptTopic(
  String id,
  String topic, {
  required String hint,
  required List<Concept> concepts,
  required String reasoningHint,
  required List<Entry> reasoning,
}) {
  QuestionTemplate terms(
    String level,
    Difficulty difficulty,
    String prompt,
    String Function(Concept) scene,
  ) => QuestionTemplate(
    id: '$id-$level',
    topic: topic,
    difficulty: difficulty,
    build: (r) {
      final concept = pick(r, concepts);
      final (term, meaning, _) = concept;
      return wordQuestion(
        r,
        scene: scene(concept),
        prompt: prompt,
        answer: capital(term),
        traps: others(r, concepts, concept, (c) => capital(c.$1)),
        hint: hint,
        solution: '${capital(term)}: $meaning',
        effort: concepts.indexOf(concept),
      );
    },
  );

  return [
    terms('easy', Difficulty.easy, 'Hangisi anlatılıyor?', (c) => c.$2),
    terms('medium', Difficulty.medium, 'Bu örnek neyle ilgili?', (c) => c.$3),
    wordList(
      '$id-hard',
      topic,
      Difficulty.hard,
      prompt: 'Doğru cevap hangisi?',
      hint: reasoningHint,
      entries: reasoning,
    ),
  ];
}
