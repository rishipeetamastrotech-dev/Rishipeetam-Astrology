import 'dart:convert';

import 'package:flutter/services.dart';

import 'i18n.dart';
import 'script.dart';

/// Translations of the seed texts, by language, keyed by the Telugu source.
Map<String, Map<String, String>> _content = {};

const _meaningLabel = {'hi': 'भावार्थ: ', 'en': 'Meaning: ', 'kn': 'ಭಾವಾರ್ಥ: ', 'ta': 'பொருள்: '};

Future<void> loadContentTranslations() async {
  final loaded = <String, Map<String, String>>{};
  for (final lang in ['en', 'hi', 'kn', 'ta']) {
    final json = await rootBundle.loadString('assets/i18n/$lang.json');
    loaded[lang] = (jsonDecode(json) as Map).cast<String, String>();
  }
  _content = loaded;
}

/// A mantra or shloka in the script of the chosen language.
String sx(String text) => toScript(text, lang);

/// A Devanagari name, spelled in plain letters for English readers.
String dev(String text) => isEnglish ? sx(text) : text;

/// A seed text in the chosen language; text without a translation stays Telugu.
/// See tools/i18n/hi_asitanga_1.mjs for the `=`, `~`, `^`, `@` markers.
String tx(String source) {
  if (isTelugu) return source;
  final value = _content[lang]?[source];
  if (value == null) {
    final numbered = RegExp(r'^(\d+\. )(.*)$', dotAll: true).firstMatch(source);
    return numbered == null ? source : numbered[1]! + tx(numbered[2]!);
  }
  return sx(_resolve(source, value));
}

String _resolve(String source, String value) {
  if (value == '=') return source;
  if (value.startsWith('@')) {
    return source.split('\n').first + value.substring(1);
  }
  if (!value.startsWith('~') && !value.startsWith('^')) return value;
  var body = source;
  var rest = value;
  if (value.startsWith('~')) {
    final end = value.indexOf('^');
    final label = value.substring(1, end < 0 ? value.length : end);
    body = label + source.substring(source.indexOf('\n'));
    rest = end < 0 ? '' : value.substring(end);
  }
  if (rest.isEmpty) return body;
  final at = body.indexOf('భావం:');
  return body.substring(0, at) + (_meaningLabel[lang] ?? '') + rest.substring(1);
}
