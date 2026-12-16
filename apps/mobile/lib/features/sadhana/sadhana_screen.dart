import '../../core/i18n.dart';

import 'dart:convert';

import '../../core/tx.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/guru.dart';

class SadhanaSection {
  SadhanaSection(this.id, this.title, this.blocks);

  final String id, title;
  final List<Map<String, dynamic>> blocks;
}

class SadhanaData {
  SadhanaData(this.note, this.sections);

  final String note;
  final List<SadhanaSection> sections;
}

SadhanaData parseSadhana(String source) {
  final json = jsonDecode(source) as Map<String, dynamic>;
  return SadhanaData(json['note'] as String, [
    for (final s in (json['sections'] as List).cast<Map<String, dynamic>>())
      SadhanaSection(
        s['id'] as String,
        s['title'] as String,
        (s['blocks'] as List).cast<Map<String, dynamic>>(),
      ),
  ]);
}

final sadhanaProvider = Provider<SadhanaData>(
  (ref) => throw UnimplementedError(),
);

class SadhanaScreen extends ConsumerWidget {
  const SadhanaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(sadhanaProvider);
    return Scaffold(
      appBar: AppBar(title: Text(tr('భైరవ సాధన విధానం'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 12),
          Text(tx(data.note)),
          const SizedBox(height: 12),
          for (final s in data.sections)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                child: ListTile(
                  title: Text(tx(s.title)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/sadhana/${s.id}'),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class SadhanaSectionScreen extends ConsumerWidget {
  const SadhanaSectionScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(sadhanaProvider).sections.firstWhere((e) => e.id == id);
    final theme = Theme.of(context);
    Widget block(Map<String, dynamic> b) {
      switch (b['t']) {
        case 'p':
          return Padding(
            padding: const EdgeInsets.only(top: 12, bottom: 4),
            child: Text(
              tx(b['text'] as String),
              style: theme.textTheme.titleMedium,
            ),
          );
        case 'warn':
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Text(tx(b['text'] as String)),
            ),
          );
        case 'list':
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final i in (b['items'] as List).cast<String>())
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Text('• ${tx(i)}'),
                  ),
              ],
            ),
          );
        case 'table':
          final head = (b['head'] as List).cast<String>();
          return Column(
            children: [
              for (final row in (b['rows'] as List).cast<List<dynamic>>())
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (var c = 0; c < head.length; c++)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 2),
                              child: Text.rich(
                                TextSpan(
                                  children: [
                                    TextSpan(
                                      text: '${tx(head[c])}: ',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    TextSpan(text: tx('${row[c]}')),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          );
        case 'mantra':
          final tile = _MantraBlock(b['label'] as String, b['text'] as String);
          return b['tier'] == 'guru'
              ? GuruGate(what: tr('గురు నియమం గల మంత్రం'), child: tile)
              : tile;
      }
      return const SizedBox.shrink();
    }

    return Scaffold(
      appBar: AppBar(title: Text(tx(s.title))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [for (final b in s.blocks) block(b)],
      ),
    );
  }
}

class _MantraBlock extends StatelessWidget {
  const _MantraBlock(this.label, this.text);

  final String label, text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(tx(label), style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 6),
            SelectableText(sx(text), style: Theme.of(context).textTheme.bodyLarge),
            Align(
              alignment: Alignment.centerRight,
              child: IconButton(
                tooltip: tr('కాపీ చేయి'),
                icon: const Icon(Icons.copy),
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: sx(text)));
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(tr('కాపీ అయింది'))));
                },
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
