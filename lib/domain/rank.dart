/// Ranks by the number of regions freed. They only ever go up.
enum Rank {
  soldier('Er', 0),
  corporal('Onbaşı', 2),
  sergeant('Çavuş', 5),
  lieutenant('Teğmen', 9),
  captain('Yüzbaşı', 14),
  major('Binbaşı', 20),
  colonel('Albay', 27),
  general('General', 36);

  const Rank(this.label, this.regions);

  final String label;
  final int regions;

  static Rank at(int regions) =>
      values.lastWhere((rank) => rank.regions <= regions);

  Rank? get next => this == values.last ? null : values[index + 1];
}
