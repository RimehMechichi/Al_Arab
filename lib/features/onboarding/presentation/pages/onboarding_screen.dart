import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/core.dart';
import '../../../../shared/widgets/slide_illustrations.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingSlideData {
  const _OnboardingSlideData({
    required this.eyebrow,
    required this.titleSpans,
    required this.description,
    required this.illustration,
  });

  final String eyebrow;
  final List<InlineSpan> titleSpans;
  final String description;
  final Widget illustration;
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pageController = PageController();
  int _currentPage = 0;

  late final List<_OnboardingSlideData> _slides = [
    _OnboardingSlideData(
      eyebrow: 'تغطية شاملة',
      titleSpans: [
        const TextSpan(text: 'أخبار '),
        TextSpan(
          text: 'العالم العربي',
          style: AppText.slideTitle(color: AppColors.red),
        ),
        const TextSpan(text: '\nفي مكان واحد'),
      ],
      description:
          'من الخليج إلى المحيط، نجمع لك أهم الأحداث والقصص فور وقوعها.',
      illustration: const IllustrationStage(child: GlobeIcon()),
    ),
    _OnboardingSlideData(
      eyebrow: 'لحظة بلحظة',
      titleSpans: [
        const TextSpan(text: 'تنبيهات '),
        TextSpan(
          text: 'عاجلة',
          style: AppText.slideTitle(color: AppColors.red),
        ),
        const TextSpan(text: '\nفور حدوثها'),
      ],
      description: 'إشعارات فورية للأخبار العاجلة، حتى لا تفوتك أي لحظة مهمة.',
      illustration: const IllustrationStage(child: AlertIcon()),
    ),
    _OnboardingSlideData(
      eyebrow: 'مخصص لك',
      titleSpans: [
        const TextSpan(text: 'اختر '),
        TextSpan(
          text: 'الأقسام',
          style: AppText.slideTitle(color: AppColors.red),
        ),
        const TextSpan(text: '\nالتي تهمك'),
      ],
      description:
          'سياسة، اقتصاد، رياضة أو ثقافة، رتّب صفحتك الرئيسية كما تحب.',
      illustration: const IllustrationStage(child: GridIcon()),
    ),
  ];

  bool get _isLastPage =>
      _currentPage == _slides.length; // last index = CTA page

  void _next() {
    if (_currentPage < _slides.length) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOutCubic,
      );
    } else {
      _finishOnboarding();
    }
  }

  void _skipToEnd() {
    _pageController.animateToPage(
      _slides.length,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOutCubic,
    );
  }

  Future<void> _finishOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('seenOnboarding', true);
    if (!mounted) return;

    context.goNamed(AppRoutes.login);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pageCount = _slides.length + 1; // + CTA page
    final theme = Theme.of(context);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        body: SafeArea(
          child: Stack(
            children: [
              PageView.builder(
                controller: _pageController,
                itemCount: pageCount,
                onPageChanged: (i) => setState(() => _currentPage = i),
                itemBuilder: (context, index) {
                  if (index == _slides.length) {
                    return const _CtaSlide();
                  }
                  final slide = _slides[index];
                  return _ContentSlide(data: slide);
                },
              ),

              // Top bar: skip (start) + brand mark
              Positioned(
                top: 8,
                left: 22,
                right: 22,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Opacity(
                      opacity: _isLastPage ? 0 : 1,
                      child: IgnorePointer(
                        ignoring: _isLastPage,
                        child: TextButton(
                          onPressed: _skipToEnd,
                          child: Text(
                            'تخطي',
                            style: AppText.ghostButton().copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: Image.asset(
                            'assets/images/logo.jpg',
                            width: 22,
                            height: 22,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'العرب',
                          style: AppText.brandWord(color: AppColors.red),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Bottom controls: dots + primary button
              Positioned(
                left: 24,
                right: 24,
                bottom: 20,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(pageCount, (i) {
                        final active = i == _currentPage;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 350),
                          curve: Curves.easeInOutCubic,
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: active ? 22 : 7,
                          height: 7,
                          decoration: BoxDecoration(
                            color: active
                                ? AppColors.red
                                : theme.colorScheme.outlineVariant,
                            borderRadius: BorderRadius.circular(5),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 22),
                    SizedBox(
                      width: double.infinity,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 320),
                        child: ElevatedButton(
                          onPressed: _next,
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            backgroundColor: AppColors.red,
                            shadowColor: AppColors.red.withValues(alpha: .5),
                            elevation: 10,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _isLastPage ? 'ابدأ الآن' : 'التالي',
                                style: AppText.button(),
                              ),
                              if (!_isLastPage) ...[
                                const SizedBox(width: 8),
                                const Icon(
                                  Icons.chevron_left,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ContentSlide extends StatelessWidget {
  const _ContentSlide({required this.data});

  final _OnboardingSlideData data;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 34),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 38),
            child: data.illustration,
          ),
          Text(
            data.eyebrow,
            style: AppText.eyebrow().copyWith(color: colors.onSurfaceVariant),
          ),
          const SizedBox(height: 12),
          Text.rich(
            TextSpan(
              style: AppText.slideTitle(color: colors.onSurface),
              children: data.titleSpans,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 14),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 280),
            child: Text(
              data.description,
              textAlign: TextAlign.center,
              style: AppText.slideDesc().copyWith(color: colors.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}

class _CtaSlide extends StatelessWidget {
  const _CtaSlide();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [theme.scaffoldBackgroundColor, colors.surface],
        ),
      ),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 34),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 74,
                height: 74,
                margin: const EdgeInsets.only(bottom: 24),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.red.withValues(alpha: .45),
                      blurRadius: 30,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Image.asset(
                    'assets/images/logo.jpg',
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              Text(
                'جاهز؟',
                style: AppText.eyebrow().copyWith(color: colors.onSurfaceVariant),
              ),
              const SizedBox(height: 12),
              Text.rich(
                TextSpan(
                  style: AppText.slideTitle(color: colors.onSurface),
                  children: [
                    const TextSpan(text: 'ابدأ رحلتك\nمع '),
                    TextSpan(
                      text: 'العرب',
                      style: AppText.slideTitle(color: AppColors.red),
                    ),
                    const TextSpan(text: ' الآن'),
                  ],
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 14),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 280),
                child: Text(
                  'حساب واحد، وعالم من الأخبار الموثوقة بين يديك.',
                  textAlign: TextAlign.center,
                  style: AppText.slideDesc().copyWith(color: colors.onSurfaceVariant),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
