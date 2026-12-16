import '../../core/tx.dart';
import '../../core/i18n.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers.dart';
import 'bookmarks_state.dart';

class BookmarksScreen extends ConsumerWidget {
  const BookmarksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ids = ref.watch(bookmarksProvider);
    final items = [
      for (final b in ref.watch(ashtaProvider).items)
        if (ids.contains(b.id)) b,
    ];
    return Scaffold(
      appBar: AppBar(title: Text(tr('బుక్‌మార్క్‌లు'))),
      body: items.isEmpty
          ? Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  tr(
                    'ఇంకా ఏదీ లేదు. భైరవుల పేజీలో పైన ఉన్న నక్షత్రం నొక్కితే ఇక్కడ చేరుతుంది.',
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                for (final b in items)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Card(
                      child: ListTile(
                        title: Text(tr(b.telugu)),
                        subtitle: Text(dev(b.sanskrit)),
                        trailing: IconButton(
                          tooltip: tr('బుక్‌మార్క్ తీసివేయి'),
                          icon: const Icon(Icons.star),
                          onPressed: () =>
                              ref.read(bookmarksProvider.notifier).toggle(b.id),
                        ),
                        onTap: () => context.push('/bhairava/${b.id}'),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}
