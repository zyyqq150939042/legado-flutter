import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/models/book.dart';
import '../../data/models/book_source.dart';
import '../../data/models/rss_source.dart';
import '../../features/book_source/pages/book_source_debug_page.dart';
import '../../features/book_source/pages/book_source_edit_page.dart';
import '../../features/book_source/pages/book_source_list_page.dart';
import '../../features/bookshelf/pages/book_detail_page.dart';
import '../../features/bookshelf/pages/book_history_page.dart';
import '../../features/bookshelf/pages/bookshelf_page.dart';
import '../../features/explore/pages/explore_page.dart';
import '../../features/explore/pages/search_book_page.dart';
import '../../features/profile/pages/profile_page.dart';
import '../../features/profile/pages/replace_rule_page.dart';
import '../../features/profile/pages/theme_config_page.dart';
import '../../features/profile/pages/webdav_page.dart';
import '../../features/reader/pages/reader_page.dart';
import '../../features/shell/main_shell_page.dart';
import '../../features/subscription/pages/rss_article_list_page.dart';
import '../../features/subscription/pages/subscription_page.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/bookshelf',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            MainShellPage(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/bookshelf',
                builder: (_, __) => const BookshelfPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/explore',
                builder: (_, __) => const ExplorePage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/subscription',
                builder: (_, __) => const SubscriptionPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (_, __) => const ProfilePage(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/reader',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final extra = state.extra;
          if (extra is String) {
            return ReaderPage(bookUrl: extra);
          }
          if (extra is Map<String, dynamic>) {
            return ReaderPage(
              bookUrl: (extra['bookUrl'] ?? '').toString(),
              initialChapterIndex: extra['chapterIndex'] as int?,
            );
          }
          return const Scaffold(body: Center(child: Text('无效的书籍路径')));
        },
      ),
      GoRoute(
        path: '/book-detail',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final book = state.extra as Book;
          return BookDetailPage(initialBook: book);
        },
      ),
      GoRoute(
        path: '/search',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const SearchBookPage(),
      ),
      GoRoute(
        path: '/history',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const BookHistoryPage(),
      ),
      GoRoute(
        path: '/book-sources',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const BookSourceListPage(),
      ),
      GoRoute(
        path: '/book-source-edit',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => BookSourceEditPage(
          initialSource: state.extra as BookSource?,
        ),
      ),
      GoRoute(
        path: '/book-source-debug',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => BookSourceDebugPage(
          source: state.extra as BookSource,
        ),
      ),
      GoRoute(
        path: '/rss-articles',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => RssArticleListPage(
          source: state.extra as RssSource,
        ),
      ),
      GoRoute(
        path: '/theme-config',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const ThemeConfigPage(),
      ),
      GoRoute(
        path: '/replace-rules',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const ReplaceRulePage(),
      ),
      GoRoute(
        path: '/webdav',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const WebDavPage(),
      ),
    ],
  );
});
