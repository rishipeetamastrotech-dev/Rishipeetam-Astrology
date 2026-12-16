import 'dart:convert';
import 'dart:io';

import 'package:bhairava_sadhana/core/i18n.dart';
import 'package:bhairava_sadhana/core/providers.dart';
import 'package:bhairava_sadhana/core/script.dart';
import 'package:bhairava_sadhana/core/tx.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final telugu = RegExp('[ఀ-౿]');

  Future<void> use(String code) async {
    SharedPreferences.setMockInitialValues({});
    final container = ProviderContainer(
      overrides: [
        prefsProvider.overrideWithValue(await SharedPreferences.getInstance()),
      ],
    );
    addTearDown(container.dispose);
    container.read(langProvider);
    container.read(langProvider.notifier).select(code);
    await loadContentTranslations();
  }

  tearDown(() => use('te'));

  final ashta = parseAshta(
    File('assets/seed/ashta_bhairava.json').readAsStringSync(),
  );
  final asitanga = ashta.items.first;

  test('Asitanga reads fully in Hindi', () async {
    await use('hi');
    final left = <String>[
      for (final part in asitanga.sadhana)
        for (final s in [part.heading, ...part.paragraphs])
          if (telugu.hasMatch(tx(s))) s,
      for (final m in asitanga.mantras)
        if (telugu.hasMatch(tx(m.label)) || telugu.hasMatch(sx(m.text))) m.label,
    ];
    expect(left, isEmpty);
    final hi = jsonDecode(File('assets/i18n/hi.json').readAsStringSync()) as Map;
    for (final key in hi.keys) {
      expect(tx(key as String), isNot(contains('भावं:')), reason: key);
    }
  });

  for (final code in ['en', 'hi', 'kn', 'ta']) {
    test('form and nyasa tabs are translated: $code', () async {
      await use(code);
      final map =
          jsonDecode(File('assets/i18n/$code.json').readAsStringSync()) as Map;
      for (final b in ashta.items) {
        for (final s in [
          b.varna,
          b.aim,
          b.nyasa,
          b.mudra,
          b.vishesha,
          ?b.caution,
          ?b.shlokaNote,
          for (final (_, f) in b.forms) f,
        ]) {
          expect(map, contains(s));
          expect(tx(s), isNot(s));
        }
      }
    });
  }

  test('scripts', () {
    expect(toScript('ఓం భైరవాయ నమః', 'hi'), 'ओं भैरवाय नमः');
    expect(toScript('ఓం భైరవాయ నమః', 'kn'), 'ಓಂ ಭೈರವಾಯ ನಮಃ');
    expect(toScript('ఓం భైరవాయ నమః', 'en'), 'om bhairavaya namah');
    expect(toScript('ఓం భైరవాయ నమః', 'te'), 'ఓం భైరవాయ నమః');
  });
}
