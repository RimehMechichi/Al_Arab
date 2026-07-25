import 'package:flutter/material.dart';

import '../../core/core.dart';

class AppDrawerScope extends InheritedWidget {
  const AppDrawerScope({
    super.key,
    required this.openDrawer,
    required super.child,
  });

  final VoidCallback openDrawer;

  static void open(BuildContext context) {
    context.getInheritedWidgetOfExactType<AppDrawerScope>()?.openDrawer();
  }

  @override
  bool updateShouldNotify(AppDrawerScope oldWidget) =>
      openDrawer != oldWidget.openDrawer;
}

class AppSideDrawer extends StatelessWidget {
  const AppSideDrawer({
    super.key,
    required this.onHomeSelected,
    required this.onSectionSelected,
    required this.onRouteSelected,
  });

  final VoidCallback onHomeSelected;
  final ValueChanged<String> onSectionSelected;
  final ValueChanged<String> onRouteSelected;

  static const _sections = <_DrawerSection>[
    _DrawerSection('أخبار', Icons.article_outlined),
    _DrawerSection('في العمق', Icons.travel_explore_rounded),
    _DrawerSection('اقتصاد', Icons.trending_up_rounded),
    _DrawerSection('وجوه', Icons.people_alt_outlined),
    _DrawerSection('أفكار', Icons.lightbulb_outline_rounded),
    _DrawerSection('حياة وتحقيقات', Icons.fact_check_outlined),
    _DrawerSection('ثقافة', Icons.palette_outlined),
    _DrawerSection('السلام السياسي وتسامح', Icons.handshake_outlined),
    _DrawerSection('منوعات', Icons.auto_awesome_outlined),
    _DrawerSection('أسرة', Icons.family_restroom_rounded),
    _DrawerSection('ميديا وأونلاين', Icons.language_rounded),
    _DrawerSection('رياضة', Icons.sports_soccer_rounded),
    _DrawerSection('أضداد', Icons.compare_arrows_rounded),
  ];

  void _closeThen(BuildContext context, VoidCallback action) {
    Navigator.of(context).pop();
    action();
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      width: MediaQuery.sizeOf(context).width.clamp(280, 360).toDouble(),
      backgroundColor: AppColors.primary,
      shape: const RoundedRectangleBorder(),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 10),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'العرب',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'إغلاق القائمة',
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(
                        Icons.close_rounded,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, color: Color(0x33FFFFFF)),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  children: [
                    _DrawerTile(
                      label: 'الرئيسية',
                      icon: Icons.home_rounded,
                      onTap: () => _closeThen(context, onHomeSelected),
                    ),
                    for (final section in _sections) ...[
                      if (section.label == 'اقتصاد')
                        _DrawerTile(
                          label: 'آراء',
                          icon: Icons.edit_note_rounded,
                          onTap: () => _closeThen(
                            context,
                            () => onRouteSelected(AppRoutes.categories),
                          ),
                        ),
                      if (section.label == 'منوعات')
                        _DrawerTile(
                          label: 'فيديو',
                          icon: Icons.play_circle_outline_rounded,
                          onTap: () => _closeThen(
                            context,
                            () => onRouteSelected(AppRoutes.videos),
                          ),
                        ),
                      _DrawerTile(
                        label: section.label,
                        icon: section.icon,
                        onTap: () => _closeThen(
                          context,
                          () => onSectionSelected(section.label),
                        ),
                      ),
                    ],
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: Divider(height: 12, color: Color(0x33FFFFFF)),
                    ),
                    _DrawerTile(
                      label: 'العدد الورقي - أرشيف الأعداد',
                      icon: Icons.newspaper_rounded,
                      emphasized: true,
                      onTap: () => _closeThen(
                        context,
                        () => onRouteSelected(AppRoutes.issues),
                      ),
                    ),
                    _DrawerTile(
                      label: 'محفوظاتي',
                      icon: Icons.bookmark_border_rounded,
                      onTap: () => _closeThen(
                        context,
                        () => onRouteSelected(AppRoutes.bookmarks),
                      ),
                    ),
                    _DrawerTile(
                      label: 'الإشعارات',
                      icon: Icons.notifications_none_rounded,
                      onTap: () => _closeThen(
                        context,
                        () => onRouteSelected(AppRoutes.notifications),
                      ),
                    ),
                    _DrawerTile(
                      label: 'حسابي',
                      icon: Icons.person_outline_rounded,
                      onTap: () => _closeThen(
                        context,
                        () => onRouteSelected(AppRoutes.profile),
                      ),
                    ),
                    _DrawerTile(
                      label: 'اتصل بنا',
                      icon: Icons.mail_outline_rounded,
                      onTap: () => _closeThen(
                        context,
                        () => onRouteSelected(AppRoutes.contact),
                      ),
                    ),
                    _DrawerTile(
                      label: 'عن صحيفة العرب',
                      icon: Icons.info_outline_rounded,
                      onTap: () => _closeThen(
                        context,
                        () => onRouteSelected(AppRoutes.about),
                      ),
                    ),
                    _DrawerTile(
                      label: 'سياسة الخصوصية',
                      icon: Icons.privacy_tip_outlined,
                      onTap: () => _closeThen(
                        context,
                        () => onRouteSelected(AppRoutes.privacy),
                      ),
                    ),
                  ],
                ),
              ),
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'صحيفة العرب',
                  style: TextStyle(color: Color(0xB3FFFFFF), fontSize: 12),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DrawerTile extends StatelessWidget {
  const _DrawerTile({
    required this.label,
    required this.icon,
    required this.onTap,
    this.emphasized = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool emphasized;

  @override
  Widget build(BuildContext context) => Material(
    color: emphasized ? const Color(0x22FFFFFF) : Colors.transparent,
    child: InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: Color(0x1FFFFFFF))),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white, size: 21),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: emphasized ? FontWeight.w800 : FontWeight.w600,
                ),
              ),
            ),
            const Icon(
              Icons.chevron_left_rounded,
              color: Color(0x99FFFFFF),
              size: 19,
            ),
          ],
        ),
      ),
    ),
  );
}

class _DrawerSection {
  const _DrawerSection(this.label, this.icon);

  final String label;
  final IconData icon;
}
