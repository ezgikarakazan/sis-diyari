import 'dart:math';

enum ExperimentKind {
  shadow('Gölge deneyi'),
  lever('Kaldıraç deneyi'),
  float('Yüzme deneyi');

  const ExperimentKind(this.label);

  final String label;
}

/// Something to try out in the laboratory. The player changes [value]s until
/// the goal is reached, and then says what the experiment has shown.
class Experiment {
  const Experiment({
    required this.kind,
    required this.goal,
    required this.target,
    required this.least,
    required this.most,
    required this.question,
    required this.answer,
    required this.traps,
    required this.why,
    this.load = 0,
    this.arm = 0,
    this.weight = 0,
    this.volume = 0,
  });

  final ExperimentKind kind;
  final String goal;
  final int target;
  final int least;
  final int most;

  final String question;
  final String answer;
  final List<String> traps;
  final String why;

  /// Kilograms on the left of the lever, their distance from the middle, and
  /// the kilograms the player moves.
  final int load;
  final int arm;
  final int weight;

  /// Cubic centimetres of the box in the water.
  final int volume;

  /// Where the player begins: as far from the goal as possible.
  int get start => target - least > most - target ? least : most;

  /// What can be read off for [value].
  String reading(int value) => switch (kind) {
    ExperimentKind.shadow =>
      'Fenere uzaklık ${lampStep * value} cm, gölge ${shadowOf(value)} cm',
    ExperimentKind.lever =>
      'Sol: $load × $arm = ${load * arm}, '
          'sağ: $weight × $value = ${weight * value}',
    ExperimentKind.float => 'Hacim $volume cm³, kütle ${volume ~/ 4 * value} g',
  };

  /// The label of the thing that is changed.
  String get handle => switch (kind) {
    ExperimentKind.shadow => 'Tilki',
    ExperimentKind.lever => 'Ağırlık',
    ExperimentKind.float => 'Kum',
  };

  static const lampStep = 20;

  /// The fox is 20 cm high, and the screen stands 120 cm from the lamp.
  static int shadowOf(int value) => 20 * 120 ~/ (lampStep * value);
}

const _shadowConclusions = [
  (
    'Cisim fenere yaklaşınca gölgesi ne olur?',
    'Büyür',
    ['Küçülür', 'Değişmez'],
    'Cisim fenere yaklaştıkça daha çok ışığın önünü keser.',
  ),
  (
    'Gölge neden oluşur?',
    'Işık cisimden geçemez',
    ['Cisim ışık saçar', 'Perde ışığı emer'],
    'Işık doğru boyunca yayılır. Saydam olmayan cisim onu durdurur.',
  ),
  (
    'Gölgeyi küçültmek için ne yaparız?',
    'Cismi perdeye yaklaştırırız',
    ['Cismi fenere yaklaştırırız', 'Perdeyi boyarız'],
    'Cisim perdeye yaklaştıkça gölge cismin kendi boyuna yaklaşır.',
  ),
];

const _leverConclusions = [
  (
    'Kaldıraç ne zaman dengede durur?',
    'Kütle × uzaklık eşitse',
    ['Yalnızca kütleler eşitse', 'Yalnızca uzaklıklar eşitse'],
    'Hafif cisim daha uzağa konunca ağır cismi dengeler.',
  ),
  (
    'Ağır arkadaşınla tahterevallide nasıl dengede durursun?',
    'O ortaya yakın oturur',
    ['O en uca oturur', 'İkimiz ortaya otururuz'],
    'Ağır olan desteğe yaklaşınca dengeyi hafif olan da kurabilir.',
  ),
  (
    'Az kuvvetle ağır yük kaldırmak için ne yaparız?',
    'Destekten uzağa bastırırız',
    ['Desteğe yakın bastırırız', 'Desteği kaldırırız'],
    'Kuvvet kolu uzadıkça gereken kuvvet azalır.',
  ),
];

const _floatConclusions = [
  (
    'Bir cisim suda ne zaman batar?',
    'Sudan daha yoğunsa',
    ['Çok büyükse', 'Rengi koyuysa'],
    'Batıp batmamayı büyüklük değil yoğunluk belirler.',
  ),
  (
    'Kutuya kum ekleyince ne değişti?',
    'Kütlesi arttı, hacmi aynı kaldı',
    ['Hacmi arttı, kütlesi aynı kaldı', 'İkisi de aynı kaldı'],
    'Aynı hacimde daha çok kütle, daha büyük yoğunluk demektir.',
  ),
  (
    'Demirden bir gemi neden yüzer?',
    'İçi hava dolu, yoğunluğu az',
    ['Demir sudan hafiftir', 'Deniz onu hiç itmez'],
    'Geminin içindeki hava, bütününün yoğunluğunu sudan küçük yapar.',
  ),
];

/// Every lever with whole numbers that is not balanced from the start.
final _levers = [
  for (var load = 1; load <= 8; load++)
    for (var arm = 1; arm <= 6; arm++)
      for (var weight = 1; weight <= 8; weight++)
        if (load != weight &&
            load * arm % weight == 0 &&
            load * arm ~/ weight <= 6 &&
            load * arm ~/ weight > 0)
          (load, arm, weight),
];

Experiment experimentFor(ExperimentKind kind, Random random) {
  T one<T>(List<T> all) => all[random.nextInt(all.length)];
  switch (kind) {
    case ExperimentKind.shadow:
      final target = 2 + random.nextInt(5);
      final (question, answer, traps, why) = one(_shadowConclusions);
      return Experiment(
        kind: kind,
        goal:
            'Tilkiyi kaydır. Gölgesinin boyu tam '
            '${Experiment.shadowOf(target)} cm olsun.',
        target: target,
        least: 2,
        most: 6,
        question: question,
        answer: answer,
        traps: traps,
        why: why,
      );
    case ExperimentKind.lever:
      final (load, arm, weight) = one(_levers);
      final (question, answer, traps, why) = one(_leverConclusions);
      return Experiment(
        kind: kind,
        goal: '$weight kg’lık ağırlığı kaydır, kaldıracı dengeye getir.',
        target: load * arm ~/ weight,
        least: 1,
        most: 6,
        load: load,
        arm: arm,
        weight: weight,
        question: question,
        answer: answer,
        traps: traps,
        why: why,
      );
    case ExperimentKind.float:
      final target = 1 + random.nextInt(4);
      final (question, answer, traps, why) = one(_floatConclusions);
      return Experiment(
        kind: kind,
        goal: switch (target) {
          1 => 'Kutuya kum koy. Dörtte biri suyun altında kalsın.',
          2 => 'Kutuya kum koy. Tam yarısı suyun altında kalsın.',
          3 => 'Kutuya kum koy. Dörtte üçü suyun altında kalsın.',
          _ => 'Kutuya kum koy. Ne batsın ne yüzsün, suda asılı kalsın.',
        },
        target: target,
        least: 1,
        most: 5,
        volume: one(const [40, 80, 120, 200]),
        question: question,
        answer: answer,
        traps: traps,
        why: why,
      );
  }
}
