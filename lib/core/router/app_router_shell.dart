import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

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
    const pushedRoutes = {
      AppRoutes.issues,
      AppRoutes.notifications,
      AppRoutes.contact,
      AppRoutes.about,
      AppRoutes.privacy,
    };
    if (pushedRoutes.contains(route)) {
      context.pushNamed(route);
      return;
    }
    context.goNamed(route);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    key: _scaffoldKey,
    drawer: AppSideDrawer(
      onHomeSelected: _goHome,
      onSectionSelected: (section) => _goHome(section: section),
      onRouteSelected: _goToRoute,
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
