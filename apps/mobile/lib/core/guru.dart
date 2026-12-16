import 'i18n.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'providers.dart';

/// Whether the person has read the Guru rule on this phone.
///
/// This is a notice, not a lock: everything shipped in the app can be read from
/// the file. Real access control needs a server (see docs/GURU_SUPERVISION_GUIDE.md).
class GuruAckNotifier extends Notifier<bool> {
  static const _key = 'guru_ack';

  @override
  bool build() => ref.watch(prefsProvider).getBool(_key) ?? false;

  void set(bool value) {
    state = value;
    ref.read(prefsProvider).setBool(_key, value);
  }
}

final guruAckProvider = NotifierProvider<GuruAckNotifier, bool>(
  GuruAckNotifier.new,
);

const guruRuleTelugu =
    'ఈ సాధన దీక్షా సంప్రదాయానికి చెందినది. సంబంధిత సంప్రదాయంలో అర్హత కలిగిన గురువు అనుమతి మరియు ప్రత్యక్ష మార్గదర్శకత్వం లేకుండా ప్రారంభించకూడదు.';
const guruRuleEnglish =
    'This practice belongs to an initiation-based tradition. Do not begin without authorization and direct guidance from a qualified Guru belonging to the relevant tradition.';

/// Shows [child] only after the Guru rule has been acknowledged.
class GuruGate extends ConsumerWidget {
  const GuruGate({super.key, required this.child, required this.what});

  final Widget child;

  /// What is behind the gate, e.g. "గురు నియమం గల మంత్రాలు (3)".
  final String what;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(guruAckProvider)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          child,
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => ref.read(guruAckProvider.notifier).set(false),
              child: Text(tr('మళ్ళీ దాచు')),
            ),
          ),
        ],
      );
    }
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(what, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(tr(guruRuleTelugu)),
            if (!isEnglish) ...[
              const SizedBox(height: 8),
              const Text(guruRuleEnglish),
            ],
            const SizedBox(height: 8),
            Text(
              tr(
                'ఈ app లో "అర్థమైంది" నొక్కడం గురు అనుమతికి లేదా దీక్షకు సమానం కాదు. '
                'ఈ app గురువుకు ప్రత్యామ్నాయం కాదు.',
              ),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => ref.read(guruAckProvider.notifier).set(true),
              child: Text(tr('గురు నియమం అర్థమైంది — చూపించు')),
            ),
          ],
        ),
      ),
    );
  }
}
