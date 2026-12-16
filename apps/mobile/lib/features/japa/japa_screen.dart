import '../../core/i18n.dart';
import '../../core/vibrate.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:go_router/go_router.dart';

import 'japa_state.dart';

class JapaScreen extends ConsumerWidget {
  const JapaScreen({super.key});

  Future<void> _confirmReset(BuildContext context, WidgetRef ref) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(tr('ఈ మాల లెక్కను సున్నా చేయాలా?')),
        actions: [
          IconButton(
            tooltip: tr('జప చరిత్ర'),
            icon: const Icon(Icons.bar_chart),
            onPressed: () => context.push('/japa/history'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(tr('వద్దు')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(tr('అవును')),
          ),
        ],
      ),
    );
    if (yes ?? false) ref.read(japaProvider.notifier).reset();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final japa = ref.watch(japaProvider);
    final theme = Theme.of(context);
    final done = japa.count >= japa.target;
    return Scaffold(
      appBar: AppBar(
        title: Text(tr('జప మాల')),
        actions: [
          IconButton(
            tooltip: tr('జప చరిత్ర'),
            icon: const Icon(Icons.bar_chart),
            onPressed: () => context.push('/japa/history'),
          ),
          IconButton(
            tooltip: tr('మళ్ళీ మొదలు'),
            icon: const Icon(Icons.refresh),
            onPressed: japa.count == 0
                ? null
                : () => _confirmReset(context, ref),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              children: [
                for (final t in japaTargets)
                  ChoiceChip(
                    label: Text('$t'),
                    selected: t == japa.target,
                    onSelected: (_) =>
                        ref.read(japaProvider.notifier).setTarget(t),
                  ),
              ],
            ),
            const SizedBox(height: 32),
            Center(
              child: SizedBox.square(
                dimension: 260,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CircularProgressIndicator(
                      value: japa.count / japa.target,
                      strokeWidth: 8,
                      backgroundColor: theme.cardTheme.color,
                    ),
                    Padding(
                      padding: const EdgeInsets.all(14),
                      child: Semantics(
                        button: true,
                        label: tr('లెక్కించు'),
                        child: Material(
                          color: theme.cardTheme.color,
                          shape: const CircleBorder(),
                          child: InkWell(
                            key: const Key('bead'),
                            customBorder: const CircleBorder(),
                            onTap: () {
                              if (ref.read(japaProvider.notifier).tap()) {
                                pulse(400);
                              } else {
                                pulse(25);
                              }
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(40),
                              child: FittedBox(
                                child: Text(
                                  '${japa.count}',
                                  style: theme.textTheme.headlineSmall,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              done
                  ? tr('మాల పూర్తయింది')
                  : tr('లెక్కించడానికి వృత్తాన్ని నొక్కండి'),
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            Text(
              tr('ఈ రోజు మొత్తం: {}', [japa.today]),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
