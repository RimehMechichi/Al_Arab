import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/core.dart';
import '../../../../core/preferences/interest_preferences.dart';
import '../../../Auth/auth.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({
    super.key,
    required this.onLogout,
    required this.onDarkModeChanged,
  });

  final VoidCallback onLogout;
  final ValueChanged<bool> onDarkModeChanged;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  static const _suggestedInterests = <String>[
    'سياسة',
    'اقتصاد',
    'رأي',
    'ثقافة وفنون',
    'رياضة',
    'منوعات',
    'فيديو',
    'العالم',
    'العدد الورقي',
  ];

  bool _breakingNews = true;
  bool _dailyEdition = true;
  bool _loadingInterests = true;
  List<String> _interests = const [];
  String? _interestUserId;
  bool _interestScopeInitialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final authState = context.read<AuthBloc>().state;
    final userId = authState is AuthAuthenticated ? authState.user.id : null;
    if (_interestScopeInitialized && _interestUserId == userId) return;
    _interestScopeInitialized = true;
    _interestUserId = userId;
    _loadInterests(userId);
  }

  Future<void> _loadInterests(String? userId) async {
    final interests = await InterestPreferences.load(userId: userId);
    if (!mounted) return;
    setState(() {
      _interests = interests;
      _loadingInterests = false;
    });
  }

  Future<void> _openInterestEditor() async {
    final updated = await showModalBottomSheet<List<String>>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _InterestEditor(
        initialInterests: _interests,
        suggestedInterests: _suggestedInterests,
      ),
    );
    if (updated == null) return;
    final uniqueInterests = updated.toSet().toList();
    await InterestPreferences.save(uniqueInterests, userId: _interestUserId);
    if (mounted) setState(() => _interests = uniqueInterests);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final authUser = context.select<AuthBloc, AuthUser?>((bloc) {
      final state = bloc.state;
      return state is AuthAuthenticated ? state.user : null;
    });
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              AppSpacing.xl,
            ),
            children: [
              const _PageTitle(),
              const SizedBox(height: AppSpacing.md),
              _ProfileCard(user: authUser),
              const SizedBox(height: AppSpacing.lg),
              _SectionTitle(
                title: 'اهتماماتي',
                actionLabel: 'تعديل',
                onAction: _openInterestEditor,
              ),
              const SizedBox(height: AppSpacing.sm),
              _InterestsCard(
                loading: _loadingInterests,
                interests: _interests,
                onAdd: _openInterestEditor,
              ),
              const SizedBox(height: AppSpacing.lg),
              const _SectionTitle(title: 'التفضيلات'),
              const SizedBox(height: AppSpacing.sm),
              _SettingsCard(
                children: [
                  _SettingSwitch(
                    icon: Icons.notifications_active_outlined,
                    title: 'تنبيهات الأخبار العاجلة',
                    value: _breakingNews,
                    onChanged: (value) => setState(() => _breakingNews = value),
                  ),
                  _SettingSwitch(
                    icon: Icons.newspaper_outlined,
                    title: 'إشعار النسخة اليومية',
                    value: _dailyEdition,
                    onChanged: (value) => setState(() => _dailyEdition = value),
                  ),
                  _SettingSwitch(
                    icon: Icons.dark_mode_outlined,
                    title: 'الوضع الداكن',
                    value: theme.brightness == Brightness.dark,
                    onChanged: widget.onDarkModeChanged,
                    showDivider: false,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              const _SectionTitle(title: 'المزيد'),
              const SizedBox(height: AppSpacing.sm),
              _SettingsCard(
                children: [
                  const _SettingLink(
                    icon: Icons.language_rounded,
                    title: 'اللغة',
                    value: 'العربية',
                  ),
                  _SettingLink(
                    icon: Icons.info_outline_rounded,
                    title: 'عن صحيفة العرب',
                    onTap: () => context.pushNamed(AppRoutes.about),
                  ),
                  _SettingLink(
                    icon: Icons.privacy_tip_outlined,
                    title: 'سياسة الخصوصية',
                    onTap: () => context.pushNamed(AppRoutes.privacy),
                    showDivider: false,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              OutlinedButton.icon(
                onPressed: widget.onLogout,
                icon: const Icon(Icons.logout_rounded),
                label: const Text('تسجيل الخروج'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.error,
                  side: const BorderSide(color: AppColors.error),
                  minimumSize: const Size.fromHeight(50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'الإصدار 1.0.0',
                textAlign: TextAlign.center,
                style: theme.textTheme.labelSmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PageTitle extends StatelessWidget {
  const _PageTitle();
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.person_outline_rounded,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(width: 12),
        Text(
          'حسابي',
          style: theme.textTheme.titleLarge?.copyWith(
            fontSize: 22,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.user});

  final AuthUser? user;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final displayName = user?.displayName?.trim();
    final email = user?.email?.trim();
    final photoUrl = user?.photoUrl?.trim();
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          _ProfileAvatar(photoUrl: photoUrl),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  displayName == null || displayName.isEmpty
                      ? 'مستخدم العرب'
                      : displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  email == null || email.isEmpty ? 'زائر' : email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textDirection: TextDirection.ltr,
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileAvatar extends StatelessWidget {
  const _ProfileAvatar({this.photoUrl});

  final String? photoUrl;

  @override
  Widget build(BuildContext context) {
    const fallback = Icon(Icons.person_rounded, size: 34, color: Colors.white);
    return Container(
      width: 64,
      height: 64,
      decoration: const BoxDecoration(
        gradient: AppColors.primaryGradient,
        shape: BoxShape.circle,
      ),
      child: photoUrl == null || photoUrl!.isEmpty
          ? fallback
          : ClipOval(
              child: Image.network(
                photoUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => fallback,
              ),
            ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, this.actionLabel, this.onAction});
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          title,
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
      ),
      if (actionLabel != null)
        TextButton(
          onPressed: onAction,
          child: Text(
            actionLabel!,
            style: const TextStyle(color: AppColors.primary),
          ),
        ),
    ],
  );
}

class _InterestsCard extends StatelessWidget {
  const _InterestsCard({
    required this.loading,
    required this.interests,
    required this.onAdd,
  });
  final bool loading;
  final List<String> interests;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: loading
          ? const Center(
              child: SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          : Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final interest in interests)
                  Chip(
                    label: Text(interest),
                    avatar: const Icon(
                      Icons.check_rounded,
                      size: 16,
                      color: AppColors.primary,
                    ),
                    backgroundColor: theme.colorScheme.surfaceContainerHighest,
                    side: BorderSide.none,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ActionChip(
                  onPressed: onAdd,
                  avatar: const Icon(
                    Icons.add_rounded,
                    size: 18,
                    color: Colors.white,
                  ),
                  label: Text(
                    interests.isEmpty ? 'أضف اهتماماتك' : 'إضافة اهتمام',
                  ),
                  labelStyle: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                  backgroundColor: AppColors.primary,
                  side: BorderSide.none,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ],
            ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.children});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Material(
    color: Theme.of(context).colorScheme.surface,
    borderRadius: BorderRadius.circular(16),
    clipBehavior: Clip.antiAlias,
    child: Column(children: children),
  );
}

class _SettingSwitch extends StatelessWidget {
  const _SettingSwitch({
    required this.icon,
    required this.title,
    required this.value,
    required this.onChanged,
    this.showDivider = true,
  });
  final IconData icon;
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;
  final bool showDivider;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      SwitchListTile(
        secondary: _SettingIcon(icon: icon),
        title: Text(title, style: Theme.of(context).textTheme.bodyMedium),
        value: value,
        onChanged: onChanged,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12),
      ),
      if (showDivider) const Divider(indent: 58),
    ],
  );
}

class _SettingLink extends StatelessWidget {
  const _SettingLink({
    required this.icon,
    required this.title,
    this.value,
    this.onTap,
    this.showDivider = true,
  });
  final IconData icon;
  final String title;
  final String? value;
  final VoidCallback? onTap;
  final bool showDivider;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      ListTile(
        onTap: onTap,
        leading: _SettingIcon(icon: icon),
        title: Text(title, style: Theme.of(context).textTheme.bodyMedium),
        trailing: value == null
            ? const Icon(Icons.chevron_left_rounded, size: 20)
            : Text(value!, style: Theme.of(context).textTheme.bodySmall),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12),
      ),
      if (showDivider) const Divider(indent: 58),
    ],
  );
}

class _SettingIcon extends StatelessWidget {
  const _SettingIcon({required this.icon});
  final IconData icon;
  @override
  Widget build(BuildContext context) => Container(
    width: 34,
    height: 34,
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(10),
    ),
    child: Icon(icon, size: 19, color: AppColors.primary),
  );
}

class _InterestEditor extends StatefulWidget {
  const _InterestEditor({
    required this.initialInterests,
    required this.suggestedInterests,
  });
  final List<String> initialInterests;
  final List<String> suggestedInterests;

  @override
  State<_InterestEditor> createState() => _InterestEditorState();
}

class _InterestEditorState extends State<_InterestEditor> {
  late final Set<String> _selected = widget.initialInterests.toSet();
  final _customController = TextEditingController();

  @override
  void dispose() {
    _customController.dispose();
    super.dispose();
  }

  void _toggle(String interest) => setState(() {
    if (!_selected.add(interest)) _selected.remove(interest);
  });

  void _addCustomInterest() {
    final interest = _customController.text.trim();
    if (interest.isEmpty) return;
    setState(() {
      _selected.add(interest);
      _customController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final choices = {...widget.suggestedInterests, ..._selected}.toList();
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          12,
          AppSpacing.lg,
          MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg,
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.outlineVariant,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'تعديل اهتماماتي',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'اختر المواضيع التي تريد أن تظهر في موجزك.',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final interest in choices)
                    FilterChip(
                      label: Text(interest),
                      selected: _selected.contains(interest),
                      onSelected: (_) => _toggle(interest),
                      selectedColor: AppColors.primary,
                      checkmarkColor: Colors.white,
                      labelStyle: TextStyle(
                        color: _selected.contains(interest)
                            ? Colors.white
                            : theme.colorScheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                      side: BorderSide.none,
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              Text('أضف موضوعاً آخر', style: theme.textTheme.titleSmall),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _customController,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _addCustomInterest(),
                      decoration: const InputDecoration(
                        hintText: 'مثال: سفر أو صحة',
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  IconButton.filled(
                    onPressed: _addCustomInterest,
                    icon: const Icon(Icons.add_rounded),
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              FilledButton(
                onPressed: () => Navigator.pop(context, _selected.toList()),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  minimumSize: const Size.fromHeight(50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'حفظ الاهتمامات (${_selected.length})',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
