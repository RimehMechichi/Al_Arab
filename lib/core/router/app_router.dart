import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../features/Auth/auth.dart';
import '../../features/Feed/domain/entities/article_entity.dart';
import '../../features/Feed/presentation/pages/article_detail_page.dart';
import '../../features/Feed/presentation/pages/bookmarks_page.dart';
import '../../features/Feed/presentation/pages/hive_feed_page.dart';
import '../../features/Feed/presentation/pages/opinion_articles_page.dart';
import '../../features/Feed/presentation/pages/search_page.dart';
import '../../features/Feed/presentation/bloc/feed_bloc.dart';
import '../../features/Notifications/presentation/pages/notifications_page.dart';
import '../../features/information/presentation/pages/about_page.dart';
import '../../features/information/presentation/pages/contact_page.dart';
import '../../features/information/presentation/pages/privacy_page.dart';
import '../../features/Profile/presentation/pages/profile_page.dart';
import '../../features/onboarding/presentation/pages/interests_page.dart';
import '../../features/onboarding/presentation/pages/onboarding_screen.dart';
import '../../features/onboarding/presentation/pages/splash_screen.dart';
import '../../features/newspaper/presentation/pages/issues_page.dart';
import '../../features/video/presentation/pages/videos_page.dart';
import '../preferences/interest_preferences.dart';
import 'app_router_shell.dart';
import 'app_routes.dart';

GoRouter createAppRouter({required ValueChanged<bool> onDarkModeChanged}) =>
    GoRouter(
      initialLocation: AppRoutes.splashPath,
      routes: [
        GoRoute(
          path: AppRoutes.splashPath,
          name: AppRoutes.splash,
          builder: (_, _) => const SplashScreen(),
        ),
        GoRoute(
          path: AppRoutes.onboardingPath,
          name: AppRoutes.onboarding,
          pageBuilder: (_, state) => CustomTransitionPage<void>(
            key: state.pageKey,
            transitionDuration: const Duration(milliseconds: 450),
            child: const OnboardingScreen(),
            transitionsBuilder: (_, animation, _, child) =>
                FadeTransition(opacity: animation, child: child),
          ),
        ),
        GoRoute(
          path: AppRoutes.loginPath,
          name: AppRoutes.login,
          builder: (context, state) => LoginPage(
            onLoginSuccess: () => _handleAuthenticationSuccess(context),
          ),
        ),
        GoRoute(
          path: AppRoutes.interestsPath,
          name: AppRoutes.interests,
          builder: (context, state) {
            final authState = context.read<AuthBloc>().state;
            return InterestsPage(
              userId: authState is AuthAuthenticated ? authState.user.id : null,
              onCompleted: () => context.goNamed(AppRoutes.home),
            );
          },
        ),
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) =>
              AppRouterShell(navigationShell: navigationShell),
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.homePath,
                  name: AppRoutes.home,
                  builder: (_, state) => HiveFeedPage(
                    initialSection: state.uri.queryParameters['section'],
                  ),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.categoriesPath,
                  name: AppRoutes.categories,
                  builder: (context, state) => BlocProvider(
                    create: (_) => FeedBloc(
                      feedRepository: context.read<FeedBloc>().feedRepository,
                    ),
                    child: const OpinionArticlesPage(),
                  ),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.videosPath,
                  name: AppRoutes.videos,
                  builder: (_, _) => const VideosPage(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.bookmarksPath,
                  name: AppRoutes.bookmarks,
                  builder: (_, _) => const BookmarksPage(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.profilePath,
                  name: AppRoutes.profile,
                  builder: (context, state) => ProfilePage(
                    onLogout: () {
                      context.read<AuthBloc>().add(const SignOutRequested());
                      context.goNamed(AppRoutes.login);
                    },
                    onDarkModeChanged: onDarkModeChanged,
                  ),
                ),
              ],
            ),
          ],
        ),
        GoRoute(
          path: AppRoutes.issuesPath,
          name: AppRoutes.issues,
          builder: (_, _) => const IssuesPage(),
        ),
        GoRoute(
          path: AppRoutes.notificationsPath,
          name: AppRoutes.notifications,
          builder: (_, _) => const NotificationsPage(),
        ),
        GoRoute(
          path: AppRoutes.contactPath,
          name: AppRoutes.contact,
          builder: (_, _) => const ContactPage(),
        ),
        GoRoute(
          path: AppRoutes.aboutPath,
          name: AppRoutes.about,
          builder: (_, _) => const AboutPage(),
        ),
        GoRoute(
          path: AppRoutes.privacyPath,
          name: AppRoutes.privacy,
          builder: (_, _) => const PrivacyPage(),
        ),
        GoRoute(
          path: AppRoutes.searchPath,
          name: AppRoutes.search,
          builder: (_, _) => const SearchPage(),
        ),
        GoRoute(
          path: AppRoutes.articlePath,
          name: AppRoutes.article,
          builder: (context, state) {
            final article = state.extra;
            if (article is! ArticleEntity) {
              return const Scaffold(
                body: Center(child: Text('الخبر غير متاح')),
              );
            }
            return ArticleDetailPage(article: article);
          },
        ),
      ],
    );

Future<void> _handleAuthenticationSuccess(BuildContext context) async {
  final authState = context.read<AuthBloc>().state;
  if (authState is! AuthAuthenticated) {
    final completed = await InterestPreferences.hasCompletedOnboarding();
    if (!context.mounted) return;
    context.goNamed(completed ? AppRoutes.home : AppRoutes.interests);
    return;
  }
  final completed =
      !authState.user.isNewUser &&
      await InterestPreferences.hasCompletedOnboarding(
        userId: authState.user.id,
      );
  if (!context.mounted) return;
  context.goNamed(completed ? AppRoutes.home : AppRoutes.interests);
}
