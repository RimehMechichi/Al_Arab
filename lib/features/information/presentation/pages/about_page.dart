import 'package:flutter/material.dart';

import '../../../../core/core.dart';
import '../widgets/information_page_template.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) => InformationPageTemplate(
    title: 'عن صحيفة العرب',
    subtitle: 'صحافة عربية مستقلة منذ 1977',
    icon: Icons.info_outline_rounded,
    children: [
      InformationSurfaceCard(
        child: Column(
          children: [
            const Icon(
              Icons.newspaper_rounded,
              size: 68,
              color: AppColors.primary,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'العرب',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'خبر • رأي • تحليل',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: AppSpacing.lg),
      const InformationSectionTitle(title: 'رسالتنا'),
      const SizedBox(height: AppSpacing.md),
      const _InfoCard(
        title: 'صحافة عربية مستقلة',
        body:
            'تقدم صحيفة العرب تغطية للأحداث العربية والدولية، إلى جانب '
            'التحليل السياسي والاقتصادي والثقافي والرياضي.',
        icon: Icons.public_rounded,
      ),
      const SizedBox(height: AppSpacing.md),
      const _InfoCard(
        title: 'تجربة مخصصة للهاتف',
        body:
            'يتيح التطبيق قراءة الأخبار، حفظ المقالات، متابعة الاهتمامات، '
            'مشاهدة الفيديو والوصول إلى أرشيف الأعداد من مكان واحد.',
        icon: Icons.phone_android_rounded,
      ),
      const SizedBox(height: AppSpacing.md),
      const _InfoCard(
        title: 'منذ 1977',
        body:
            'العرب صحيفة عربية دولية تأسست في لندن، وتواصل تقديم الخبر '
            'والرأي للقارئ العربي.',
        icon: Icons.history_rounded,
      ),
    ],
  );
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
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
              const SizedBox(height: AppSpacing.sm),
              Text(body, style: Theme.of(context).textTheme.bodyLarge),
            ],
          ),
        ),
      ],
    ),
  );
}
