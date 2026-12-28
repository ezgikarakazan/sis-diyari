# Sis Diyarı

An educational conquest game for 5th graders in Türkiye. A fog that makes people
forget what they know has covered the land. The player is a young commander who
answers questions to lead an army and free the castles. "Sis Diyarı" (Land of
Fog) is a working title.

The code and documentation are in English. Everything the player reads is in
Turkish.

| Map | Question | Victory |
| --- | --- | --- |
| ![The map lighting up region by region](docs/map.jpg) | ![A question asked between the army and the fog creatures](docs/question.jpg) | ![The army after winning](docs/victory.jpg) |

## What you can play today

The game runs in landscape. A six-scene story opens it, followed by one maths
castle: **Kesir Köprüsü** (Fraction Bridge), covering the unit "Sayılar ve
Nicelikler 2".

- Eight foggy regions lie between the camp and the castle. A battle starts with
  3 shields.
- The player picks a target every turn: easy frees 1 region, medium 2, hard 3.
- A correct answer sends the army charging, and the fog creatures dissolve into
  light. Nobody dies and soldiers are never lost.
- The army starts with 10 villagers and grows by 10 with every freed region.
- A first mistake gives a hint and a second try, which frees 1 region.
- A second mistake costs a shield and shows the solution.
- A missed topic returns three questions later with new numbers.
- A battle starts in foggy night, gets lighter with every region, and ends in
  daylight.
- At the castle gate, the answer to a riddle is dialled into a lock.

Progress is saved after every answer. It stays on the device, holds no personal
data and is never sent anywhere.

## Running it

Requires [Flutter](https://docs.flutter.dev/get-started/install) 3.50 or later.

```
flutter pub get
flutter run
flutter test
```

## Code layout

| Folder | Contents |
| --- | --- |
| `lib/domain` | Battle rules, independent of the UI. Balance values live in `BattleRules` and `Difficulty` |
| `lib/data` | Saving and loading progress |
| `lib/content` | Castles and question templates |
| `lib/audio` | Music and sound effects. Silent in tests |
| `lib/ui` | Screens. `world.dart` draws light, fog and characters, `conquest_map.dart` the map, `duel_view.dart` the question and charge, `battlefield.dart` the army and fog creatures |
| `tool` | Scripts that generate the pictures and sounds |

Questions are templates that produce new numbers every time, not fixed text.
When you add a template, also add its solution to `solve` in
`test/questions_test.dart`; the test checks 1000 samples for exactly one correct
choice.

**All questions are drafts.** Set `teacherApproved: true` on a template once a
teacher has approved it.

## Left for the first release

- [x] Opening story, scenes that turn from night to day
- [x] Step-by-step battle, shields, hints
- [x] Music and sound effects
- [x] Saving progress on the device
- [ ] A landscape of its own for Kesir Köprüsü (the camp stands in for now)
- [ ] A second maths castle
- [ ] Two Turkish language castles
- [ ] 2 unit abilities, 2 buildings
- [ ] Teacher approval of the questions

## Licence

The code is available under the [MIT licence](LICENSE). The Baloo 2 typeface is
distributed under the [SIL Open Font License](assets/fonts/OFL.txt).

The pictures in `assets/images` were made with generative AI tools and are not
covered by the MIT licence. Their terms of use will be settled before release.
