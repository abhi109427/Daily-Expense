import 'package:flutter/services.dart';

Future<void> loadFonts() async {
  for (final pair in {
    'Inter': 'assets/fonts/Inter.ttf',
    'packages/lucide_icons_flutter/Lucide':
        'packages/lucide_icons_flutter/assets/lucide.ttf',
    'MaterialIcons': 'fonts/MaterialIcons-Regular.otf',
  }.entries) {
    await (FontLoader(pair.key)..addFont(rootBundle.load(pair.value))).load();
  }
}
