import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/core.dart';
import '../../../../core/preferences/interest_preferences.dart';
import '../../../Auth/auth.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  // One-shot reveal: wipe -> logo fade -> brand text -> tagline -> dots
  late final AnimationController _revealController;
  // Continuous "breaking news" pulse rings
  late final AnimationController _pulseController;

  late final Animation<double> _wipe;
  late final Animation<double> _logoFade;
  late final Animation<Offset> _brandSlide;
  late final Animation<double> _brandFade;
  late final Animation<double> _taglineFade;
  late final Animation<double> _dotsFade;

  bool _leaving = false;
  Timer? _navTimer;

  @override
  void initState() {
    super.initState();

    _revealController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..forward();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..repeat();

    _wipe = CurvedAnimation(
      parent: _revealController,
      curve: const Interval(0.0, 0.45, curve: Curves.easeInOutCubic),
    );

    _logoFade = CurvedAnimation(
      parent: _revealController,
      curve: const Interval(0.30, 0.55, curve: Curves.easeOut),
    );

    _brandFade = CurvedAnimation(
      parent: _revealController,
      curve: const Interval(0.55, 0.75, curve: Curves.easeOut),
    );
    _brandSlide = Tween<Offset>(
      begin: const Offset(0, 0.25),
      end: Offset.zero,
    ).animate(_brandFade);

    _taglineFade = CurvedAnimation(
      parent: _revealController,
      curve: const Interval(0.68, 0.88, curve: Curves.easeOut),
    );

    _dotsFade = CurvedAnimation(
      parent: _revealController,
      curve: const Interval(0.80, 1.0, curve: Curves.easeOut),
    );

    // Auto-advance to onboarding after the intro has had time to land.
    _navTimer = Timer(const Duration(milliseconds: 2600), _leaveSplash);
  }

  Future<void> _leaveSplash() async {
    if (_leaving) return;
    _navTimer?.cancel();
    setState(() => _leaving = true);

    await Future<void>.delayed(const Duration(milliseconds: 400));
    final preferences = await SharedPreferences.getInstance();
    if (!mounted) return;
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      final completed = await InterestPreferences.hasCompletedOnboarding(
        userId: authState.user.id,
      );
      if (!mounted) return;
      context.goNamed(completed ? AppRoutes.home : AppRoutes.interests);
      return;
    }
    final destination = preferences.getBool('seenOnboarding') == true
        ? AppRoutes.login
        : AppRoutes.onboarding;
    context.goNamed(destination);
  }

  @override
  void dispose() {
    _navTimer?.cancel();
    _revealController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _leaveSplash,
      child: AnimatedOpacity(
        opacity: _leaving ? 0 : 1,
        duration: const Duration(milliseconds: 400),
        child: Scaffold(
          body: DecoratedBox(
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(0, -0.6),
                radius: 1.2,
                colors: [AppColors.red, AppColors.redDeep],
                stops: [0.0, 1.0],
              ),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Breaking-news pulse rings
                ...List.generate(
                  3,
                  (i) => _PulseRing(
                    controller: _pulseController,
                    delayFraction: i / 3,
                  ),
                ),

                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _LogoReveal(wipe: _wipe, logoFade: _logoFade),
                    const SizedBox(height: 26),
                    FadeTransition(
                      opacity: _brandFade,
                      child: SlideTransition(
                        position: _brandSlide,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('العرب', style: AppText.brandWord()),
                            const SizedBox(width: 8),
                            Text(
                              '| ALARAB',
                              style: AppText.brandWord(
                                color: AppColors.goldSoft,
                              ).copyWith(fontWeight: FontWeight.w400),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                Positioned(
                  bottom: 64,
                  child: FadeTransition(
                    opacity: _taglineFade,
                    child: Text(
                      'صوتٌ عربي، بلا حدود',
                      style: AppText.tagline(),
                    ),
                  ),
                ),

                Positioned(
                  bottom: 36,
                  child: FadeTransition(
                    opacity: _dotsFade,
                    child: _LoaderDots(controller: _pulseController),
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

/// White rounded card that wipes open, then reveals the logo image.
class _LogoReveal extends StatelessWidget {
  const _LogoReveal({required this.wipe, required this.logoFade});

  final Animation<double> wipe;
  final Animation<double> logoFade;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 172,
      height: 172,
      child: Center(
        child: AnimatedBuilder(
          animation: wipe,
          builder: (context, child) {
            return ClipRect(
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                widthFactor: wipe.value.clamp(0.0001, 1.0),
                child: child,
              ),
            );
          },
          child: Container(
            width: 150,
            height: 150,
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(26),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: .45),
                  blurRadius: 50,
                  offset: const Offset(0, 18),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(26),
              child: FadeTransition(
                opacity: logoFade,
                child: Image.asset('assets/images/logo.jpg', fit: BoxFit.cover),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PulseRing extends StatelessWidget {
  const _PulseRing({required this.controller, required this.delayFraction});

  final AnimationController controller;
  final double delayFraction;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        final t = (controller.value + (1 - delayFraction)) % 1.0;
        final scale = 1.0 + t * 2.4;
        final opacity = t < 0.12 ? t / 0.12 * 0.6 : (1 - t) * 0.68;
        return Opacity(
          opacity: opacity.clamp(0.0, 1.0),
          child: Transform.scale(
            scale: scale,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withValues(alpha: .55),
                  width: 1.5,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _LoaderDots extends StatelessWidget {
  const _LoaderDots({required this.controller});

  final AnimationController controller;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) {
            final t = (controller.value * 2.2 + i * 0.15) % 1.0;
            final scale = t < 0.4 ? 1.0 + (t / 0.4) * 0.15 : 1.0;
            final opacity = t < 0.4 ? 0.4 + (t / 0.4) * 0.6 : 0.4;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Opacity(
                opacity: opacity,
                child: Transform.scale(
                  scale: scale,
                  child: Container(
                    width: 5,
                    height: 5,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}
