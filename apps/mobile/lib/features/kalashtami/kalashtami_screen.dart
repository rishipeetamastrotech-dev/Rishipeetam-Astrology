import '../../core/i18n.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../japa/japa_state.dart';
import 'kalashtami_state.dart';

const _months = [
  'జనవరి',
  'ఫిబ్రవరి',
  'మార్చి',
  'ఏప్రిల్',
  'మే',
  'జూన్',
  'జూలై',
  'ఆగస్టు',
  'సెప్టెంబర్',
  'అక్టోబర్',
  'నవంబర్',
  'డిసెంబర్',
];

String _pretty(String date) {
  final d = DateTime.parse(date);
  return '${d.day} ${tr(_months[d.month - 1])} ${d.year}';
}

/// "2027-02-27 21:55" → "27 ఫిబ్రవరి 21:55"
String _stamp(String s) {
  final d = DateTime.parse(s.substring(0, 10));
  return '${d.day} ${tr(_months[d.month - 1])} ${s.substring(11)}';
}

class KalashtamiScreen extends ConsumerWidget {
  const KalashtamiScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(kalashtamiProvider);
    final cityId = ref.watch(cityProvider);
    final today = dayKey(ref.watch(clockProvider)());
    final upcoming = [
      for (final d in data.dates[cityId]!)
        if (d.date.compareTo(today) >= 0) d,
    ];
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(tr('కాలాష్టమి'))),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: EdgeInsets.all(12),
                child: Text(
                  tr('పాటించే రోజు కోసం మీ పంచాంగం, గురువులను కూడా అడగండి.'),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              title: Text(tr('ముందు రోజు సాయంత్రం 6 కు గుర్తు చేయి')),
              value: ref.watch(remindProvider),
              onChanged: (on) async {
                final messenger = ScaffoldMessenger.of(context);
                final ok = await ref.read(remindProvider.notifier).set(on);
                if (!ok) {
                  messenger.showSnackBar(
                    SnackBar(
                      content: Text(
                        tr(
                          'అనుమతి ఇవ్వలేదు. ఫోన్ settings లో ఈ app కు notifications అనుమతించండి.',
                        ),
                      ),
                    ),
                  );
                }
              },
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: cityId,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: tr('ఊరు'),
                border: OutlineInputBorder(),
              ),
              items: [
                for (final c in data.cities)
                  DropdownMenuItem(
                    value: c.id,
                    child: Text(
                      isTelugu
                          ? '${c.telugu} (${c.state})'
                          : '${c.name} (${c.stateName})',
                    ),
                  ),
              ],
              onChanged: (v) {
                if (v == null) return;
                ref.read(cityProvider.notifier).select(v);
                ref.read(remindProvider.notifier).resync();
              },
            ),
            const SizedBox(height: 16),
            if (upcoming.isEmpty)
              Text(
                tr('ఈ app లో {} వరకు తేదీలు మాత్రమే ఉన్నాయి.', [
                  _pretty(data.lastDay),
                ]),
              ),
            for (final d in upcoming)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _pretty(d.date),
                          style: theme.textTheme.titleLarge,
                        ),
                        Text(
                          '${tr(d.vara)} · ${tr(d.masa)} ${tr('కృష్ణ అష్టమి')}',
                        ),
                        if (d.jayanti) ...[
                          const SizedBox(height: 4),
                          Text(
                            tr(
                              'కాలభైరవ జయంతి (అమాంత కార్తీకం; ఉత్తరాదిన '
                              'మార్గశీర్షం)',
                            ),
                            style: theme.textTheme.titleMedium,
                          ),
                        ],
                        const SizedBox(height: 8),
                        Text(
                          tr('అష్టమి తిథి: {} నుండి {} వరకు', [
                            _stamp(d.from),
                            _stamp(d.to),
                          ]),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 4),
            Text(
              tr(
                'లెక్క పద్ధతి: ఆ రోజు ప్రదోష కాలంలో (సూర్యాస్తమయం తర్వాత సుమారు '
                '2 గంటల 24 నిమిషాలు) అష్టమి తిథి ఎక్కువగా ఉన్న రోజు. '
                'సమయాలు ఎంచుకున్న ఊరి స్థానిక సమయం.',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
