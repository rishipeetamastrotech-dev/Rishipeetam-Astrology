import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../app/theme.dart';

final prefsProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError(),
);

class BhairavaMantra {
  const BhairavaMantra(
    this.label,
    this.text, {
    required this.guru,
    required this.kind,
  });

  final String label, text;

  /// Shown only after the Guru-rule notice has been acknowledged.
  final bool guru;

  /// 'normal', or 'harm' / 'control' for mantras the books record for acting on other people.
  final String kind;

  bool get aimedAtOthers => kind == 'harm' || kind == 'control';
}

class Bhairava {
  const Bhairava({
    required this.id,
    required this.sanskrit,
    required this.telugu,
    required this.shaktiTelugu,
    required this.shaktiSanskrit,
    required this.colour,
    required this.direction,
    required this.varna,
    required this.hasImage,
    required this.forms,
    required this.shloka,
    required this.shlokaNote,
    required this.aim,
    required this.mantras,
    required this.nyasa,
    required this.mudra,
    required this.vishesha,
    required this.caution,
    required this.sadhana,
  });

  /// Long-form practice text; empty until written for this Bhairava.
  final List<SadhanaPart> sadhana;

  final String id, sanskrit, telugu, shaktiTelugu, shaktiSanskrit;
  final String direction, varna, shloka, aim, nyasa, mudra, vishesha;
  final String? shlokaNote, caution;
  final Color colour;
  final bool hasImage;

  /// (source letter, description) for each of the Rishipeetam books that describe this form.
  final List<(String, String)> forms;
  final List<BhairavaMantra> mantras;

  String get image => 'assets/images/ashta/$id.jpg';
}

class SadhanaPart {
  SadhanaPart.fromJson(Map<String, dynamic> j)
    : heading = j['h'] as String,
      paragraphs = (j['p'] as List).cast<String>(),
      guru = j['guru'] == true;

  final String heading;
  final List<String> paragraphs;
  final bool guru;
}

class AshtaData {
  const AshtaData(this.tradition, this.sources, this.items);

  final String tradition;
  final Map<String, String> sources;
  final List<Bhairava> items;
}

AshtaData parseAshta(String source) {
  final json = jsonDecode(source) as Map<String, dynamic>;
  return AshtaData(
    json['tradition'] as String,
    (json['sources'] as Map<String, dynamic>).cast<String, String>(),
    [
      for (final m in (json['items'] as List).cast<Map<String, dynamic>>())
        Bhairava(
          id: m['id'] as String,
          sanskrit: m['sanskrit'] as String,
          telugu: m['telugu'] as String,
          shaktiTelugu: m['shaktiTelugu'] as String,
          shaktiSanskrit: m['shaktiSanskrit'] as String,
          colour: Color(
            0xFF000000 |
                int.parse((m['colour'] as String).substring(1), radix: 16),
          ),
          direction: m['direction'] as String,
          varna: m['varna'] as String,
          hasImage: m['hasImage'] as bool,
          forms: [
            for (final f in (m['forms'] as List).cast<List<dynamic>>())
              (f[0] as String, f[1] as String),
          ],
          shloka: m['shloka'] as String,
          shlokaNote: m['shlokaNote'] as String?,
          aim: m['aim'] as String,
          mantras: [
            for (final x in (m['mantras'] as List).cast<Map<String, dynamic>>())
              BhairavaMantra(
                x['label'] as String,
                x['text'] as String,
                guru: x['tier'] == 'guru',
                kind: x['kind'] as String,
              ),
          ],
          nyasa: m['nyasa'] as String,
          mudra: m['mudra'] as String,
          vishesha: m['vishesha'] as String,
          caution: m['caution'] as String?,
          sadhana: [
            for (final s in (m['sadhana'] as List? ?? const []))
              SadhanaPart.fromJson(s as Map<String, dynamic>),
          ],
        ),
    ],
  );
}

final ashtaProvider = Provider<AshtaData>((ref) => throw UnimplementedError());

class ThemeChoiceNotifier extends Notifier<AppThemeChoice> {
  static const _key = 'theme';

  @override
  AppThemeChoice build() {
    final saved = ref.watch(prefsProvider).getString(_key);
    return AppThemeChoice.values.asNameMap()[saved] ?? AppThemeChoice.royal;
  }

  void select(AppThemeChoice choice) {
    state = choice;
    ref.read(prefsProvider).setString(_key, choice.name);
  }
}

final themeChoiceProvider =
    NotifierProvider<ThemeChoiceNotifier, AppThemeChoice>(
      ThemeChoiceNotifier.new,
    );
