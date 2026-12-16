import '../../core/i18n.dart';

import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/reminders.dart';

class KalashtamiDate {
  const KalashtamiDate({
    required this.date,
    required this.vara,
    required this.masa,
    required this.from,
    required this.to,
    required this.jayanti,
  });

  final String date, vara, masa, from, to;
  final bool jayanti;
}

class KalashtamiCity {
  const KalashtamiCity(
    this.id,
    this.telugu,
    this.state,
    this.name,
    this.stateName,
  );

  final String id, telugu, state, name, stateName;
}

class KalashtamiData {
  const KalashtamiData(this.cities, this.dates, this.firstDay, this.lastDay);

  final List<KalashtamiCity> cities;
  final Map<String, List<KalashtamiDate>> dates;
  final String firstDay, lastDay;
}

KalashtamiData parseKalashtami(String source) {
  final json = jsonDecode(source) as Map<String, dynamic>;
  final range = (json['range'] as List).cast<String>();
  return KalashtamiData(
    [
      for (final c in (json['cities'] as List).cast<Map<String, dynamic>>())
        KalashtamiCity(
          c['id'] as String,
          c['te'] as String,
          c['stateTe'] as String,
          c['name'] as String,
          c['state'] as String,
        ),
    ],
    {
      for (final e in (json['dates'] as Map<String, dynamic>).entries)
        e.key: [
          for (final m in (e.value as List).cast<Map<String, dynamic>>())
            KalashtamiDate(
              date: m['d'] as String,
              vara: m['vara'] as String,
              masa: m['masa'] as String,
              from: m['from'] as String,
              to: m['to'] as String,
              jayanti: m['jayanti'] as bool,
            ),
        ],
    },
    range[0],
    range[1],
  );
}

final kalashtamiProvider = Provider<KalashtamiData>(
  (ref) => throw UnimplementedError(),
);

class CityNotifier extends Notifier<String> {
  static const _key = 'city';

  @override
  String build() {
    final data = ref.watch(kalashtamiProvider);
    final saved = ref.watch(prefsProvider).getString(_key);
    return data.dates.containsKey(saved) ? saved! : 'hyderabad';
  }

  void select(String id) {
    state = id;
    ref.read(prefsProvider).setString(_key, id);
  }
}

final cityProvider = NotifierProvider<CityNotifier, String>(CityNotifier.new);

/// One reminder per upcoming date, at 6 pm the evening before, if that is still ahead.
List<Reminder> planReminders(List<KalashtamiDate> dates, DateTime now) {
  final out = <Reminder>[];
  for (final d in dates) {
    final day = DateTime.parse(d.date);
    final when = DateTime(day.year, day.month, day.day - 1, 18);
    if (when.isAfter(now)) {
      out.add(
        Reminder(
          day.year * 10000 + day.month * 100 + day.day,
          when,
          tr('రేపు కాలాష్టమి'),
          '${tr(d.masa)} ${tr('కృష్ణ అష్టమి')}${d.jayanti ? ' – ${tr('కాలభైరవ జయంతి')}' : ''}. '
          '${tr('తిథి సమయాలు app లో చూడండి.')}',
        ),
      );
    }
  }
  return out;
}

class RemindNotifier extends Notifier<bool> {
  static const _key = 'remind';

  @override
  bool build() => ref.watch(prefsProvider).getBool(_key) ?? false;

  /// Switches reminders on or off. Returns false if they could not be turned
  /// on because the phone's permission was refused.
  Future<bool> set(bool on) async {
    final scheduler = ref.read(reminderSchedulerProvider);
    if (on && !await scheduler.requestPermission()) {
      return false;
    }
    state = on;
    await ref.read(prefsProvider).setBool(_key, on);
    if (on) {
      await resync();
    } else {
      await scheduler.replaceAll(const []);
    }
    return true;
  }

  /// Re-plans the reminders for the chosen city (also after the city changes).
  Future<void> resync() async {
    final scheduler = ref.read(reminderSchedulerProvider);
    if (!state) return;
    final data = ref.read(kalashtamiProvider);
    await scheduler.replaceAll(
      planReminders(data.dates[ref.read(cityProvider)]!, scheduler.nowIst()),
    );
  }
}

final remindProvider = NotifierProvider<RemindNotifier, bool>(
  RemindNotifier.new,
);
