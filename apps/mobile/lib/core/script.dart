/// Writes the Telugu-script runs of [text] in the script of [lang]. This is for
/// mantras and shlokas: the Sanskrit is not translated, only re-lettered.
String toScript(String text, String lang) => switch (lang) {
  'hi' => _devanagari(text),
  'kn' => String.fromCharCodes(
    text.runes.map((c) => c >= 0x0C01 && c <= 0x0C6F ? c + 0x80 : c),
  ),
  'ta' => _tamil(text),
  // Devanagari sits 0x300 below Telugu, so Sanskrit names go the same way.
  'en' => _latin(
    String.fromCharCodes(
      text.runes.map((c) => c >= 0x0901 && c <= 0x0963 ? c + 0x300 : c),
    ),
  ),
  _ => text,
};

String _devanagari(String text) {
  const fix = {
    0x0C0E: 0x090F, // short e → e
    0x0C12: 0x0913, // short o → o
    0x0C46: 0x0947,
    0x0C4A: 0x094B,
    0x0C31: 0x0930,
  };
  return String.fromCharCodes(
    text.runes.map(
      (c) => fix[c] ?? (c >= 0x0C01 && c <= 0x0C6F ? c - 0x300 : c),
    ),
  );
}

const _virama = '్';

// Plain English spelling, without the dots and bars of scholarly transliteration.
const _latinVowels = {
  'అ': 'a', 'ఆ': 'a', 'ఇ': 'i', 'ఈ': 'i', 'ఉ': 'u', 'ఊ': 'u', 'ఋ': 'ri',
  'ౠ': 'ri', 'ఎ': 'e', 'ఏ': 'e', 'ఐ': 'ai', 'ఒ': 'o', 'ఓ': 'o', 'ఔ': 'au',
  'ం': 'm', 'ః': 'h', 'ఁ': 'm', 'ఽ': "'",
};
const _latinSigns = {
  'ా': 'a', 'ి': 'i', 'ీ': 'i', 'ు': 'u', 'ూ': 'u', 'ృ': 'ri', 'ౄ': 'ri',
  'ె': 'e', 'ే': 'e', 'ై': 'ai', 'ొ': 'o', 'ో': 'o', 'ౌ': 'au', _virama: '',
};
const _latinConsonants = {
  'క': 'k', 'ఖ': 'kh', 'గ': 'g', 'ఘ': 'gh', 'ఙ': 'n', //
  'చ': 'ch', 'ఛ': 'chh', 'జ': 'j', 'ఝ': 'jh', 'ఞ': 'n',
  'ట': 't', 'ఠ': 'th', 'డ': 'd', 'ఢ': 'dh', 'ణ': 'n',
  'త': 't', 'థ': 'th', 'ద': 'd', 'ధ': 'dh', 'న': 'n',
  'ప': 'p', 'ఫ': 'ph', 'బ': 'b', 'భ': 'bh', 'మ': 'm',
  'య': 'y', 'ర': 'r', 'ఱ': 'r', 'ల': 'l', 'ళ': 'l', 'వ': 'v',
  'శ': 'sh', 'ష': 'sh', 'స': 's', 'హ': 'h',
};

String _latin(String text) {
  final out = StringBuffer();
  final chars = text.runes.map(String.fromCharCode).toList();
  for (var i = 0; i < chars.length; i++) {
    final ch = chars[i];
    final consonant = _latinConsonants[ch];
    if (consonant != null) {
      out.write(consonant);
      final sign = i + 1 < chars.length ? _latinSigns[chars[i + 1]] : null;
      if (sign == null) {
        out.write('a');
      } else {
        out.write(sign);
        i++;
      }
    } else if (ch != '‌' && ch != '‍') {
      final code = ch.codeUnitAt(0);
      out.write(
        _latinVowels[ch] ??
            (code >= 0x0C66 && code <= 0x0C6F ? '${code - 0x0C66}' : ch),
      );
    }
  }
  return out.toString();
}

// Tamil has one letter for several Sanskrit sounds; the usual superscript
// numbers of Tamil stotra books keep them apart.
const _tamilConsonants = {
  'క': ('க', ''), 'ఖ': ('க', '²'), 'గ': ('க', '³'), 'ఘ': ('க', '⁴'),
  'ఙ': ('ங', ''),
  'చ': ('ச', ''), 'ఛ': ('ச', '²'), 'జ': ('ஜ', ''), 'ఝ': ('ஜ', '²'),
  'ఞ': ('ஞ', ''),
  'ట': ('ட', ''), 'ఠ': ('ட', '²'), 'డ': ('ட', '³'), 'ఢ': ('ட', '⁴'),
  'ణ': ('ண', ''),
  'త': ('த', ''), 'థ': ('த', '²'), 'ద': ('த', '³'), 'ధ': ('த', '⁴'),
  'న': ('ந', ''),
  'ప': ('ப', ''), 'ఫ': ('ப', '²'), 'బ': ('ப', '³'), 'భ': ('ப', '⁴'),
  'మ': ('ம', ''),
  'య': ('ய', ''), 'ర': ('ர', ''), 'ఱ': ('ற', ''), 'ల': ('ல', ''),
  'ళ': ('ள', ''), 'వ': ('வ', ''),
  'శ': ('ஶ', ''), 'ష': ('ஷ', ''), 'స': ('ஸ', ''), 'హ': ('ஹ', ''),
};
const _tamilSigns = {
  'ా': 'ா', 'ి': 'ி', 'ీ': 'ீ', 'ు': 'ு', 'ూ': 'ூ', 'ృ': '்ரு', 'ౄ': '்ரூ',
  'ె': 'ெ', 'ే': 'ே', 'ై': 'ை', 'ొ': 'ொ', 'ో': 'ோ', 'ౌ': 'ௌ', _virama: '்',
};
const _tamilVowels = {
  'అ': 'அ', 'ఆ': 'ஆ', 'ఇ': 'இ', 'ఈ': 'ஈ', 'ఉ': 'உ', 'ఊ': 'ஊ', 'ఋ': 'ரு',
  'ౠ': 'ரூ', 'ఎ': 'எ', 'ఏ': 'ஏ', 'ఐ': 'ஐ', 'ఒ': 'ஒ', 'ఓ': 'ஓ', 'ఔ': 'ஔ',
  'ం': 'ம்', 'ః': 'ஃ', 'ఁ': 'ம்', 'ఽ': "'",
};

String _tamil(String text) {
  final out = StringBuffer();
  final chars = text.runes.map(String.fromCharCode).toList();
  for (var i = 0; i < chars.length; i++) {
    final ch = chars[i];
    final consonant = _tamilConsonants[ch];
    if (consonant != null) {
      out.write(consonant.$1);
      final sign = i + 1 < chars.length ? _tamilSigns[chars[i + 1]] : null;
      if (sign != null) i++;
      // The number follows the vowel sign, except after a dead consonant.
      out
        ..write(sign ?? '')
        ..write(consonant.$2);
    } else if (ch != '‌' && ch != '‍') {
      final code = ch.codeUnitAt(0);
      out.write(
        _tamilVowels[ch] ??
            (code >= 0x0C66 && code <= 0x0C6F ? '${code - 0x0C66}' : ch),
      );
    }
  }
  return out.toString();
}
