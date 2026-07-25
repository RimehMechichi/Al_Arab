import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/core.dart';
import '../widgets/information_page_template.dart';

class ContactPage extends StatefulWidget {
  const ContactPage({super.key});

  @override
  State<ContactPage> createState() => _ContactPageState();
}

class _ContactPageState extends State<ContactPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _messageController = TextEditingController();
  String _topic = 'ملاحظة عامة';

  static const _topics = [
    'ملاحظة عامة',
    'تصحيح خبر',
    'اقتراح موضوع',
    'مشكلة في التطبيق',
    'إعلان أو شراكة',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  String get _formattedMessage =>
      'إلى فريق صحيفة العرب\n'
      'الموضوع: $_topic\n'
      'الاسم: ${_nameController.text.trim()}\n\n'
      '${_messageController.text.trim()}';

  Future<void> _shareMessage() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    await SharePlus.instance.share(
      ShareParams(
        subject: 'تواصل مع صحيفة العرب - $_topic',
        text: _formattedMessage,
      ),
    );
  }

  Future<void> _copyMessage() async {
    if (!_formKey.currentState!.validate()) return;
    await Clipboard.setData(ClipboardData(text: _formattedMessage));
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('تم نسخ الرسالة')));
  }

  @override
  Widget build(BuildContext context) => InformationPageTemplate(
    title: 'اتصل بنا',
    subtitle: 'شاركنا ملاحظتك أو اقتراحك',
    icon: Icons.mail_outline_rounded,
    children: [
      const InformationSurfaceCard(child: _ContactIntro()),
      const SizedBox(height: AppSpacing.lg),
      const InformationSectionTitle(title: 'اكتب رسالتك'),
      const SizedBox(height: AppSpacing.md),
      Form(
        key: _formKey,
        child: Column(
          children: [
            InformationSurfaceCard(
              child: Column(
                children: [
                  TextFormField(
                    controller: _nameController,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'الاسم',
                      prefixIcon: Icon(Icons.person_outline_rounded),
                    ),
                    validator: (value) =>
                        value == null || value.trim().length < 2
                        ? 'يرجى إدخال الاسم'
                        : null,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  DropdownButtonFormField<String>(
                    initialValue: _topic,
                    decoration: const InputDecoration(
                      labelText: 'نوع الرسالة',
                      prefixIcon: Icon(Icons.topic_outlined),
                    ),
                    items: [
                      for (final topic in _topics)
                        DropdownMenuItem(value: topic, child: Text(topic)),
                    ],
                    onChanged: (value) {
                      if (value != null) setState(() => _topic = value);
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextFormField(
                    controller: _messageController,
                    minLines: 5,
                    maxLines: 9,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'الرسالة',
                      alignLabelWithHint: true,
                      prefixIcon: Padding(
                        padding: EdgeInsets.only(bottom: 94),
                        child: Icon(Icons.message_outlined),
                      ),
                    ),
                    validator: (value) =>
                        value == null || value.trim().length < 10
                        ? 'يرجى كتابة رسالة لا تقل عن 10 أحرف'
                        : null,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            FilledButton.icon(
              onPressed: _shareMessage,
              icon: const Icon(Icons.send_rounded),
              label: const Text('إرسال عبر تطبيقات الجهاز'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                minimumSize: const Size.fromHeight(52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            OutlinedButton.icon(
              onPressed: _copyMessage,
              icon: const Icon(Icons.copy_rounded),
              label: const Text('نسخ الرسالة'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                minimumSize: const Size.fromHeight(48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

class _ContactIntro extends StatelessWidget {
  const _ContactIntro();

  @override
  Widget build(BuildContext context) => const Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      CircleAvatar(
        radius: 24,
        backgroundColor: Color(0x1F9C1B20),
        child: Icon(Icons.support_agent_rounded, color: AppColors.primary),
      ),
      SizedBox(width: AppSpacing.md),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'يسعدنا الاستماع إليك',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
            ),
            SizedBox(height: AppSpacing.xs),
            Text(
              'اكتب ملاحظتك أو اقتراحك، ثم اختر تطبيق البريد أو المراسلة '
              'المناسب من نافذة المشاركة في جهازك.',
            ),
          ],
        ),
      ),
    ],
  );
}
