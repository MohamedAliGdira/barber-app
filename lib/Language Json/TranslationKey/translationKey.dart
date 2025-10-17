import '../arabic.dart';

import '../english.dart';
import '../french.dart';

import '../spanish.dart';

class AppTranslationKey {
  static Map<String, Map<String, String>> translationkeys = {
    "en-US": english,
    "ar-AR": arabic,
    "fre-FRE": french,
    "sp-SP": spanish,
  };
}
