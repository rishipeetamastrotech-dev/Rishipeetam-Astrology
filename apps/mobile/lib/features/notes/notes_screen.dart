import '../../core/i18n.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../japa/japa_state.dart';
import 'notes_state.dart';

class NotesScreen extends ConsumerStatefulWidget {
  const NotesScreen({super.key});

  @override
  ConsumerState<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends ConsumerState<NotesScreen> {
  final _minutes = TextEditingController();
  final _note = TextEditingController();
  late String _day;

  @override
  void initState() {
    super.initState();
    _open(dayKey(ref.read(clockProvider)()));
  }

  @override
  void dispose() {
    _minutes.dispose();
    _note.dispose();
    super.dispose();
  }

  void _open(String day) {
    final e = ref.read(notesProvider)[day];
    _day = day;
    _minutes.text = e == null || e.minutes == 0 ? '' : '${e.minutes}';
    _note.text = e?.note ?? '';
  }

  int get _min => int.tryParse(_minutes.text) ?? 0;

  void _add(int n) =>
      setState(() => _minutes.text = '${(_min + n).clamp(0, 1440)}');

  Future<void> _delete(String day) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(tr('ఈ రోజు నోట్ తొలగించాలా?')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(tr('వద్దు')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(tr('అవును')),
          ),
        ],
      ),
    );
    if (!(yes ?? false)) return;
    ref.read(notesProvider.notifier).remove(day);
    if (day == _day) setState(() => _open(_day));
  }

  @override
  Widget build(BuildContext context) {
    final notes = ref.watch(notesProvider);
    final today = dayKey(ref.watch(clockProvider)());
    final days = notes.keys.toList()..sort((a, b) => b.compareTo(a));
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(tr('సాధన నోట్స్'))),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              _day == today ? '${tr('ఈ రోజు')} ($_day)' : _day,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _minutes,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(4),
              ],
              decoration: InputDecoration(
                labelText: tr('ధ్యాన సమయం (నిమిషాలు)'),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final n in const [5, 10, 15])
                  ActionChip(label: Text('+$n'), onPressed: () => _add(n)),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _note,
              minLines: 3,
              maxLines: 8,
              decoration: InputDecoration(
                labelText: tr('నా నోట్'),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () {
                ref.read(notesProvider.notifier).save(_day, _min, _note.text);
                ScaffoldMessenger.of(context)
                    .showSnackBar(SnackBar(content: Text(tr('భద్రపరచాను'))));
              },
              child: Text(tr('భద్రపరచు')),
            ),
            const SizedBox(height: 8),
            Text(
              tr('ఈ నోట్స్ ఈ ఫోన్‌లోనే ఉంటాయి, ఎక్కడికీ వెళ్లవు.'),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            if (days.isNotEmpty)
              Text(tr('గత నోట్స్'), style: theme.textTheme.titleMedium),
            for (final d in days)
              Card(
                child: ListTile(
                  selected: d == _day,
                  onTap: () => setState(() => _open(d)),
                  title: Text('$d · ${notes[d]!.minutes} ${tr('నిమిషాలు')}'),
                  subtitle: notes[d]!.note.isEmpty
                      ? null
                      : Text(
                          notes[d]!.note,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                  trailing: IconButton(
                    tooltip: tr('తొలగించు'),
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => _delete(d),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
