import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/core.dart';
import '../../../../core/preferences/interest_preferences.dart';

class InterestsPage extends StatefulWidget {
  const InterestsPage({super.key, required this.onCompleted, this.userId});

  final VoidCallback onCompleted;
  final String? userId;

  @override
  State<InterestsPage> createState() => _InterestsPageState();
}

class _InterestsPageState extends State<InterestsPage> {
  static const _interests = <_InterestOption>[
    _InterestOption('سياسة', Icons.account_balance_outlined),
    _InterestOption('اقتصاد', Icons.trending_up_rounded),
    _InterestOption('رأي', Icons.forum_outlined),
    _InterestOption('ثقافة وفنون', Icons.palette_outlined),
    _InterestOption('رياضة', Icons.sports_soccer_outlined),
    _InterestOption('منوعات', Icons.auto_awesome_outlined),
    _InterestOption('فيديو', Icons.play_circle_outline_rounded),
    _InterestOption('العالم', Icons.public_rounded),
    _InterestOption('العدد الورقي', Icons.newspaper_outlined),
  ];

  final Set<String> _selected = {};
  bool _saving = false;

  void _toggle(String value) {
    setState(() {
      if (!_selected.add(value)) _selected.remove(value);
    });
  }

  Future<void> _continue() async {
    if (_selected.isEmpty || _saving) return;
    setState(() => _saving = true);
    await InterestPreferences.save(
      _interests.map((interest) => interest.label).where(_selected.contains),
      userId: widget.userId,
    );
    if (!mounted) return;
    widget.onCompleted();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: const Color(0xFF100F0D),
        systemNavigationBarColor: theme.scaffoldBackgroundColor,
      ),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          backgroundColor: theme.scaffoldBackgroundColor,
          body: SafeArea(
            child: Column(
              children: [
                const _Header(),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
                    itemCount: _interests.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final interest = _interests[index];
                      return _InterestTile(
                        option: interest,
                        selected: _selected.contains(interest.label),
                        onTap: () => _toggle(interest.label),
                      );
                    },
                  ),
                ),
                _ContinueArea(
                  count: _selected.length,
                  saving: _saving,
                  onPressed: _selected.isEmpty ? null : _continue,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 26),
      decoration: const BoxDecoration(
        color: Color(0xFF100F0D),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'العرب',
            style: TextStyle(
              color: Colors.white,
              fontSize: 30,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 24),
          Text(
            'ما الذي يهمّك؟',
            style: TextStyle(
              color: Colors.white,
              fontSize: 25,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'اختر المواضيع التي تفضّلها لنُعدّ لك موجزاً يناسب اهتماماتك.',
            style: TextStyle(
              color: Color(0xFFD4CCC3),
              fontSize: 14,
              height: 1.55,
            ),
          ),
        ],
      ),
    );
  }
}

class _InterestTile extends StatelessWidget {
  const _InterestTile({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final _InterestOption option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected
            ? AppColors.primary.withValues(alpha: .12)
            : colors.surface,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            constraints: const BoxConstraints(minHeight: 68),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: selected ? AppColors.primary : colors.outlineVariant,
                width: selected ? 1.5 : 1,
              ),
            ),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: selected
                        ? AppColors.primary
                        : colors.surfaceContainerHighest,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    option.icon,
                    size: 21,
                    color: selected ? Colors.white : colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    option.label,
                    style: TextStyle(
                      color: colors.onSurface,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  child: selected
                      ? const Icon(
                          Icons.check_circle_rounded,
                          key: ValueKey('selected'),
                          color: AppColors.primary,
                          size: 25,
                        )
                      : Icon(
                          Icons.add_circle_outline_rounded,
                          key: ValueKey('unselected'),
                          color: colors.onSurfaceVariant,
                          size: 25,
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ContinueArea extends StatelessWidget {
  const _ContinueArea({
    required this.count,
    required this.saving,
    required this.onPressed,
  });

  final int count;
  final bool saving;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        border: Border(top: BorderSide(color: colors.outlineVariant)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 150),
            child: Text(
              count == 0
                  ? 'اختر موضوعاً واحداً على الأقل'
                  : 'تم اختيار $count من المواضيع',
              key: ValueKey(count),
              style: TextStyle(
                color: count == 0 ? colors.onSurfaceVariant : AppColors.primary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton(
              onPressed: saving ? null : onPressed,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                disabledBackgroundColor: colors.surfaceContainerHighest,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: saving
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: Colors.white,
                      ),
                    )
                  : const Text(
                      'متابعة إلى موجزي',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InterestOption {
  const _InterestOption(this.label, this.icon);

  final String label;
  final IconData icon;
}
