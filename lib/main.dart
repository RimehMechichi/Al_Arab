import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/core.dart';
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

  if (articlesBox.isEmpty) {
    final articles = FeedSeed.articles(DateTime.now());
    await articlesBox.putAll({
      for (final article in articles) article.id: article,
    });
  }

  final dataSource = FeedLocalDataSourceImpl(
    articlesBox: articlesBox,
    bookmarksBox: bookmarksBox,
  );
  final repository = HiveFeedRepository(localDataSource: dataSource);

  runApp(AlArabApp(repository: repository));
}

class AlArabApp extends StatefulWidget {
  final HiveFeedRepository repository;

  const AlArabApp({super.key, required this.repository});

  @override
  State<AlArabApp> createState() => _AlArabAppState();
}

class _AlArabAppState extends State<AlArabApp> {
  ThemeMode _themeMode = ThemeMode.light;
  late final _router = createAppRouter(
    onDarkModeChanged: _setDarkMode,
  );

  @override
  void initState() {
    super.initState();
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    final preferences = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _themeMode = preferences.getBool('dark_mode') == true
          ? ThemeMode.dark
          : ThemeMode.light;
    });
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
      locale: const Locale('ar'),
      routerConfig: _router,
      builder: (context, child) => BlocProvider(
        create: (_) => FeedBloc(feedRepository: widget.repository),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        ),
      ),
    );
  }
}
