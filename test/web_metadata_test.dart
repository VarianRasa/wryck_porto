import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('web metadata uses Moru light defaults', () async {
    final manifest =
        jsonDecode(await File('web/manifest.json').readAsString())
            as Map<String, dynamic>;
    final html = await File('web/index.html').readAsString();
    final themeColor = RegExp(
      r'<meta\s+name="theme-color"\s+content="([^"]+)"',
    ).firstMatch(html)?.group(1);

    expect(manifest['theme_color'], '#A82F60');
    expect(manifest['background_color'], '#EDECEF');
    expect(themeColor, '#A82F60');
  });
}
