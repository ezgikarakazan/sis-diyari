import '../map_data.dart';
import 'feelings_map.dart';
import 'fraction_map.dart';
import 'numbers_map.dart';
import 'words_map.dart';

/// Castle maps by the name in `Castle.map`.
const castleMaps = <String, MapData>{
  'fraction': fractionMap,
  'words': wordsMap,
  'numbers': numbersMap,
  'feelings': feelingsMap,
};
