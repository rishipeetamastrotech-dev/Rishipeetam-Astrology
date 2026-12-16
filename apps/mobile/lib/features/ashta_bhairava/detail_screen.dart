import '../../core/tx.dart';
import '../../core/i18n.dart';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/guru.dart';
import '../../core/image_or_placeholder.dart';
import '../../core/providers.dart';
import '../bookmarks/bookmarks_state.dart';

class DetailScreen extends ConsumerWidget {
  const DetailScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(ashtaProvider);
    final b = data.items.firstWhere((e) => e.id == id);
    final saved = ref.watch(bookmarksProvider).contains(id);
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: Text(tr(b.telugu)),
          actions: [
            IconButton(
              tooltip: saved
                  ? tr('బుక్‌మార్క్ తీసివేయి')
                  : tr('బుక్‌మార్క్ చేయి'),
              icon: Icon(saved ? Icons.star : Icons.star_border),
              onPressed: () =>
                  ref.read(bookmarksProvider.notifier).toggle(b.id),
            ),
          ],
          bottom: TabBar(
            tabs: [
              Tab(text: tr('రూపం')),
              Tab(text: tr('సాధన')),
              Tab(text: tr('మంత్రాలు')),
              Tab(text: tr('న్యాసం')),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _Overview(b: b, data: data),
            _Sadhana(b: b),
            _Mantras(b: b),
            _Nyasa(b: b),
          ],
        ),
      ),
    );
  }
}

Widget _heading(BuildContext context, String text) => Padding(
  padding: const EdgeInsets.only(top: 16, bottom: 4),
  child: Text(text, style: Theme.of(context).textTheme.titleMedium),
);

class _Overview extends StatelessWidget {
  const _Overview({required this.b, required this.data});

  final Bhairava b;
  final AshtaData data;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: AspectRatio(aspectRatio: 2 / 3, child: BhairavaPicture(b)),
        ),
        const SizedBox(height: 16),
        Text(
          dev(b.sanskrit),
          textAlign: TextAlign.center,
          style: text.headlineSmall,
        ),
        Text(tr(b.telugu), textAlign: TextAlign.center, style: text.titleLarge),
        const SizedBox(height: 16),
        _heading(context, tr('ముఖ్య వివరాలు')),
        Text('${tr('దిక్కు')}: ${tr(b.direction)}'),
        Text('${tr('వర్ణం')}: ${tx(b.varna)}'),
        Text('${tr('శక్తి')}: ${tr(b.shaktiTelugu)} (${dev(b.shaktiSanskrit)})'),
        _heading(context, tr('ఫలం / లక్ష్యం')),
        Text(tx(b.aim)),
        _heading(context, tr('రూపం — సంప్రదాయ భేదాలు')),
        for (final (_, form) in b.forms)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text('• ${tx(form)}'),
          ),
        const SizedBox(height: 4),
        Text(
          tr(
            'సంప్రదాయాల మధ్య తేడాలు ఉంటే అవి అలాగే చూపబడ్డాయి; ఏ రూపమూ అందరికీ ఒకేలా అని చెప్పడం లేదు.',
          ),
          style: text.bodySmall,
        ),
        _heading(context, tr('ధ్యాన శ్లోకం')),
        SelectableText(sx(b.shloka), style: text.bodyLarge),
        if (b.shlokaNote != null) ...[
          const SizedBox(height: 4),
          Text(tx(b.shlokaNote!), style: text.bodySmall),
        ],
        if (b.caution != null) ...[
          _heading(context, tr('జాగ్రత్త')),
          Text(tx(b.caution!)),
        ],
        _heading(context, tr('ప్రచురణ')),
        Text(tx(data.tradition)),
      ],
    );
  }
}

class _Sadhana extends StatelessWidget {
  const _Sadhana({required this.b});

  final Bhairava b;

  Widget _part(BuildContext context, SadhanaPart s) {
    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _heading(context, tx(s.heading)),
        for (final p in s.paragraphs)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(tx(p), style: const TextStyle(height: 1.7)),
          ),
      ],
    );
    return s.guru
        ? Padding(
            padding: const EdgeInsets.only(top: 16),
            child: GuruGate(what: tx(s.heading), child: body),
          )
        : body;
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      if (b.sadhana.isEmpty)
        Padding(
          padding: EdgeInsets.only(top: 24),
          child: Text(
            tr('ఈ భైరవుని సంపూర్ణ సాధన క్రమం సిద్ధమవుతోంది.'),
            textAlign: TextAlign.center,
          ),
        ),
      for (final s in b.sadhana) _part(context, s),
    ],
  );
}

class _MantraTile extends StatelessWidget {
  const _MantraTile(this.m);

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

class _Mantras extends StatelessWidget {
  const _Mantras({required this.b});

  final Bhairava b;

  @override
  Widget build(BuildContext context) {
    final open = b.mantras.where((m) => !m.guru).toList();
    final guru = b.mantras.where((m) => m.guru).toList();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SizedBox(height: 12),
        for (final m in open) _MantraTile(m),
        if (guru.isNotEmpty)
          GuruGate(
            what: tr('గురు నియమం గల మంత్రాలు ({})', [guru.length]),
            child: Column(children: [for (final m in guru) _MantraTile(m)]),
          ),
        const SizedBox(height: 8),
        Text(
          tr(
            'జపం: నిత్యం కనీసం ఒక మాల (108). విధానం కోసం "భైరవ సాధన విధానం" చూడండి.',
          ),
        ),
      ],
    );
  }
}

class _Nyasa extends StatelessWidget {
  const _Nyasa({required this.b});

  final Bhairava b;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      _heading(context, tr('న్యాసం')),
      Text(tx(b.nyasa)),
      _heading(context, tr('ముద్ర')),
      Text(tx(b.mudra)),
      _heading(context, tr('విశేషం')),
      Text(tx(b.vishesha)),
      const SizedBox(height: 16),
      Text(
        tr(
          'షడంగ న్యాసం, కర న్యాసం, ముద్రల వివరాలు "భైరవ సాధన విధానం" లో ఉన్నాయి.',
        ),
      ),
    ],
  );
}
