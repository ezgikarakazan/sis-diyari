enum WareKind { cloak, banner, decoration }

/// Extras that gold can buy. They look nice and change nothing else.
enum Ware {
  cloakRed('cloak_red', 'Kızıl', 60, WareKind.cloak),
  cloakBlue('cloak_blue', 'Gece mavisi', 60, WareKind.cloak),
  cloakPurple('cloak_purple', 'Mor', 60, WareKind.cloak),
  bannerRed('banner_red', 'Kızıl', 40, WareKind.banner),
  bannerTeal('banner_teal', 'Turkuaz', 40, WareKind.banner),
  bannerPurple('banner_purple', 'Mor', 40, WareKind.banner),
  flowers('flowers', 'Çiçek tarhı', 40, WareKind.decoration),
  lamps('lamps', 'Sokak kandili', 50, WareKind.decoration),
  flags('flags', 'Bayraklar', 60, WareKind.decoration),
  park('park', 'Park', 80, WareKind.decoration),
  fountain('fountain', 'Çeşme', 100, WareKind.decoration);

  const Ware(this.picture, this.label, this.price, this.kind);

  final String picture;
  final String label;
  final int price;
  final WareKind kind;

  static Iterable<Ware> of(WareKind kind) =>
      values.where((ware) => ware.kind == kind);
}
