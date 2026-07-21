import 'package:flutter/material.dart';

import '../../../../core/core.dart';

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  static const _items = [
    ('عاجل', 'تطورات جديدة في أبرز الملفات السياسية العربية', 'منذ 10 دقائق', Icons.campaign_outlined),
    ('اقتصاد', 'الأسواق العربية تبدأ تعاملاتها على ارتفاع', 'منذ ساعة', Icons.trending_up),
    ('رياضة', 'استعدادات مكثفة للمباريات المرتقبة هذا الأسبوع', 'منذ 3 ساعات', Icons.sports_soccer),
    ('العرب', 'صدرت النسخة اليومية الجديدة من صحيفة العرب', 'أمس', Icons.newspaper),
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Theme.of(context).scaffoldBackgroundColor,
    appBar: AppBar(
      title: const Text('الإشعارات'),
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      actions: [TextButton(onPressed: () {}, child: const Text('تحديد الكل كمقروء', style: TextStyle(color: Colors.white)))],
    ),
    body: ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: _items.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (context, index) {
        final item = _items[index];
        return Card(
          elevation: 0,
          color: index < 2
              ? Theme.of(context).colorScheme.primaryContainer
              : Theme.of(context).colorScheme.surface,
          child: ListTile(
            contentPadding: const EdgeInsets.all(AppSpacing.md),
            leading: CircleAvatar(
              backgroundColor: const Color(0x1F9C1B20),
              child: Icon(item.$4, color: AppColors.primary),
            ),
            title: Text(item.$1, style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(item.$2),
                const SizedBox(height: 6),
                Text(
                  item.$3,
                  style: TextStyle(
                    fontSize: 11,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ]),
            ),
            trailing: index < 2 ? const CircleAvatar(radius: 4, backgroundColor: AppColors.accent) : null,
          ),
        );
      },
    ),
  );
}
