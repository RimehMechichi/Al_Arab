import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../shared/widgets/app_drawer.dart';
import '../../shared/widgets/bottom_nav.dart';
import 'app_routes.dart';

class AppRouterShell extends StatefulWidget {
  const AppRouterShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  State<AppRouterShell> createState() => _AppRouterShellState();
}

class _AppRouterShellState extends State<AppRouterShell> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  void _goHome({String? section}) {
    context.goNamed(
      AppRoutes.home,
      queryParameters: section == null ? const {} : {'section': section},
    );
  }

  void _goToRoute(String route) {
    if (route == AppRoutes.issues) {
      context.pushNamed(route);
      return;
    }
    context.goNamed(route);
  }

  Future<void> _openWebsite() async {
    final opened = await launchUrl(
      Uri.parse('https://alarab.co.uk'),
      mode: LaunchMode.externalApplication,
    );
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تعذر فتح موقع صحيفة العرب')),
      );
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    key: _scaffoldKey,
    drawer: AppSideDrawer(
      onHomeSelected: _goHome,
      onSectionSelected: (section) => _goHome(section: section),
      onRouteSelected: _goToRoute,
      onWebsiteSelected: _openWebsite,
    ),
    body: AppDrawerScope(
      openDrawer: () => _scaffoldKey.currentState?.openDrawer(),
      child: widget.navigationShell,
    ),
    bottomNavigationBar: AppBottomNavBar(
      currentIndex: widget.navigationShell.currentIndex,
      onTap: (index) => widget.navigationShell.goBranch(
        index,
        initialLocation: index == widget.navigationShell.currentIndex,
      ),
    ),
  );
}
