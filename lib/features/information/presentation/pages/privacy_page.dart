import 'package:flutter/material.dart';

import '../../../../core/core.dart';
import '../widgets/information_page_template.dart';

class PrivacyPage extends StatelessWidget {
  const PrivacyPage({super.key});

  static const _sections = [
    (
      'البيانات التي يستخدمها التطبيق',
      'يحفظ التطبيق اهتماماتك، المقالات المحفوظة، سجل البحث وتفضيلات العرض '
          'لتقديم تجربة مخصصة على جهازك.',
      Icons.storage_outlined,
    ),
    (
      'تسجيل الدخول',
      'عند اختيار تسجيل الدخول عبر البريد أو Google أو Facebook، تتم معالجة '
          'بيانات المصادقة بواسطة مزود الخدمة وFirebase وفق إعدادات حسابك.',
      Icons.shield_outlined,
    ),
    (
      'الإشعارات والمحتوى',
      'قد يستخدم التطبيق اتصال الإنترنت لجلب الأخبار والأعداد والتنبيهات. '
          'لا يبيع التطبيق بياناتك الشخصية.',
      Icons.notifications_none_rounded,
    ),
    (
      'التحكم في بياناتك',
      'يمكنك تسجيل الخروج في أي وقت، وإزالة المقالات المحفوظة، أو حذف '
          'البيانات المحلية من إعدادات التطبيق في نظام الهاتف.',
      Icons.manage_accounts_outlined,
    ),
    (
      'الأمان',
      'نستخدم خدمات النظام ومزودي المصادقة المعتمدين لحماية جلسة الدخول. '
          'لا تحفظ كلمة مرور حساب Google أو Facebook داخل التطبيق.',
      Icons.lock_outline_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) => InformationPageTemplate(
    title: 'سياسة الخصوصية',
    subtitle: 'بياناتك وخياراتك داخل تطبيق العرب',
    icon: Icons.privacy_tip_outlined,
    children: [
      const InformationSurfaceCard(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: Color(0x1F9C1B20),
              child: Icon(
                Icons.verified_user_outlined,
                color: AppColors.primary,
              ),
            ),
            SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'خصوصيتك مهمة لنا',
                    style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
                  ),
                  SizedBox(height: AppSpacing.xs),
                  Text(
                    'يوضح هذا الملخص كيف يتعامل تطبيق العرب مع بياناتك أثناء استخدامه.',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: AppSpacing.lg),
      const InformationSectionTitle(title: 'كيف نتعامل مع البيانات'),
      const SizedBox(height: AppSpacing.md),
      for (final section in _sections) ...[
        _PrivacyCard(title: section.$1, body: section.$2, icon: section.$3),
        const SizedBox(height: AppSpacing.md),
      ],
      Text(
        'آخر تحديث: يوليو 2026',
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodySmall,
      ),
    ],
  );
}

class _PrivacyCard extends StatelessWidget {
  const _PrivacyCard({
    required this.title,
    required this.body,
    required this.icon,
  });

  final String title;
  final String body;
  final IconData icon;

  @override
  Widget build(BuildContext context) => InformationSurfaceCard(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          backgroundColor: const Color(0x1F9C1B20),
          child: Icon(icon, color: AppColors.primary),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(body),
            ],
          ),
        ),
      ],
    ),
  );
}
