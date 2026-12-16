import '../core/i18n.dart';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/about/about_screen.dart';
import '../features/ashta_bhairava/detail_screen.dart';
import '../features/ashta_bhairava/gallery_screen.dart';
import '../features/ashta_bhairava/mandala_screen.dart';
import '../features/bookmarks/bookmarks_screen.dart';
import '../features/home/home_screen.dart';
import '../features/japa/history_screen.dart';
import '../features/japa/japa_screen.dart';
import '../features/kalashtami/kalashtami_screen.dart';
import '../features/notes/notes_screen.dart';
import '../features/search/search_screen.dart';
import '../features/sadhana/sadhana_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/ugra/ugra_screen.dart';

GoRouter buildRouter({String initialLocation = '/'}) => GoRouter(
  initialLocation: initialLocation,
  routes: [
    ShellRoute(
      builder: (context, state, child) =>
          _Shell(path: state.uri.path, child: child),
      routes: [
        GoRoute(path: '/', builder: (_, _) => const HomeScreen()),
        GoRoute(path: '/ashta', builder: (_, _) => const GalleryScreen()),
        GoRoute(path: '/about', builder: (_, _) => const AboutScreen()),
        GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
      ],
    ),
    GoRoute(path: '/mandala', builder: (_, _) => const MandalaScreen()),
    GoRoute(path: '/japa', builder: (_, _) => const JapaScreen()),
    GoRoute(path: '/japa/history', builder: (_, _) => const HistoryScreen()),
    GoRoute(path: '/kalashtami', builder: (_, _) => const KalashtamiScreen()),
    GoRoute(path: '/notes', builder: (_, _) => const NotesScreen()),
    GoRoute(path: '/search', builder: (_, _) => const SearchScreen()),
    GoRoute(path: '/bookmarks', builder: (_, _) => const BookmarksScreen()),
    GoRoute(path: '/sadhana', builder: (_, _) => const SadhanaScreen()),
    GoRoute(
      path: '/sadhana/:id',
      builder: (_, state) =>
          SadhanaSectionScreen(id: state.pathParameters['id']!),
    ),
    GoRoute(path: '/ugra', builder: (_, _) => const UgraScreen()),
    GoRoute(
      path: '/ugra/:id',
      builder: (_, state) => UgraDetailScreen(id: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/bhairava/:id',
      builder: (_, state) => DetailScreen(id: state.pathParameters['id']!),
    ),
  ],
);

class _Shell extends StatelessWidget {
  const _Shell({required this.path, required this.child});

  final String path;
  final Widget child;

  static const _paths = ['/', '/ashta', '/about', '/settings'];

  @override
  Widget build(BuildContext context) {
    final index = _paths.indexOf(path);
    return PopScope(
      canPop: index <= 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go('/');
      },
      child: Scaffold(
        body: child,
        bottomNavigationBar: NavigationBar(
          selectedIndex: index < 0 ? 0 : index,
          onDestinationSelected: (i) => context.go(_paths[i]),
          destinations: [
            NavigationDestination(icon: Icon(Icons.home), label: tr('హోమ్')),
            NavigationDestination(
              icon: Icon(Icons.grid_view),
              label: tr('భైరవులు'),
            ),
            NavigationDestination(icon: Icon(Icons.info), label: tr('గురించి')),
            NavigationDestination(
              icon: Icon(Icons.settings),
              label: tr('సెట్టింగ్స్'),
            ),
          ],
        ),
      ),
    );
  }
}
