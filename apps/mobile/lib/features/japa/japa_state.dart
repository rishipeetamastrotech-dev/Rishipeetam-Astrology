import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';

const japaTargets = [11, 21, 27, 54, 108];

final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

String dayKey(DateTime t) => t.toIso8601String().substring(0, 10);

class Japa {
  const Japa({
    required this.target,
    required this.count,
    required this.day,
    required this.history,
  });

  /// Beads in one round, beads done in this round, today's date, and beads per day.
  final int target, count;
  final String day;
  final Map<String, int> history;

  int get today => history[day] ?? 0;

  /// Consecutive days with at least one bead. An empty today does not break the
  /// streak until the day is over.
  int get streak {
    var d = DateTime.parse(day);
    if (today == 0) d = d.subtract(const Duration(days: 1));
    var n = 0;
    while ((history[dayKey(d)] ?? 0) > 0) {
      n++;
      d = d.subtract(const Duration(days: 1));
    }
    return n;
  }

  /// Beads for each of the last [n] days, oldest first.
  List<(DateTime, int)> lastDays(int n) {
    final end = DateTime.parse(day);
    return [
      for (var i = n - 1; i >= 0; i--)
        (
          end.subtract(Duration(days: i)),
          history[dayKey(end.subtract(Duration(days: i)))] ?? 0,
        ),
    ];
  }

  int get thisMonth => history.entries
      .where((e) => e.key.startsWith(day.substring(0, 7)))
      .fold(0, (a, e) => a + e.value);

  int get all => history.values.fold(0, (a, b) => a + b);
}

class JapaNotifier extends Notifier<Japa> {
  static const _historyKey = 'japa_history';

  @override
  Japa build() {
    final prefs = ref.watch(prefsProvider);
    final history = <String, int>{};
    final saved = prefs.getString(_historyKey);
    if (saved != null) {
      for (final e in (jsonDecode(saved) as Map<String, dynamic>).entries) {
        history[e.key] = e.value as int;
      }
    } else if (prefs.getString('japa_day') != null) {
      // Totals saved by the first test builds, which kept only one day.
      history[prefs.getString('japa_day')!] = prefs.getInt('japa_today') ?? 0;
    }
    return Japa(
      target: prefs.getInt('japa_target') ?? 108,
      count: prefs.getInt('japa_count') ?? 0,
      day: _day(),
      history: history,
    );
  }

  String _day() => dayKey(ref.read(clockProvider)());

  /// Counts one bead. Returns true when this bead completes the round.
  bool tap() {
    final day = _day();
    // A full round stays on screen until the next bead starts a new one.
    final count = state.count >= state.target ? 1 : state.count + 1;
    _save(
      Japa(
        target: state.target,
        count: count,
        day: day,
        history: {...state.history, day: (state.history[day] ?? 0) + 1},
      ),
    );
    return count == state.target;
  }

  void setTarget(int target) => _save(
    Japa(
      target: target,
      count: state.count < target ? state.count : 0,
      day: state.day,
      history: state.history,
    ),
  );

  /// Restarts the current round; the daily totals are kept.
  void reset() => _save(
    Japa(
      target: state.target,
      count: 0,
      day: state.day,
      history: state.history,
    ),
  );

  void _save(Japa next) {
    state = next;
    ref.read(prefsProvider)
      ..setInt('japa_target', next.target)
      ..setInt('japa_count', next.count)
      ..setString(_historyKey, jsonEncode(next.history));
  }
}

// autoDispose so that reopening the screen on a new day starts today's total
// from zero.
final japaProvider = NotifierProvider.autoDispose<JapaNotifier, Japa>(
  JapaNotifier.new,
);
