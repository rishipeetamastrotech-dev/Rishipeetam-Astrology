import '../../core/i18n.dart';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/widgets.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const OfficialLogo(),
          const SizedBox(height: 20),
          Text(
            tr('మహాకాల భైరవ తంత్ర సాధన'),
            textAlign: TextAlign.center,
            style: text.headlineSmall,
          ),
          const SizedBox(height: 20),
          _Entry(
            icon: Icons.grid_view,
            title: tr('అష్ట భైరవులు'),
            onTap: () => context.go('/ashta'),
          ),
          const SizedBox(height: 12),
          _Entry(
            icon: Icons.blur_circular,
            title: tr('అష్ట భైరవ మండలం'),
            onTap: () => context.push('/mandala'),
          ),
          const SizedBox(height: 12),
          _Entry(
            icon: Icons.menu_book,
            title: tr('భైరవ సాధన విధానం'),
            onTap: () => context.push('/sadhana'),
          ),
          const SizedBox(height: 12),
          _Entry(
            icon: Icons.local_fire_department,
            title: tr('ఉగ్ర సాధనలు'),
            onTap: () => context.push('/ugra'),
          ),
          const SizedBox(height: 12),
          _Entry(
            icon: Icons.touch_app,
            title: tr('జప మాల'),
            onTap: () => context.push('/japa'),
          ),
          const SizedBox(height: 12),
          _Entry(
            icon: Icons.bar_chart,
            title: tr('జప చరిత్ర'),
            onTap: () => context.push('/japa/history'),
          ),
          const SizedBox(height: 12),
          _Entry(
            icon: Icons.nightlight_round,
            title: tr('కాలాష్టమి'),
            onTap: () => context.push('/kalashtami'),
          ),
          const SizedBox(height: 12),
          _Entry(
            icon: Icons.edit_note,
            title: tr('సాధన నోట్స్'),
            onTap: () => context.push('/notes'),
          ),
          const SizedBox(height: 12),
          _Entry(
            icon: Icons.search,
            title: tr('వెతుకు'),
            onTap: () => context.push('/search'),
          ),
          const SizedBox(height: 12),
          _Entry(
            icon: Icons.star,
            title: tr('బుక్‌మార్క్‌లు'),
            onTap: () => context.push('/bookmarks'),
          ),
        ],
      ),
    );
  }
}

class _Entry extends StatelessWidget {
  const _Entry({required this.icon, required this.title, required this.onTap});

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      leading: Icon(icon, size: 32),
      title: Text(title, style: Theme.of(context).textTheme.titleLarge),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    ),
  );
}
