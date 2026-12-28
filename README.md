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

| All castles | Putting in order |
| --- | --- |
| ![The land map with four castles and three regions still under fog](docs/land.jpg) | ![Four numbers placed in order](docs/order.jpg) |

## What you can play today

The first chapter is complete: an opening story, four castles in any order and a
short ending. The game runs in landscape.

| Castle | Subject | Unit |
| --- | --- | --- |
| Kesir Köprüsü (Fraction Bridge) | Maths | Sayılar ve Nicelikler 2 |
| Sayı Geçidi (Number Pass) | Maths | Sayılar ve Nicelikler 1 |
| Oyun Meydanı (Play Square) | Turkish | Oyun Dünyası |
| Duygu Bahçesi (Garden of Feelings) | Turkish | Duygularımı Tanıyorum |

How a battle works:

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
- Most questions have four choices. Others ask the player to match pieces or put
  them in order, by dragging or tapping.
- The questions quietly get a little harder or easier with the last five answers.
- A riddle guards the castle gate. In the maths castles its answer is dialled into
  a lock.

Between battles:

- The land map shows every castle and the regions that wait for a later chapter.
- Gold builds a library and barracks in the town. The barracks send archers, who
  remove a wrong choice, and shield bearers, who add a shield, once per battle
  each.
- A missed topic returns the next day and again two days later, in battle or in
  the library. Two correct answers on different days clear it and give the lost
  gold back.

Progress is saved after every answer. It stays on the device, holds no personal
data and is never sent anywhere.

## Running it

Requires [Flutter](https://docs.flutter.dev/get-started/install) 3.50 or later.

```
flutter pub get
flutter run
flutter test
```

To try it without installing Flutter, open the latest run under **Actions** on
GitHub and download the build for your device:

| Download | Contents |
| --- | --- |
| `sis-diyari-android` | An APK for Android phones and tablets |
| `sis-diyari-windows` | A setup file for Windows 10 and later |
| `sis-diyari-mac` | A disk image for macOS |

These builds are not signed for a store, so each system warns before the first
start. For the browser, run `flutter build web`. On bigger screens the game shows
the same picture, larger.

## Code layout

| Folder | Contents |
| --- | --- |
| `lib/domain` | Battle rules, independent of the UI. Balance values live in `BattleRules` and `Difficulty` |
| `lib/data` | Saving and loading progress |
| `lib/content` | Castles and question templates |
| `lib/audio` | Music and sound effects. Silent in tests |
| `lib/ui` | Screens. `world.dart` draws light, fog and characters, `conquest_map.dart` a castle's map, `land_map_screen.dart` the whole land, `town_screen.dart` the buildings, `duel_view.dart` the question and charge, `arrange_board.dart` matching and ordering, `battlefield.dart` the army and fog creatures |
| `tool` | Scripts that generate the pictures and sounds |

Questions are templates that produce new numbers every time, not fixed text.
When you add a template, also add its solution to `solve` in
`test/questions_test.dart`; the test checks 1000 samples for exactly one correct
choice. Word questions draw from lists instead, and tests check their choices. List the
entries from easy to hard, because their order decides which ones a struggling or
a confident player sees more often.

**All questions are drafts.** Set `teacherApproved: true` on a template once a
teacher has approved it.

## What comes next

See the [roadmap](docs/ROADMAP.md).

## Licence

The code is available under the [MIT licence](LICENSE). The Baloo 2 typeface is
distributed under the [SIL Open Font License](assets/fonts/OFL.txt).

The pictures in `assets/images` were made with generative AI tools and are not
covered by the MIT licence. Their terms of use will be settled before release.
