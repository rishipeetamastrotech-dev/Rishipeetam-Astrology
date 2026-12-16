import '../core/i18n.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/providers.dart';
import '../features/kalashtami/kalashtami_state.dart';
import 'router.dart';
import 'theme.dart';

class BhairavaApp extends ConsumerStatefulWidget {
  const BhairavaApp({super.key});

  @override
  ConsumerState<BhairavaApp> createState() => _BhairavaAppState();
}

class _BhairavaAppState extends ConsumerState<BhairavaApp> {
  var _router = buildRouter();

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(remindProvider.notifier).resync());
  }

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(langProvider);
    // A new router rebuilds every open page in the new language.
    ref.listen(langProvider, (_, _) {
      final old = _router;
      setState(() => _router = buildRouter(initialLocation: '/settings'));
      WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
    });
    return _app();
  }

  Widget _app() => MaterialApp.router(
    title: tr('మహాకాల భైరవ సాధన'),
    debugShowCheckedModeBanner: false,
    theme: buildTheme(ref.watch(themeChoiceProvider)),
    routerConfig: _router,
  );
}
