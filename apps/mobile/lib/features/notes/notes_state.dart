import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';

class SadhanaEntry {
  const SadhanaEntry(this.minutes, this.note);

  final int minutes;
  final String note;
}

/// Meditation minutes and a private note per day, kept only on this phone.
class NotesNotifier extends Notifier<Map<String, SadhanaEntry>> {
  static const _key = 'sadhana_notes';

  @override
  Map<String, SadhanaEntry> build() {
    final saved = ref.watch(prefsProvider).getString(_key);
    if (saved == null) return {};
    return {
      for (final e in (jsonDecode(saved) as Map<String, dynamic>).entries)
        e.key: SadhanaEntry(
          (e.value as Map<String, dynamic>)['m'] as int,
          (e.value as Map<String, dynamic>)['n'] as String,
        ),
    };
  }

  /// An entry with no minutes and no text removes that day.
  void save(String day, int minutes, String note) {
    final next = {...state};
    if (minutes == 0 && note.trim().isEmpty) {
      next.remove(day);
    } else {
      next[day] = SadhanaEntry(minutes, note.trim());
    }
    _write(next);
  }

  void remove(String day) => _write({...state}..remove(day));

  void _write(Map<String, SadhanaEntry> next) {
    state = next;
    ref
        .read(prefsProvider)
        .setString(
          _key,
          jsonEncode({
            for (final e in next.entries)
              e.key: {'m': e.value.minutes, 'n': e.value.note},
          }),
        );
  }
}

final notesProvider =
    NotifierProvider<NotesNotifier, Map<String, SadhanaEntry>>(
      NotesNotifier.new,
    );
