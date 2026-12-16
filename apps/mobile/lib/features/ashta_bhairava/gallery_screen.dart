import '../../core/tx.dart';
import '../../core/i18n.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/image_or_placeholder.dart';
import '../../core/providers.dart';
import '../bookmarks/bookmarks_state.dart';

class GalleryScreen extends ConsumerWidget {
  const GalleryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(ashtaProvider).items;
    final saved = ref.watch(bookmarksProvider);
    final width = (MediaQuery.sizeOf(context).width - 44) / 2;
    return Scaffold(
      appBar: AppBar(title: Text(tr('అష్ట భైరవులు'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 12),
          // Wrap, not a fixed-height grid, so large font sizes never clip.
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final b in items)
                SizedBox(
                  width: width,
                  child: Card(
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => context.push('/bhairava/${b.id}'),
                      child: Column(
                        children: [
                          Stack(
                            children: [
                              AspectRatio(
                                aspectRatio: 2 / 3,
                                child: BhairavaPicture(b),
                              ),
                              Positioned(
                                left: 0,
                                right: 0,
                                top: 0,
                                child: Container(height: 5, color: b.colour),
                              ),
                              if (saved.contains(b.id))
                                const Positioned(
                                  right: 6,
                                  top: 12,
                                  child: Icon(Icons.star, color: Colors.amber),
                                ),
                            ],
                          ),
                          Padding(
                            padding: const EdgeInsets.all(10),
                            child: Column(
                              children: [
                                Text(dev(b.sanskrit), textAlign: TextAlign.center),
                                Text(
                                  tr(b.telugu),
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
