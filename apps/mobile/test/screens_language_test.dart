// Opens every screen of the app, every tab included, and reads the text that
// is actually drawn. A language listed in `finished` must show no Telugu at all.
import 'dart:io';

import 'package:bhairava_sadhana/app/router.dart';
import 'package:bhairava_sadhana/core/i18n.dart';
import 'package:bhairava_sadhana/core/providers.dart';
import 'package:bhairava_sadhana/core/reminders.dart';
import 'package:bhairava_sadhana/core/tx.dart';
import 'package:bhairava_sadhana/features/japa/japa_state.dart';
import 'package:bhairava_sadhana/features/kalashtami/kalashtami_state.dart';
import 'package:bhairava_sadhana/features/sadhana/sadhana_screen.dart';
import 'package:bhairava_sadhana/features/ugra/ugra_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _NoReminders implements ReminderScheduler {
  @override
  DateTime nowIst() => DateTime(2027, 3, 1, 9);

  @override
  Future<bool> requestPermission() async => false;

  @override
  Future<void> replaceAll(List<Reminder> reminders) async {}
}

const finished = ['hi', 'en', 'kn', 'ta'];

void main() {
  String read(String name) => File('assets/seed/$name.json').readAsStringSync();
  final ashta = parseAshta(read('ashta_bhairava'));
  final sadhana = parseSadhana(read('bhairava_sadhana'));
  final ugra = parseUgra(read('ugra'));
  final kalashtami = parseKalashtami(read('kalashtami'));

  final routes = [
    '/', '/ashta', '/about', '/settings', '/mandala', '/japa', '/japa/history',
    '/kalashtami', '/notes', '/search', '/bookmarks', '/sadhana', '/ugra',
    for (final s in sadhana.sections) '/sadhana/${s.id}',
    for (final u in ugra) '/ugra/${u.id}',
    for (final b in ashta.items) '/bhairava/${b.id}',
  ];

  final telugu = RegExp('[ఀ-౿]');
  final accents = RegExp('[\u00C0-\u00D6\u00D8-\u00F6\u00F8-\u024F\u0300-\u036F\u1E00-\u1EFF]');

  Future<void> crawl(
    WidgetTester tester,
    String code,
    void Function(String route, String text) check,
  ) async {
    tester.view.physicalSize = const Size(900, 400000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({'guru_ack': true});
    final container = ProviderContainer(
      overrides: [
        prefsProvider.overrideWithValue(await SharedPreferences.getInstance()),
        ashtaProvider.overrideWithValue(ashta),
        kalashtamiProvider.overrideWithValue(kalashtami),
        sadhanaProvider.overrideWithValue(sadhana),
        ugraProvider.overrideWithValue(ugra),
        reminderSchedulerProvider.overrideWithValue(_NoReminders()),
        clockProvider.overrideWithValue(() => DateTime(2027, 3, 1)),
      ],
    );
    container.read(langProvider);
    container.read(langProvider.notifier).select(code);
    await tester.runAsync(loadContentTranslations);

    for (final route in routes) {
      final router = buildRouter(initialLocation: route);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(key: UniqueKey(), routerConfig: router),
        ),
      );
      await tester.pumpAndSettle();
      final bars = find.byType(TabBar);
      final tabs = bars.evaluate().isEmpty
          ? 1
          : tester.widget<TabBar>(bars).tabs.length;
      for (var i = 0; i < tabs; i++) {
        if (i > 0) {
          DefaultTabController.of(tester.element(bars)).index = i;
          await tester.pumpAndSettle();
        }
        final texts = [
          for (final w in tester.widgetList<RichText>(find.byType(RichText)))
            w.text.toPlainText(),
          for (final w in tester.widgetList<EditableText>(
            find.byType(EditableText),
          ))
            w.controller.text,
        ];
        expect(texts, isNotEmpty, reason: '$route tab $i drew nothing');
        for (final t in texts) {
          check('$route tab $i', t);
        }
      }
      await tester.pumpWidget(const SizedBox());
      router.dispose();
    }
    container.read(langProvider.notifier).select('te');
    container.dispose();
  }

  for (final code in finished) {
    testWidgets('no Telugu on any screen: $code', (tester) async {
      final left = <String>{};
      await crawl(tester, code, (route, text) {
        // The language list names every language in its own script.
        if (text == languages['te']) return;
        if (telugu.hasMatch(text)) left.add('$route | $text');
      });
      expect(left, isEmpty, reason: left.take(40).join('\n'));
    }, timeout: const Timeout(Duration(minutes: 8)));
  }

  testWidgets('no accented letters on any screen: en', (tester) async {
    final left = <String>{};
    await crawl(tester, 'en', (route, text) {
      for (final m in accents.allMatches(text)) {
        left.add('$route | ${m[0]} | U+${m[0]!.codeUnitAt(0).toRadixString(16)}');
      }
    });
    expect(left, isEmpty, reason: left.take(40).join('\n'));
  }, timeout: const Timeout(Duration(minutes: 8)));
}
