import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/core.dart';
import 'features/Auth/auth.dart';
import 'features/Feed/feed.dart';
import 'core/router/app_router.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();

  if (!Hive.isAdapterRegistered(1)) {
    Hive.registerAdapter(ArticleModelAdapter());
  }

  final articlesBox = await Hive.openBox<ArticleModel>('feed_articles_v1');
  final bookmarksBox = await Hive.openBox<String>('feed_bookmarks_v1');
  final recentSearchesBox = await Hive.openBox<String>(
    'feed_recent_searches_v1',
  );
  if (recentSearchesBox.isEmpty) {
    await recentSearchesBox.addAll(const [
      'الاتحاد الأوروبي',
      'حزب الله',
      'أستانة',
      'البرلمان الكويتي',
      'اللجنة الدستورية',
      'محمد بن سلمان',
    ]);
  }

  final seedArticles = FeedSeed.articles(DateTime.now());
  for (final seedArticle in seedArticles) {
    final existingArticle = articlesBox.get(seedArticle.id);
    if (existingArticle == null) {
      await articlesBox.put(seedArticle.id, seedArticle);
    } else if (existingArticle.category != seedArticle.category ||
        existingArticle.tags.join('|') != seedArticle.tags.join('|')) {
      await articlesBox.put(
        seedArticle.id,
        existingArticle.copyWith(
          category: seedArticle.category,
          tags: seedArticle.tags,
        ),
      );
    }
  }

  final dataSource = FeedLocalDataSourceImpl(
    articlesBox: articlesBox,
    bookmarksBox: bookmarksBox,
  );
  final repository = HiveFeedRepository(localDataSource: dataSource);
  final searchHistoryRepository = HiveSearchHistoryRepository(
    recentSearchesBox,
  );
  final preferences = await SharedPreferences.getInstance();
  final authRepository = FirebaseAuthRepository(FirebaseAuthDataSource());
  AuthUser? initialUser;
  try {
    initialUser = await RestoreAuthSession(authRepository)();
  } catch (_) {
    // A missing/invalid provider configuration must not prevent app startup.
  }

  runApp(
    AlArabApp(
      authRepository: authRepository,
      initialUser: initialUser,
      repository: repository,
      searchHistoryRepository: searchHistoryRepository,
      initialDarkMode: preferences.getBool('dark_mode') == true,
    ),
  );
}

class AlArabApp extends StatefulWidget {
  final AuthRepository authRepository;
  final AuthUser? initialUser;
  final HiveFeedRepository repository;
  final HiveSearchHistoryRepository searchHistoryRepository;
  final bool initialDarkMode;

  const AlArabApp({
    super.key,
    required this.authRepository,
    required this.initialUser,
    required this.repository,
    required this.searchHistoryRepository,
    required this.initialDarkMode,
  });

  @override
  State<AlArabApp> createState() => _AlArabAppState();
}

class _AlArabAppState extends State<AlArabApp> {
  static const _emailLinksChannel = MethodChannel(
    'com.alarab.news/email_links',
  );

  late ThemeMode _themeMode;
  late final _router = createAppRouter(onDarkModeChanged: _setDarkMode);
  late final AuthBloc _authBloc;

  @override
  void initState() {
    super.initState();
    _themeMode = widget.initialDarkMode ? ThemeMode.dark : ThemeMode.light;
    _authBloc = AuthBloc(
      sendEmailSignInLink: SendEmailSignInLink(widget.authRepository),
      completeEmailLinkSignIn: CompleteEmailLinkSignIn(widget.authRepository),
      signInWithGoogle: SignInWithGoogle(widget.authRepository),
      signInWithFacebook: SignInWithFacebook(widget.authRepository),
      signOutUser: SignOutUser(widget.authRepository),
      initialUser: widget.initialUser,
    );
    _emailLinksChannel.setMethodCallHandler(_handleEmailLinkMethod);
    _readInitialEmailLink();
  }

  Future<void> _readInitialEmailLink() async {
    try {
      final link = await _emailLinksChannel.invokeMethod<String>(
        'getInitialLink',
      );
      if (link != null) _handleEmailLink(link);
    } on MissingPluginException {
      // Native email-link delivery is currently configured on Android.
    }
  }

  Future<void> _handleEmailLinkMethod(MethodCall call) async {
    if (call.method == 'onLink' && call.arguments is String) {
      _handleEmailLink(call.arguments as String);
    }
  }

  void _handleEmailLink(String link) {
    final uri = Uri.tryParse(link);
    if (uri == null) return;
    if (uri.path == '/__/auth/links' ||
        uri.queryParameters['mode'] == 'signIn') {
      _authBloc.add(EmailLinkOpened(emailLink: link));
    }
  }

  @override
  void dispose() {
    _emailLinksChannel.setMethodCallHandler(null);
    _authBloc.close();
    super.dispose();
  }

  Future<void> _setDarkMode(bool enabled) async {
    setState(() => _themeMode = enabled ? ThemeMode.dark : ThemeMode.light);
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool('dark_mode', enabled);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'العرب',
      theme: AppTheme.lightTheme(),
      darkTheme: AppTheme.darkTheme(),
      themeMode: _themeMode,
      themeAnimationDuration: const Duration(milliseconds: 250),
      locale: const Locale('ar'),
      routerConfig: _router,
      builder: (context, child) {
        final theme = Theme.of(context);
        final isDark = theme.brightness == Brightness.dark;
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value:
              (isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
                  .copyWith(
                    statusBarColor: Colors.transparent,
                    systemNavigationBarColor: theme.scaffoldBackgroundColor,
                    systemNavigationBarIconBrightness: isDark
                        ? Brightness.light
                        : Brightness.dark,
                  ),
          child: MultiBlocProvider(
            providers: [
              BlocProvider.value(value: _authBloc),
              BlocProvider(
                create: (_) => FeedBloc(feedRepository: widget.repository),
              ),
              BlocProvider(
                create: (_) => SearchBloc(
                  feedRepository: widget.repository,
                  historyRepository: widget.searchHistoryRepository,
                ),
              ),
            ],
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: child ?? const SizedBox.shrink(),
            ),
          ),
        );
      },
    );
  }
}
