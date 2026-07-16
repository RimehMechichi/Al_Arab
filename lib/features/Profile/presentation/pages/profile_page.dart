import 'package:flutter/material.dart';

import '../../../../core/core.dart';

class ProfilePage extends StatefulWidget {
  final VoidCallback onLogout;
  final ValueChanged<bool> onDarkModeChanged;

  const ProfilePage({
    super.key,
    required this.onLogout,
    required this.onDarkModeChanged,
  });

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool _breakingNews = true;
  bool _dailyEdition = true;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Theme.of(context).scaffoldBackgroundColor,
    appBar: AppBar(
      title: const Text('حسابي'),
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
    ),
    body: ListView(padding: const EdgeInsets.all(AppSpacing.md), children: [
      const Card(
        elevation: 0,
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.lg),
          child: Row(children: [
            CircleAvatar(radius: 34, backgroundColor: AppColors.primary,
              child: Icon(Icons.person, size: 38, color: Colors.white)),
            SizedBox(width: AppSpacing.md),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('مستخدم العرب', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
              SizedBox(height: 4),
              Text('reader@alarab.co.uk', style: TextStyle(color: AppColors.textSecondary)),
            ]),
          ]),
        ),
      ),
      const SizedBox(height: AppSpacing.md),
      _Section(children: [
        SwitchListTile(
          title: const Text('تنبيهات الأخبار العاجلة'),
          secondary: const Icon(Icons.notifications_active_outlined),
          value: _breakingNews,
          onChanged: (value) => setState(() => _breakingNews = value),
        ),
        SwitchListTile(
          title: const Text('إشعار النسخة اليومية'),
          secondary: const Icon(Icons.newspaper_outlined),
          value: _dailyEdition,
          onChanged: (value) => setState(() => _dailyEdition = value),
        ),
        SwitchListTile(
          title: const Text('الوضع الداكن'),
          secondary: const Icon(Icons.dark_mode_outlined),
          value: Theme.of(context).brightness == Brightness.dark,
          onChanged: widget.onDarkModeChanged,
        ),
      ]),
      const SizedBox(height: AppSpacing.md),
      _Section(children: [
        ListTile(leading: const Icon(Icons.language), title: const Text('اللغة'),
          trailing: const Text('العربية', style: TextStyle(color: AppColors.textSecondary))),
        const ListTile(leading: Icon(Icons.info_outline), title: Text('عن صحيفة العرب'), trailing: Icon(Icons.chevron_left)),
        const ListTile(leading: Icon(Icons.privacy_tip_outlined), title: Text('سياسة الخصوصية'), trailing: Icon(Icons.chevron_left)),
      ]),
      const SizedBox(height: AppSpacing.md),
      OutlinedButton.icon(
        onPressed: widget.onLogout,
        icon: const Icon(Icons.logout),
        label: const Text('تسجيل الخروج'),
        style: OutlinedButton.styleFrom(foregroundColor: AppColors.error, minimumSize: const Size.fromHeight(48)),
      ),
      const SizedBox(height: AppSpacing.md),
      const Text('الإصدار 1.0.0', textAlign: TextAlign.center,
        style: TextStyle(color: AppColors.textHint, fontSize: 12)),
    ]),
  );
}

class _Section extends StatelessWidget {
  final List<Widget> children;
  const _Section({required this.children});

  @override
  Widget build(BuildContext context) => Card(
    elevation: 0,
    child: Column(children: children),
  );
}
