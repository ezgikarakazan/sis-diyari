/// Animals that can join the player and help a little.
enum Companion {
  fox(
    'Kıvılcım',
    'Tilki',
    150,
    'Kurtardığın her bölgede $foxGold altın daha bulur.',
  ),
  owl('Bilge', 'Baykuş', 150, 'Bir soruda ilk yanlışında altın gitmez.');

  const Companion(this.label, this.kind, this.price, this.help);

  static const foxGold = 5;

  final String label;
  final String kind;
  final int price;
  final String help;
}
