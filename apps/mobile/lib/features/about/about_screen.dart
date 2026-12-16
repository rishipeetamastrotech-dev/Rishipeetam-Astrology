import '../../core/i18n.dart';

import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/widgets.dart';

const whatsappNumber = '919441949091';

const _address =
    '101, Bliss Paradise, Shilpa Layout, Road No. 2, Hitech City, Hyderabad';

/// Label, value shown, icon, link.
final rishipeetamLinks = <(String, String, IconData, Uri)>[
  (
    'WhatsApp',
    '+91 9441949091',
    Icons.chat,
    Uri.https('wa.me', '/$whatsappNumber'),
  ),
  (
    'WhatsApp Channel',
    'Rishipeetam',
    Icons.campaign,
    Uri.https('whatsapp.com', '/channel/0029Vb9MjLk0G0XgMgCly443'),
  ),
  (
    'Instagram',
    '@rishipeetam',
    Icons.photo_camera,
    Uri.https('www.instagram.com', '/rishipeetam'),
  ),
  (
    'YouTube',
    '@rishipeetam',
    Icons.play_circle_fill,
    Uri.https('youtube.com', '/@rishipeetam'),
  ),
  (
    'Email',
    'support@rishipeetam.com',
    Icons.email,
    Uri(scheme: 'mailto', path: 'support@rishipeetam.com'),
  ),
  ('Website', 'rishipeetam.com', Icons.language, Uri.https('rishipeetam.com')),
  (
    'చిరునామా',
    _address,
    Icons.location_on,
    Uri.https('www.google.com', '/maps/search/', {
      'api': '1',
      'query': _address,
    }),
  ),
];

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  Future<void> _chat(BuildContext context, String message) async {
    final messenger = ScaffoldMessenger.of(context);
    final uri = Uri.https('wa.me', '/$whatsappNumber', {'text': message});
    var opened = false;
    try {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } on Exception {
      opened = false;
    }
    if (!opened) {
      messenger.showSnackBar(
        SnackBar(content: Text(tr('WhatsApp తెరవలేకపోయాం. +91 9441949091'))),
      );
    }
  }

  Future<void> _open(BuildContext context, Uri uri, String value) async {
    final messenger = ScaffoldMessenger.of(context);
    var opened = false;
    try {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } on Exception {
      opened = false;
    }
    if (!opened) messenger.showSnackBar(SnackBar(content: Text(value)));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(tr('రిషిపీఠం గురించి'))),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const OfficialLogo(),
        const SizedBox(height: 16),
        Text(
          tr(
            'ఈ app చదువుకోవడానికి మాత్రమే. ఇది గురువుకు, దీక్షకు '
            'ప్రత్యామ్నాయం కాదు.',
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        for (final (label, message) in [
          (tr('సంప్రదింపు'), 'నమస్కారం, సంప్రదింపు వివరాలు కావాలి.'),
          (tr('సాధన విచారణ'), 'నమస్కారం, సాధన గురించి అడగాలి.'),
          (tr('పూజ సేవలు'), 'నమస్కారం, పూజ సేవల వివరాలు కావాలి.'),
        ]) ...[
          FilledButton.icon(
            onPressed: () => _chat(context, tr(message)),
            icon: const Icon(Icons.chat),
            label: Text('WhatsApp – ${tr(label)}'),
          ),
          const SizedBox(height: 8),
        ],
        const SizedBox(height: 16),
        for (final (label, value, icon, uri) in rishipeetamLinks)
          Card(
            child: ListTile(
              leading: Icon(icon),
              title: Text(tr(label)),
              subtitle: Text(value),
              trailing: const Icon(Icons.open_in_new, size: 18),
              onTap: () => _open(context, uri, value),
            ),
          ),
      ],
    ),
  );
}
