import '../../core/tx.dart';
import '../../core/i18n.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers.dart';

/// Bhairavas whose names, Shakti or id contain [query].
List<Bhairava> searchBhairavas(List<Bhairava> all, String query) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return const [];
  return [
    for (final b in all)
      if ([
        b.telugu,
        b.sanskrit,
        b.shaktiTelugu,
        b.shaktiSanskrit,
        b.id,
      ].any((s) => s.toLowerCase().contains(q)))
        b,
  ];
}

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final results = searchBhairavas(ref.watch(ashtaProvider).items, _query);
    return Scaffold(
      appBar: AppBar(title: Text(tr('వెతుకు'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            autofocus: true,
            decoration: InputDecoration(
              hintText: tr('పేరు లేదా శక్తి (తెలుగు, देवनागरी, English)'),
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
            ),
            onChanged: (v) => setState(() => _query = v),
          ),
          const SizedBox(height: 16),
          if (_query.trim().isNotEmpty && results.isEmpty)
            Text(tr('ఏమీ దొరకలేదు.')),
          for (final b in results)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                child: ListTile(
                  title: Text(tr(b.telugu)),
                  subtitle: Text('${dev(b.sanskrit)} · ${tr(b.shaktiTelugu)}'),
                  onTap: () => context.push('/bhairava/${b.id}'),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
