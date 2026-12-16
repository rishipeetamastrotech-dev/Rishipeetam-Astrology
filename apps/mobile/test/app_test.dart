import 'dart:convert';
import 'dart:io';

import 'package:bhairava_sadhana/app/app.dart';
import 'package:bhairava_sadhana/core/i18n.dart';
import 'package:bhairava_sadhana/core/providers.dart';
import 'package:bhairava_sadhana/core/reminders.dart';
import 'package:bhairava_sadhana/features/search/search_screen.dart';
import 'package:bhairava_sadhana/features/notes/notes_state.dart';
import 'package:bhairava_sadhana/features/japa/japa_state.dart';
import 'package:bhairava_sadhana/features/sadhana/sadhana_screen.dart';
import 'package:bhairava_sadhana/features/kalashtami/kalashtami_state.dart';
import 'package:bhairava_sadhana/features/ugra/ugra_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeScheduler implements ReminderScheduler {
  bool allow = true;
  List<Reminder> last = [];

  @override
  DateTime nowIst() => DateTime(2027, 3, 1, 9);

  @override
  Future<bool> requestPermission() async => allow;

  @override
  Future<void> replaceAll(List<Reminder> reminders) async => last = reminders;
}

final fake = FakeScheduler();

void main() {
  final data = parseAshta(
    File('assets/seed/ashta_bhairava.json').readAsStringSync(),
  );

  final sadhana = parseSadhana(
    File('assets/seed/bhairava_sadhana.json').readAsStringSync(),
  );

  final ugra = parseUgra(File('assets/seed/ugra.json').readAsStringSync());

  final kal = parseKalashtami(
    File('assets/seed/kalashtami.json').readAsStringSync(),
  );

  Future<SharedPreferences> start(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 3600);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          prefsProvider.overrideWithValue(prefs),
          ashtaProvider.overrideWithValue(data),
          kalashtamiProvider.overrideWithValue(kal),
          sadhanaProvider.overrideWithValue(sadhana),
          ugraProvider.overrideWithValue(ugra),
          reminderSchedulerProvider.overrideWithValue(fake),
          clockProvider.overrideWithValue(() => DateTime(2027, 3, 1)),
        ],
        child: const BhairavaApp(),
      ),
    );
    await tester.pumpAndSettle();
    return prefs;
  }

  test('eight distinct Bhairavas', () {
    expect(data.items.map((b) => b.id).toSet(), hasLength(8));
  });

  testWidgets('gallery opens a profile', (tester) async {
    await start(tester);
    await tester.tap(find.text('భైరవులు'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(data.items.first.telugu));
    await tester.pumpAndSettle();
    expect(find.text('మంత్రాలు'), findsOneWidget);
  });

  testWidgets('mandala node opens its profile', (tester) async {
    await start(tester);
    await tester.tap(find.text('అష్ట భైరవ మండలం'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('సంహార'));
    await tester.pumpAndSettle();
    expect(find.text(data.items.last.sanskrit), findsOneWidget);
  });

  testWidgets('about shows every Rishipeetam link', (tester) async {
    await start(tester);
    tester.view.physicalSize = const Size(1080, 6000);
    await tester.tap(find.text('గురించి'));
    await tester.pumpAndSettle();
    for (final label in [
      'WhatsApp',
      'WhatsApp Channel',
      'Instagram',
      'YouTube',
      'Email',
      'Website',
      'చిరునామా',
    ]) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
  });

  test('no under-review wording and one brand spelling', () {
    final files = [
      ...Directory('lib').listSync(recursive: true).whereType<File>(),
      ...Directory('assets/seed').listSync().whereType<File>(),
    ];
    for (final f in files) {
      final text = f.readAsStringSync();
      for (final banned in ['ఋషిపీఠ', 'సమీక్ష', 'సరిచూడ', 'పరిశోధనలో']) {
        expect(text.contains(banned), isFalse, reason: '${f.path}: $banned');
      }
    }
  });

  test('every translation has all four languages', () {
    for (final e in translations.entries) {
      expect(e.value, hasLength(4), reason: e.key);
      for (final v in e.value) {
        expect(v.trim(), isNotEmpty, reason: e.key);
        expect(
          '{}'.allMatches(v).length,
          '{}'.allMatches(e.key).length,
          reason: e.key,
        );
      }
    }
  });

  for (final (code, home, ashta, settings) in [
    ('en', 'Home', 'Ashta Bhairavas', 'Settings'),
    ('hi', 'होम', 'अष्ट भैरव', 'सेटिंग्स'),
    ('kn', 'ಮುಖಪುಟ', 'ಅಷ್ಟ ಭೈರವರು', 'ಸೆಟ್ಟಿಂಗ್ಸ್'),
    ('ta', 'முகப்பு', 'அஷ்ட பைரவர்கள்', 'அமைப்புகள்'),
  ]) {
    testWidgets('choosing $code changes the app and is saved', (tester) async {
      final prefs = await start(tester);
      tester.view.physicalSize = const Size(1080, 6000);
      await tester.pumpAndSettle();
      await tester.tap(find.text('సెట్టింగ్స్'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(languages[code]!));
      await tester.pumpAndSettle();
      expect(prefs.getString('lang'), code);
      expect(find.text(settings), findsWidgets);
      await tester.tap(find.text(home));
      await tester.pumpAndSettle();
      expect(find.text(ashta), findsOneWidget);
      // Nothing on the home page is left in Telugu.
      final telugu = RegExp('[\u0C00-\u0C7F]');
      final left = tester
          .widgetList<Text>(find.byType(Text))
          .map((w) => w.data ?? '')
          .where(telugu.hasMatch);
      expect(left, isEmpty);
      // Back to Telugu for the tests that follow.
      await tester.tap(find.text(settings));
      await tester.pumpAndSettle();
      await tester.tap(find.text('తెలుగు'));
      await tester.pumpAndSettle();
    });
  }

  testWidgets('theme choice is saved', (tester) async {
    final prefs = await start(tester);
    await tester.tap(find.text('సెట్టింగ్స్'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ప్రాచీన గ్రంథ'));
    await tester.pumpAndSettle();
    expect(prefs.getString('theme'), 'grantha');
  });

  testWidgets('japa counts a round, keeps it, and asks before reset', (
    tester,
  ) async {
    final prefs = await start(tester);
    await tester.tap(find.text('జప మాల'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('11'));
    await tester.pump();
    for (var i = 0; i < 11; i++) {
      await tester.tap(find.byKey(const Key('bead')));
      await tester.pump();
    }
    expect(find.text('మాల పూర్తయింది'), findsOneWidget);
    await tester.tap(find.byKey(const Key('bead')));
    await tester.pump();
    expect(prefs.getInt('japa_count'), 1);
    expect(_today(prefs), 12);

    await tester.tap(find.byTooltip('మళ్ళీ మొదలు'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('అవును'));
    await tester.pumpAndSettle();
    expect(prefs.getInt('japa_count'), 0);
    expect(_today(prefs), 12);
  });

  test('a new day starts the daily total again', () async {
    SharedPreferences.setMockInitialValues({
      'japa_day': '2026-12-14',
      'japa_today': 500,
    });
    final container = ProviderContainer(
      overrides: [
        prefsProvider.overrideWithValue(await SharedPreferences.getInstance()),
        clockProvider.overrideWithValue(() => DateTime(2026, 12, 15)),
      ],
    );
    addTearDown(container.dispose);
    container.listen(japaProvider, (_, _) {});
    expect(container.read(japaProvider).today, 0);
    container.read(japaProvider.notifier).tap();
    expect(container.read(japaProvider).today, 1);
  });

  test('streak counts back from today and survives an empty today', () {
    const history = {'2027-02-26': 5, '2027-02-27': 3, '2027-02-28': 9};
    expect(
      const Japa(
        target: 108,
        count: 0,
        day: '2027-02-28',
        history: history,
      ).streak,
      3,
    );
    // Nothing yet on the 1st: the streak from yesterday still stands.
    expect(
      const Japa(
        target: 108,
        count: 0,
        day: '2027-03-01',
        history: history,
      ).streak,
      3,
    );
    // A missed day breaks it.
    expect(
      const Japa(
        target: 108,
        count: 0,
        day: '2027-03-02',
        history: history,
      ).streak,
      0,
    );
  });

  testWidgets('history screen shows the streak', (tester) async {
    tester.view.physicalSize = const Size(1080, 3000);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({
      'japa_history': '{"2027-02-27":108,"2027-02-28":54}',
    });
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          prefsProvider.overrideWithValue(prefs),
          ashtaProvider.overrideWithValue(data),
          kalashtamiProvider.overrideWithValue(kal),
          sadhanaProvider.overrideWithValue(sadhana),
          ugraProvider.overrideWithValue(ugra),
          reminderSchedulerProvider.overrideWithValue(fake),
          clockProvider.overrideWithValue(() => DateTime(2027, 3, 1)),
        ],
        child: const BhairavaApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('జప చరిత్ర'));
    await tester.pumpAndSettle();
    expect(find.text('162'), findsWidgets); // total
    expect(find.text('2'), findsOneWidget); // streak
  });

  test('every city has 14 ordered Kalashtami dates, one Jayanti per year', () {
    for (final e in kal.dates.entries) {
      final days = e.value.map((d) => d.date).toList();
      expect(days, hasLength(14), reason: e.key);
      expect([...days]..sort(), days, reason: e.key);
      expect(days.toSet(), hasLength(14), reason: e.key);
      expect(e.value.where((d) => d.jayanti), hasLength(2), reason: e.key);
    }
  });

  testWidgets('Kalashtami lists only upcoming dates and remembers the city', (
    tester,
  ) async {
    final prefs = await start(tester);
    tester.view.physicalSize = const Size(1080, 9000);
    await tester.pumpAndSettle();
    await tester.tap(find.text('కాలాష్టమి'));
    await tester.pumpAndSettle();
    // Today is 1 March 2027: the 28 February date is past, 29 March is next.
    expect(find.text('29 మార్చి 2027'), findsOneWidget);
    expect(find.text('28 ఫిబ్రవరి 2027'), findsNothing);
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('విజయవాడ').last);
    await tester.pumpAndSettle();
    expect(prefs.getString('city'), 'vijayawada');
  });

  test('reminders: 6 pm the evening before, future dates only', () {
    final dates = kal.dates['hyderabad']!;
    final plan = planReminders(dates, DateTime(2027, 3, 1, 9));
    // 28 Feb is past; 29 Mar is next, so its reminder is 28 Mar 18:00.
    expect(plan.first.when, DateTime(2027, 3, 28, 18));
    expect(plan.first.id, 20270329);
    expect(plan.every((r) => r.when.isAfter(DateTime(2027, 3, 1, 9))), isTrue);
    expect(
      plan,
      hasLength(dates.where((d) => d.date.compareTo('2027-03-29') >= 0).length),
    );
    final jayanti = plan.firstWhere((r) => r.id == 20271120);
    expect(jayanti.body, contains('కాలభైరవ జయంతి'));
  });

  testWidgets('reminder switch schedules, refusal keeps it off', (
    tester,
  ) async {
    final prefs = await start(tester);
    tester.view.physicalSize = const Size(1080, 6000);
    await tester.pumpAndSettle();
    await tester.tap(find.text('కాలాష్టమి'));
    await tester.pumpAndSettle();

    fake.allow = false;
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(prefs.getBool('remind') ?? false, isFalse);
    expect(find.textContaining('అనుమతి ఇవ్వలేదు'), findsOneWidget);

    fake.allow = true;
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(prefs.getBool('remind'), isTrue);
    expect(fake.last, isNotEmpty);

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(prefs.getBool('remind'), isFalse);
    expect(fake.last, isEmpty);
  });

  testWidgets('sadhana notes save, list, and delete', (tester) async {
    final prefs = await start(tester);
    tester.view.physicalSize = const Size(1080, 6000);
    await tester.pumpAndSettle();
    await tester.tap(find.text('సాధన నోట్స్'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '20');
    await tester.enterText(find.byType(TextField).last, 'శాంతంగా సాగింది');
    await tester.tap(find.text('భద్రపరచు'));
    await tester.pumpAndSettle();
    expect(find.textContaining('2027-03-01 · 20'), findsOneWidget);
    expect(prefs.getString('sadhana_notes'), contains('శాంతంగా సాగింది'));

    await tester.tap(find.byTooltip('తొలగించు'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('అవును'));
    await tester.pumpAndSettle();
    expect(find.textContaining('2027-03-01 · 20'), findsNothing);
    expect(prefs.getString('sadhana_notes'), '{}');
  });

  test('an entry with nothing in it removes the day', () async {
    SharedPreferences.setMockInitialValues({});
    final container = ProviderContainer(
      overrides: [
        prefsProvider.overrideWithValue(await SharedPreferences.getInstance()),
      ],
    );
    addTearDown(container.dispose);
    final n = container.read(notesProvider.notifier);
    n.save('2027-03-01', 0, '  ');
    expect(container.read(notesProvider), isEmpty);
    n.save('2027-03-01', 5, '');
    expect(container.read(notesProvider)['2027-03-01']!.minutes, 5);
  });

  test('search finds by Telugu, Devanagari, Latin and Shakti', () {
    final all = data.items;
    expect(searchBhairavas(all, 'భైరవ'), hasLength(8));
    expect(searchBhairavas(all, 'रुरु').single.id, 'ruru');
    expect(searchBhairavas(all, 'SAMHARA').single.id, 'samhara');
    expect(searchBhairavas(all, 'చాముండా').single.id, 'bhishana');
    expect(searchBhairavas(all, '  '), isEmpty);
    expect(searchBhairavas(all, 'zzz'), isEmpty);
  });

  testWidgets('bookmark from a profile shows in Bookmarks', (tester) async {
    final prefs = await start(tester);
    tester.view.physicalSize = const Size(1080, 6000);
    await tester.pumpAndSettle();
    await tester.pumpAndSettle();
    await tester.tap(find.text('వెతుకు'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'chanda');
    await tester.pumpAndSettle();
    await tester.tap(find.text('చండ భైరవుడు'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('బుక్‌మార్క్ చేయి'));
    await tester.pumpAndSettle();
    expect(prefs.getStringList('bookmarks'), ['chanda']);
    expect(find.byTooltip('బుక్‌మార్క్ తీసివేయి'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('బుక్‌మార్క్‌లు'));
    await tester.pumpAndSettle();
    expect(find.text('చండ భైరవుడు'), findsOneWidget);
    await tester.tap(find.byTooltip('బుక్‌మార్క్ తీసివేయి'));
    await tester.pumpAndSettle();
    expect(prefs.getStringList('bookmarks'), isEmpty);
    expect(find.textContaining('ఇంకా ఏదీ లేదు'), findsOneWidget);
  });

  test('book content: every profile has forms, shloka and mantras', () {
    for (final b in data.items) {
      expect(b.forms, isNotEmpty, reason: b.id);
      expect(b.mantras, isNotEmpty, reason: b.id);
    }
    expect(
      data.items.where((b) => b.mantras.any((m) => m.aimedAtOthers)),
      isNotEmpty,
    );
    expect(sadhana.sections, isNotEmpty);
    for (final b in data.items) {
      final words = [
        for (final s in b.sadhana) ...[s.heading, ...s.paragraphs],
      ].join(' ').split(RegExp(r'\s+')).length;
      expect(b.sadhana, hasLength(34), reason: b.id);
      expect(
        b.sadhana.where((s) => s.heading.contains('తీక్షణదంష్ట్ర') && !s.guru),
        hasLength(1),
        reason: b.id,
      );
      expect(File(b.image).existsSync(), isTrue, reason: b.id);
      expect(words, greaterThan(4300), reason: b.id);
      expect(b.sadhana.where((s) => s.guru), hasLength(8), reason: b.id);
      final text = b.sadhana.expand((s) => s.paragraphs).join();
      for (final m in b.mantras.where((m) => m.aimedAtOthers)) {
        expect(text.contains(m.text), isFalse, reason: b.id);
      }
    }
  });

  test(
    'ugra content: three sadhanas, full length, no harm text in practice',
    () {
      expect(ugra.map((u) => u.id), ['aghora', 'mahaghora', 'kali-bhairava']);
      for (final u in ugra) {
        final text = [
          for (final p in u.parts) ...[p.heading, ...p.paragraphs],
        ].join(' ');
        expect(
          text.split(RegExp(r'\s+')).length,
          greaterThan(3900),
          reason: u.id,
        );
        expect(u.mantras, isNotEmpty, reason: u.id);
        expect(u.mantras.every((m) => m.guru), isTrue, reason: u.id);
        for (final m in u.mantras.where((m) => m.aimedAtOthers)) {
          expect(text.contains(m.text), isFalse, reason: u.id);
        }
      }
    },
  );

  testWidgets('ugra mantras stay hidden until acknowledged', (tester) async {
    final prefs = await start(tester);
    final moola = ugra.first.mantras.first.text;
    await tester.tap(find.text('ఉగ్ర సాధనలు'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(ugra.first.title));
    await tester.pumpAndSettle();
    await tester.tap(find.text('మూలమంత్రాలు'));
    await tester.pumpAndSettle();
    expect(find.text(moola), findsNothing);
    final button = find.text('గురు నియమం అర్థమైంది — చూపించు');
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(prefs.getBool('guru_ack'), isTrue);
    expect(find.text(moola), findsOneWidget);
  });

  testWidgets('guru-rule mantras stay hidden until acknowledged', (
    tester,
  ) async {
    final prefs = await start(tester);
    final target = data.items.firstWhere((b) => b.mantras.any((m) => m.guru));
    final guruText = target.mantras.firstWhere((m) => m.guru).text;
    await tester.tap(find.text('భైరవులు'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(target.telugu));
    await tester.pumpAndSettle();
    await tester.tap(find.text('మంత్రాలు'));
    await tester.pumpAndSettle();
    expect(find.text(guruText), findsNothing);
    await tester.scrollUntilVisible(
      find.text('గురు నియమం అర్థమైంది — చూపించు'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.ensureVisible(find.text('గురు నియమం అర్థమైంది — చూపించు'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('గురు నియమం అర్థమైంది — చూపించు'));
    await tester.pumpAndSettle();
    expect(prefs.getBool('guru_ack'), isTrue);
  });
}

int _today(SharedPreferences prefs) =>
    (jsonDecode(prefs.getString('japa_history')!)
        as Map<String, dynamic>)['2027-03-01'];
