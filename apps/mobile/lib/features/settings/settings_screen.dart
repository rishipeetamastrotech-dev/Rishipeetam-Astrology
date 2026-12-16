import '../../core/i18n.dart';
import '../kalashtami/kalashtami_state.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(themeChoiceProvider);
    final lang = ref.watch(langProvider);
    return Scaffold(
      appBar: AppBar(title: Text(tr('సెట్టింగ్స్'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(tr('భాష'), style: Theme.of(context).textTheme.titleLarge),
          for (final e in languages.entries)
            ListTile(
              title: Text(e.value),
              selected: e.key == lang,
              trailing: e.key == lang ? const Icon(Icons.check) : null,
              onTap: () {
                ref.read(langProvider.notifier).select(e.key);
                ref.read(remindProvider.notifier).resync();
              },
            ),
          const Divider(height: 32),
          Text(
            tr('రంగులు ఎంచుకోండి'),
            style: Theme.of(context).textTheme.titleLarge,
          ),
          for (final choice in AppThemeChoice.values)
            ListTile(
              title: Text(tr(choice.label)),
              selected: choice == selected,
              trailing: choice == selected ? const Icon(Icons.check) : null,
              onTap: () =>
                  ref.read(themeChoiceProvider.notifier).select(choice),
            ),
        ],
      ),
    );
  }
}
