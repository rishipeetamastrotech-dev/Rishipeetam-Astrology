import '../../core/i18n.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'japa_state.dart';

const _vara = ['సోమ', 'మంగళ', 'బుధ', 'గురు', 'శుక్ర', 'శని', 'ఆది'];

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final japa = ref.watch(japaProvider);
    final theme = Theme.of(context);
    final week = japa.lastDays(7);
    final peak = week.fold(1, (a, e) => e.$2 > a ? e.$2 : a);
    final weekTotal = week.fold(0, (a, e) => a + e.$2);
    Widget row(String label, int value) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Text('$value', style: theme.textTheme.titleMedium),
        ],
      ),
    );
    return Scaffold(
      appBar: AppBar(title: Text(tr('జప చరిత్ర'))),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    row(tr('వరుస రోజులు'), japa.streak),
                    row(tr('ఈ రోజు'), japa.today),
                    row(tr('ఈ వారం (7 రోజులు)'), weekTotal),
                    row(tr('ఈ నెల'), japa.thisMonth),
                    row(tr('మొత్తం'), japa.all),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(tr('గత 7 రోజులు'), style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            for (final (date, n) in week)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    SizedBox(
                      width: 96,
                      child: Text(
                        '${date.day}/${date.month} ${tr(_vara[date.weekday - 1])}',
                      ),
                    ),
                    Expanded(
                      child: LinearProgressIndicator(
                        value: n / peak,
                        minHeight: 10,
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                    SizedBox(
                      width: 56,
                      child: Text('$n', textAlign: TextAlign.end),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
