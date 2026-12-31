import '../map_data.dart';
import 'caravan_map.dart';
import 'feelings_map.dart';
import 'fraction_map.dart';
import 'harbour_map.dart';
import 'light_map.dart';
import 'numbers_map.dart';
import 'tongues_map.dart';
import 'words_map.dart';

/// Castle maps by the name in `Castle.map`.
const castleMaps = <String, MapData>{
  'fraction': fractionMap,
  'words': wordsMap,
  'numbers': numbersMap,
  'feelings': feelingsMap,
  'light': lightMap,
  'caravan': caravanMap,
  'harbour': harbourMap,
  'tongues': tonguesMap,
};
