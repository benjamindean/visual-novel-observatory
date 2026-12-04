import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../vn/models/visual_novel.dart';
import '../../vn/models/vn_screenshot.dart';
import '../../vn/screens/home/home_screen.dart';
import '../../vn/screens/home/home_create_filter_screen.dart';
import '../../vn/screens/search/search_screen.dart';
import '../../vn/screens/library/library_screen.dart';
import '../../vn/screens/vn_detail/vn_detail_screen.dart';
import '../../vn/screens/vn_by_developer/vn_by_developer_screen.dart';
import '../../vn/screens/vn_by_tag/vn_by_tag_screen.dart';
import '../../vn/screens/vn_gallery/vn_gallery_screen.dart';
import '../../settings/screens/settings/settings_screen.dart';
import '../../settings/screens/login/login_screen.dart';
import '../../vn/screens/filter/filter_screen.dart';
import '../../vn/models/vn_voice_actor.dart';
import '../../vn/screens/vn_character/character_screen.dart';
import '../../vn/providers/vn_providers.dart';
import 'invalid_route_screen.dart';
import '../../vn/providers/vndb_discovery_providers.dart';
import '../../vn/screens/catalog/catalog_directory_screen.dart';
import '../../vn/screens/catalog/catalog_profile_screen.dart';
import '../../vn/screens/catalog/catalog_works_screen.dart';
import '../../vn/screens/vn_detail/random_vn_screen.dart';
import '../../vn/screens/vn_quotes/vn_quotes_screen.dart';
import '../../vn/screens/vn_staff_credits/vn_staff_credits_screen.dart';

class ScaffoldWithNavBar extends ConsumerWidget {
  final StatefulNavigationShell navigationShell;

  const ScaffoldWithNavBar({super.key, required this.navigationShell});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) {
          if (index == navigationShell.currentIndex) {
            if (index == 1) {
              ref.read(searchDoubleTapProvider.notifier).increment();
            }
          }

          navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          );
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.search_outlined),
            selectedIcon: Icon(Icons.search_rounded),
            label: 'Search',
          ),
          NavigationDestination(
            icon: Icon(Icons.library_books_outlined),
            selectedIcon: Icon(Icons.library_books_rounded),
            label: 'Library',
          ),
        ],
      ),
    );
  }
}

final goRouter = GoRouter(
  initialLocation: '/home',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return ScaffoldWithNavBar(navigationShell: navigationShell);
      },
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/home',
              builder: (context, state) => const HomeScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/search',
              builder: (context, state) => const SearchScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/library',
              builder: (context, state) => const LibraryScreen(),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/settings',
      builder: (context, state) => const SettingsScreen(),
    ),
    GoRoute(
      path: '/filters',
      builder: (context, state) => const FilterScreen(),
    ),
    GoRoute(
      path: '/search/filters',
      builder: (context, state) => const FilterScreen(forSearch: true),
    ),
    GoRoute(
      path: '/random',
      builder: (context, state) => const RandomVnScreen(),
    ),
    GoRoute(
      path: '/catalog',
      builder: (context, state) {
        final target = state.extra;

        return CatalogDirectoryScreen(
          target: target is CatalogDirectoryTarget ? target : null,
        );
      },
    ),
    GoRoute(
      path: '/catalog-profile',
      builder: (context, state) {
        final target = state.extra;

        return target is CatalogProfileId
            ? CatalogProfileScreen(target: target)
            : const InvalidRouteScreen(
                title: 'Entry unavailable',
                message: 'Open this entry from the VNDB catalog.',
              );
      },
    ),
    GoRoute(
      path: '/catalog-works',
      builder: (context, state) {
        final request = state.extra;

        return request is CatalogWorksTarget
            ? CatalogWorksScreen(request: request)
            : const InvalidRouteScreen(
                title: 'Entry unavailable',
                message: 'Open a profile from the VNDB catalog.',
              );
      },
    ),
    GoRoute(
      path: '/staff-credits',
      builder: (context, state) {
        final vnId = state.extra;

        return vnId is String
            ? VnStaffCreditsScreen(vnId: vnId)
            : const InvalidRouteScreen(
                title: 'Visual novel unavailable',
                message: 'Open staff credits from a visual novel.',
              );
      },
    ),
    GoRoute(
      path: '/quotes',
      builder: (context, state) {
        final vnId = state.extra;

        return vnId is String
            ? VnQuotesScreen(vnId: vnId)
            : const InvalidRouteScreen(
                title: 'Visual novel unavailable',
                message: 'Open quotes from a visual novel.',
              );
      },
    ),
    GoRoute(
      path: '/home/create-filter',
      builder: (context, state) => const HomeCreateFilterScreen(),
    ),
    GoRoute(
      path: '/home/edit-filter',
      builder: (context, state) {
        final extra = state.extra;

        if (extra is! String) {
          return const InvalidRouteScreen(
            title: 'Filter Not Found',
            message: 'This filter editor was opened without a valid filter.',
          );
        }

        return HomeCreateFilterScreen(tabId: extra);
      },
    ),
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/detail',
      builder: (context, state) {
        final extra = state.extra;

        if (extra is! VisualNovel) {
          return const InvalidRouteScreen(
            title: 'Visual Novel Not Found',
            message: 'This detail page was opened without a visual novel.',
          );
        }

        return VnDetailScreen(vn: extra);
      },
    ),
    GoRoute(
      path: '/character',
      builder: (context, state) {
        final extra = state.extra;
        VnVoiceActorAssociation? association;
        String? vnId;

        if (extra is VnVoiceActorAssociation) {
          association = extra;
        } else if (extra is Map) {
          final extraAssociation = extra['association'];
          final extraVnId = extra['vnId'];

          if (extraAssociation is VnVoiceActorAssociation) {
            association = extraAssociation;
          }

          if (extraVnId is String) {
            vnId = extraVnId;
          }
        }

        if (association == null) {
          return const InvalidRouteScreen(
            title: 'Character Not Found',
            message: 'This character page was opened without character data.',
          );
        }

        return CharacterScreen(association: association, vnId: vnId);
      },
    ),
    GoRoute(
      path: '/tag-list',
      builder: (context, state) {
        final extra = state.extra;

        if (extra is! Map) {
          return const InvalidRouteScreen(
            title: 'Tag Not Found',
            message: 'This tag page was opened without tag data.',
          );
        }

        final tagId = extra['tagId'];
        final tagName = extra['tagName'];

        if (tagId is! String || tagName is! String) {
          return const InvalidRouteScreen(
            title: 'Tag Not Found',
            message: 'This tag page was opened with invalid tag data.',
          );
        }

        return VnByTagScreen(tagId: tagId, tagName: tagName);
      },
    ),
    GoRoute(
      path: '/developer-list',
      builder: (context, state) {
        final extra = state.extra;

        if (extra is! Map) {
          return const InvalidRouteScreen(
            title: 'Developer Not Found',
            message: 'This developer page was opened without developer data.',
          );
        }

        final developerId = extra['developerId'];
        final developerName = extra['developerName'];

        if (developerId is! String || developerName is! String) {
          return const InvalidRouteScreen(
            title: 'Developer Not Found',
            message: 'This developer page was opened with invalid data.',
          );
        }

        return VnByDeveloperScreen(
          developerId: developerId,
          developerName: developerName,
        );
      },
    ),
    GoRoute(
      path: '/gallery',
      pageBuilder: (context, state) {
        final extra = state.extra;

        if (extra is! Map) {
          return MaterialPage<void>(
            key: state.pageKey,
            child: const InvalidRouteScreen(
              title: 'Gallery Not Found',
              message: 'This gallery was opened without image data.',
            ),
          );
        }

        final screenshots = extra['screenshots'];
        final initialIndex = extra['initialIndex'];

        if (screenshots is! List<VnScreenshot> || initialIndex is! int) {
          return MaterialPage<void>(
            key: state.pageKey,
            child: const InvalidRouteScreen(
              title: 'Gallery Not Found',
              message: 'This gallery was opened with invalid image data.',
            ),
          );
        }

        return CustomTransitionPage<void>(
          key: state.pageKey,
          opaque: false,
          barrierColor: Colors.transparent,
          transitionDuration: const Duration(milliseconds: 150),
          reverseTransitionDuration: const Duration(milliseconds: 150),
          transitionsBuilder:
              (
                context,
                animation,
                secondaryAnimation,
                child,
              ) => FadeTransition(
                opacity: animation,
                child: child,
              ),
          child: VnGalleryScreen(
            screenshots: screenshots,
            initialIndex: initialIndex,
          ),
        );
      },
    ),
  ],
);
