import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'core/providers.dart';
import 'core/reminders.dart';
import 'core/tx.dart';
import 'features/kalashtami/kalashtami_state.dart';
import 'features/sadhana/sadhana_screen.dart';
import 'features/ugra/ugra_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await loadContentTranslations();
  final prefs = await SharedPreferences.getInstance();
  final bhairavas = parseAshta(
    await rootBundle.loadString('assets/seed/ashta_bhairava.json'),
  );
  final kalashtami = parseKalashtami(
    await rootBundle.loadString('assets/seed/kalashtami.json'),
  );
  final sadhana = parseSadhana(
    await rootBundle.loadString('assets/seed/bhairava_sadhana.json'),
  );
  final ugra = parseUgra(await rootBundle.loadString('assets/seed/ugra.json'));
  runApp(
    ProviderScope(
      overrides: [
        prefsProvider.overrideWithValue(prefs),
        ashtaProvider.overrideWithValue(bhairavas),
        kalashtamiProvider.overrideWithValue(kalashtami),
        sadhanaProvider.overrideWithValue(sadhana),
        ugraProvider.overrideWithValue(ugra),
        reminderSchedulerProvider.overrideWithValue(
          LocalNotificationsScheduler(),
        ),
      ],
      child: const BhairavaApp(),
    ),
  );
}
