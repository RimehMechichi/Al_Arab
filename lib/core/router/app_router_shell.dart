import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme/app_colors.dart';

class AppRouterShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const AppRouterShell({super.key, required this.navigationShell});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: navigationShell,
    bottomNavigationBar: NavigationBar(
      selectedIndex: navigationShell.currentIndex,
      indicatorColor: const Color(0x249C1B20),
      onDestinationSelected: (index) => navigationShell.goBranch(
        index,
        initialLocation: index == navigationShell.currentIndex,
      ),
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home, color: AppColors.primary),
          label: 'الرئيسية',
        ),
        NavigationDestination(
          icon: Icon(Icons.bookmark_border),
          selectedIcon: Icon(Icons.bookmark, color: AppColors.primary),
          label: 'المحفوظات',
        ),
        NavigationDestination(
          icon: Badge(child: Icon(Icons.notifications_outlined)),
          selectedIcon: Badge(child: Icon(Icons.notifications, color: AppColors.primary)),
          label: 'الإشعارات',
        ),
        NavigationDestination(
          icon: Icon(Icons.menu_book_outlined),
          selectedIcon: Icon(Icons.menu_book, color: AppColors.primary),
          label: 'الأعداد',
        ),
        NavigationDestination(
          icon: Icon(Icons.person_outline),
          selectedIcon: Icon(Icons.person, color: AppColors.primary),
          label: 'حسابي',
        ),
      ],
    ),
  );
}
