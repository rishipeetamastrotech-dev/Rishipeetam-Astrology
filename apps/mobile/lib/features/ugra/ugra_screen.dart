import '../../core/tx.dart';
import '../../core/i18n.dart';

import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/guru.dart';
import '../../core/providers.dart';

class UgraSadhana {
  UgraSadhana(this.id, this.title, this.subtitle, this.mantras, this.parts);

  final String id, title, subtitle;
  final List<BhairavaMantra> mantras;
  final List<SadhanaPart> parts;
}

List<UgraSadhana> parseUgra(String source) {
  final json = jsonDecode(source) as Map<String, dynamic>;
  return [
    for (final u in (json['items'] as List).cast<Map<String, dynamic>>())
      UgraSadhana(
        u['id'] as String,
        u['title'] as String,
        u['subtitle'] as String,
        [
          for (final m in (u['mantras'] as List).cast<Map<String, dynamic>>())
            BhairavaMantra(
              m['label'] as String,
              m['text'] as String,
              guru: m['tier'] == 'guru',
              kind: m['kind'] as String,
            ),
        ],
        [
          for (final p in (u['parts'] as List).cast<Map<String, dynamic>>())
            SadhanaPart.fromJson(p),
        ],
      ),
  ];
}

final ugraProvider = Provider<List<UgraSadhana>>(
  (ref) => throw UnimplementedError(),
);

class UgraScreen extends ConsumerWidget {
  const UgraScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: Text(tr('ఉగ్ర సాధనలు'))),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SizedBox(height: 12),
        for (final u in ref.watch(ugraProvider))
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Card(
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                title: Text(
                  tr(u.title),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                subtitle: Text(tr(u.subtitle)),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/ugra/${u.id}'),
              ),
            ),
          ),
      ],
    ),
  );
}

class UgraDetailScreen extends ConsumerWidget {
  const UgraDetailScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final u = ref.watch(ugraProvider).firstWhere((e) => e.id == id);
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(tr(u.title)),
          bottom: TabBar(
            tabs: [
              Tab(text: tr('సాధన')),
              Tab(text: tr('మూలమంత్రాలు')),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            ListView(
              padding: const EdgeInsets.all(16),
              children: [for (final p in u.parts) _Part(p)],
            ),
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const SizedBox(height: 12),
                GuruGate(
                  what: tr('గురు నియమం గల మంత్రాలు ({})', [u.mantras.length]),
                  child: Column(
                    children: [for (final m in u.mantras) _Mantra(m)],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Part extends StatelessWidget {
  const _Part(this.part);

  final SadhanaPart part;

  @override
  Widget build(BuildContext context) {
    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 16, bottom: 4),
          child: Text(
            tx(part.heading),
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        for (final p in part.paragraphs)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(tx(p), style: const TextStyle(height: 1.7)),
          ),
      ],
    );
    return part.guru
        ? Padding(
            padding: const EdgeInsets.only(top: 16),
            child: GuruGate(what: tx(part.heading), child: body),
          )
        : body;
  }
}

class _Mantra extends StatelessWidget {
  const _Mantra(this.m);

  final BhairavaMantra m;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(tx(m.label), style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 6),
            SelectableText(
              sx(m.text),
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            Align(
              alignment: Alignment.centerRight,
              child: IconButton(
                tooltip: tr('కాపీ చేయి'),
                icon: const Icon(Icons.copy),
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: sx(m.text)));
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
