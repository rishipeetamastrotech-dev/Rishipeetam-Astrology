import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';

/// Ids of bookmarked Bhairava profiles, kept only on this phone.
class BookmarksNotifier extends Notifier<List<String>> {
  static const _key = 'bookmarks';

  @override
  List<String> build() => ref.watch(prefsProvider).getStringList(_key) ?? [];

  void toggle(String id) {
    state = state.contains(id)
        ? [...state.where((e) => e != id)]
        : [...state, id];
    ref.read(prefsProvider).setStringList(_key, state);
  }
}

final bookmarksProvider = NotifierProvider<BookmarksNotifier, List<String>>(
  BookmarksNotifier.new,
);
