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

  test('portrait scripts revalidate after Hosting deploys', () async {
    final html = await File('web/index.html').readAsString();
    final sources = RegExp(
      r'<script\s+src="([^"]+)"',
    ).allMatches(html).map((match) => match.group(1)!).toSet();
    expect(
      sources.any(
        (source) =>
            RegExp(r'^portrait/liquid\.js\?v=[\w.-]+$').hasMatch(source),
      ),
      isTrue,
    );
    expect(
      sources.any(
        (source) =>
            RegExp(r'^portrait/renderer\.js\?v=[\w.-]+$').hasMatch(source),
      ),
      isTrue,
    );

    final config =
        jsonDecode(await File('firebase.json').readAsString())
            as Map<String, dynamic>;
    final hosting = config['hosting'] as Map<String, dynamic>;
    final headers = hosting['headers'] as List<dynamic>;
    final portraitRules = headers
        .cast<Map<String, dynamic>>()
        .where((rule) => rule['source'] == '/portrait/**')
        .toList();
    expect(portraitRules, hasLength(1));
    expect(
      (portraitRules.single['headers'] as List<dynamic>)
          .cast<Map<String, dynamic>>()
          .any(
            (header) =>
                header['key'] == 'Cache-Control' &&
                header['value'] == 'no-cache',
          ),
      isTrue,
    );
  });
}
