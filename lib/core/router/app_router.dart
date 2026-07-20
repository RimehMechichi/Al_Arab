import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/Auth/presentation/pages/login_page.dart';
import '../../features/Feed/domain/entities/article_entity.dart';
import '../../features/Feed/presentation/pages/article_detail_page.dart';
import '../../features/Feed/presentation/pages/bookmarks_page.dart';
import '../../features/Feed/presentation/pages/feed_page.dart';
import '../../features/Feed/presentation/pages/hive_feed_page.dart';
import '../../features/newspaper/presentation/pages/issues_page.dart';
import '../../features/Notifications/presentation/pages/notifications_page.dart';
import '../../features/Profile/presentation/pages/profile_page.dart';
import 'app_router_shell.dart';
import 'app_routes.dart';

GoRouter createAppRouter({
  required ValueChanged<bool> onDarkModeChanged,
}) => GoRouter(
  initialLocation: AppRoutes.loginPath,
  routes: [
    GoRoute(
      path: AppRoutes.loginPath,
      name: AppRoutes.login,
      builder: (context, state) => LoginPage(
        onLoginSuccess: () => context.goNamed(AppRoutes.home),
      ),
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) =>
          AppRouterShell(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(routes: [
          GoRoute(
            path: AppRoutes.homePath,
            name: AppRoutes.home,
            builder: (_, _) => const HiveFeedPage(),
          ),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
            path: AppRoutes.bookmarksPath,
            name: AppRoutes.bookmarks,
            builder: (_, _) => const BookmarksPage(),
          ),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
            path: AppRoutes.notificationsPath,
            name: AppRoutes.notifications,
            builder: (_, _) => const NotificationsPage(),
          ),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
            path: AppRoutes.issuesPath,
            name: AppRoutes.issues,
            builder: (_, _) => const IssuesPage(),
          ),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
            path: AppRoutes.profilePath,
            name: AppRoutes.profile,
            builder: (context, state) => ProfilePage(
              onLogout: () => context.goNamed(AppRoutes.login),
              onDarkModeChanged: onDarkModeChanged,
            ),
          ),
        ]),
      ],
    ),
    GoRoute(
      path: AppRoutes.feedPath,
      name: AppRoutes.feed,
      builder: (_, _) => const FeedPage(),
    ),
    GoRoute(
      path: AppRoutes.articlePath,
      name: AppRoutes.article,
      builder: (context, state) {
        final article = state.extra;
        if (article is! ArticleEntity) {
          return const Scaffold(body: Center(child: Text('الخبر غير متاح')));
        }
        return ArticleDetailPage(article: article);
      },
    ),
  ],
);
