import '../domain/question.dart';
import 'castles.dart';

/// The last castle of a school year. It has no questions of its own: every
/// topic from the other castles of the year comes together here.
Castle _harbour(int grade, String name) {
  final others = [
    for (final castle in [...castles, ...laterCastles])
      if (castle.grade == grade) castle,
  ];
  return Castle(
    id: 'harbour$grade',
    grade: grade,
    map: 'harbour',
    name: name,
    region: 'Uzak Liman',
    unit: 'Bütün Konular Bir Arada',
    before:
        'Burası son sis Komutanım. Bu limanın adını kimse hatırlamıyor. '
        'Unutturan içeride, tek başına.',
    after: 'Fener bütün denizi aydınlatıyor Komutanım! Gemiler dönüyor.',
    templates: [
      for (final castle in others)
        for (final t in castle.templates)
          QuestionTemplate(
            id: 'harbour-${t.id}',
            topic: t.topic,
            difficulty: t.difficulty,
            build: t.build,
          ),
    ],
    homes: {
      for (final castle in others)
        for (final t in castle.templates) t.topic: castle.id,
    },
    riddle: (random) => others[random.nextInt(others.length)].riddle(random),
    villagers: 40,
  );
}

final harbourCastles = [
  _harbour(5, 'Adsız Fener'),
  _harbour(6, 'Adsız İskele'),
  _harbour(7, 'Adsız Burç'),
  _harbour(8, 'Adsız Kale'),
];
