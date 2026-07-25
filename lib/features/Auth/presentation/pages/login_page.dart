import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/core.dart';
import '../../domain/entities/auth_user.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key, this.onLoginSuccess});

  final VoidCallback? onLoginSuccess;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  bool _showEmailLinkForm = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _handleEmailLinkLogin() {
    final form = _formKey.currentState;
    if (form != null && !form.validate()) return;
    final email = _emailController.text.trim();
    if (email.isEmpty) return;
    context.read<AuthBloc>().add(EmailLinkRequested(email: email));
  }

  void _handleGoogleLogin() =>
      context.read<AuthBloc>().add(const GoogleSignInRequested());

  void _handleFacebookLogin() =>
      context.read<AuthBloc>().add(const FacebookSignInRequested());

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppColors.error),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthAuthenticated) widget.onLoginSuccess?.call();
        if (state is AuthFailure && state.code != 'cancelled') {
          _showError(state.message);
        }
      },
      builder: (context, state) => Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          body: SafeArea(
            bottom: false,
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Stack(
                    children: [
                      Positioned.fill(
                        bottom: null,
                        child: Container(
                          height: 287,
                          color: const Color(0xFF100F0D),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 51),
                        child: Column(
                          children: [
                            const _LoginHero(),
                            const SizedBox(height: 33),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(28, 0, 28, 28),
                              child: _LoginCard(
                                formKey: _formKey,
                                emailController: _emailController,
                                showEmailLinkForm: _showEmailLinkForm,
                                emailLinkSentTo: state is AuthEmailLinkSent
                                    ? state.email
                                    : null,
                                loadingProvider: state is AuthLoading
                                    ? state.provider
                                    : null,
                                onGoogle: _handleGoogleLogin,
                                onFacebook: _handleFacebookLogin,
                                onGuest: () => widget.onLoginSuccess?.call(),
                                onShowEmailLink: () =>
                                    setState(() => _showEmailLinkForm = true),
                                onHideEmail: () =>
                                    setState(() => _showEmailLinkForm = false),
                                onEmailLinkLogin: _handleEmailLinkLogin,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LoginHero extends StatelessWidget {
  const _LoginHero();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 28),
      child: Column(
        children: [
          Text(
            'العرب',
            style: TextStyle(
              color: Color(0xFFC31838),
              fontSize: 31,
              fontWeight: FontWeight.w400,
            ),
          ),
          SizedBox(height: 15),
          Text(
            'سجّل الدخول لمتابعة الأخبار ومقالات الرأي المفضّلة\nلديك',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white, fontSize: 15, height: 1.5),
          ),
        ],
      ),
    );
  }
}

class _LoginCard extends StatelessWidget {
  const _LoginCard({
    required this.formKey,
    required this.emailController,
    required this.showEmailLinkForm,
    required this.emailLinkSentTo,
    required this.loadingProvider,
    required this.onGoogle,
    required this.onFacebook,
    required this.onGuest,
    required this.onShowEmailLink,
    required this.onHideEmail,
    required this.onEmailLinkLogin,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController emailController;
  final bool showEmailLinkForm;
  final String? emailLinkSentTo;
  final AuthProviderType? loadingProvider;
  final VoidCallback onGoogle;
  final VoidCallback onFacebook;
  final VoidCallback onGuest;
  final VoidCallback onShowEmailLink;
  final VoidCallback onHideEmail;
  final VoidCallback onEmailLinkLogin;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(22, 31, 22, 24),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(17),
        boxShadow: const [
          BoxShadow(
            color: Color(0x12000000),
            blurRadius: 24,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'مرحباً بك',
            style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 7),
          Text(
            'اختر إحدى الطرق التالية لتسجيل الدخول',
            style: TextStyle(fontSize: 14, color: colors.onSurfaceVariant),
          ),
          const SizedBox(height: 26),
          if (showEmailLinkForm && emailLinkSentTo != null)
            _EmailLinkSent(
              email: emailLinkSentTo!,
              isLoading: loadingProvider == AuthProviderType.email,
              onResend: onEmailLinkLogin,
              onBack: onHideEmail,
            )
          else if (showEmailLinkForm)
            _EmailLinkForm(
              formKey: formKey,
              emailController: emailController,
              isLoading: loadingProvider == AuthProviderType.email,
              onSubmit: onEmailLinkLogin,
              onBack: onHideEmail,
            )
          else
            _LoginChoices(
              loadingProvider: loadingProvider,
              onGoogle: onGoogle,
              onFacebook: onFacebook,
              onGuest: onGuest,
              onEmailLink: onShowEmailLink,
            ),
          const SizedBox(height: 27),
          const _TermsText(),
        ],
      ),
    );
  }
}

class _LoginChoices extends StatelessWidget {
  const _LoginChoices({
    required this.loadingProvider,
    required this.onGoogle,
    required this.onFacebook,
    required this.onGuest,
    required this.onEmailLink,
  });

  final AuthProviderType? loadingProvider;
  final VoidCallback onGoogle;
  final VoidCallback onFacebook;
  final VoidCallback onGuest;
  final VoidCallback onEmailLink;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isBusy = loadingProvider != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _LoginButton(
          title: 'المتابعة عبر Google',
          icon: const _GoogleIcon(),
          backgroundColor: colors.surface,
          foregroundColor: colors.onSurface,
          borderColor: colors.outlineVariant,
          isLoading: loadingProvider == AuthProviderType.google,
          isEnabled: !isBusy,
          onTap: onGoogle,
        ),
        const SizedBox(height: 14),
        _LoginButton(
          title: 'المتابعة عبر Facebook',
          icon: const CircleAvatar(
            radius: 12,
            backgroundColor: Colors.white,
            child: Text(
              'f',
              style: TextStyle(
                color: Color(0xFF1877F2),
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          backgroundColor: const Color(0xFF1877F2),
          foregroundColor: Colors.white,
          isLoading: loadingProvider == AuthProviderType.facebook,
          isEnabled: !isBusy,
          onTap: onFacebook,
        ),
        const SizedBox(height: 14),
        _LoginButton(
          title: 'الدخول برابط عبر البريد',
          icon: const Icon(Icons.mark_email_unread_outlined, size: 22),
          backgroundColor: colors.surface,
          foregroundColor: const Color(0xFFB3122E),
          borderColor: const Color(0xFFB3122E),
          isLoading: loadingProvider == AuthProviderType.email,
          isEnabled: !isBusy,
          onTap: onEmailLink,
        ),
        const SizedBox(height: 29),
        Row(
          children: [
            Expanded(
              child: Divider(color: colors.outlineVariant, thickness: 1.3),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Text(
                'أو',
                style: TextStyle(color: colors.onSurfaceVariant),
              ),
            ),
            Expanded(
              child: Divider(color: colors.outlineVariant, thickness: 1.3),
            ),
          ],
        ),
        const SizedBox(height: 28),
        _LoginButton(
          title: 'المتابعة كزائر',
          icon: const Icon(Icons.person, color: Color(0xFF51358D), size: 22),
          backgroundColor: colors.surfaceContainerHighest,
          foregroundColor: colors.onSurface,
          borderColor: colors.outlineVariant,
          isEnabled: !isBusy,
          onTap: onGuest,
        ),
      ],
    );
  }
}

class _EmailLinkForm extends StatelessWidget {
  const _EmailLinkForm({
    required this.formKey,
    required this.emailController,
    required this.isLoading,
    required this.onSubmit,
    required this.onBack,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController emailController;
  final bool isLoading;
  final VoidCallback onSubmit;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'أدخل بريدك وسنرسل إليك رابطاً آمناً لتسجيل الدخول بدون كلمة مرور.',
            style: TextStyle(color: colors.onSurfaceVariant, height: 1.5),
          ),
          const SizedBox(height: 18),
          TextFormField(
            controller: emailController,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.email],
            textDirection: TextDirection.ltr,
            onFieldSubmitted: (_) => onSubmit(),
            decoration: const InputDecoration(
              labelText: 'البريد الإلكتروني',
              prefixIcon: Icon(Icons.email_outlined),
            ),
            validator: _validateEmail,
          ),
          const SizedBox(height: 18),
          _LoginButton(
            title: 'إرسال رابط الدخول',
            icon: const Icon(Icons.send_outlined, color: Colors.white),
            backgroundColor: const Color(0xFFB3122E),
            foregroundColor: Colors.white,
            isLoading: isLoading,
            onTap: onSubmit,
          ),
          TextButton(
            onPressed: onBack,
            child: const Text('العودة إلى خيارات الدخول'),
          ),
        ],
      ),
    );
  }
}

class _EmailLinkSent extends StatelessWidget {
  const _EmailLinkSent({
    required this.email,
    required this.isLoading,
    required this.onResend,
    required this.onBack,
  });

  final String email;
  final bool isLoading;
  final VoidCallback onResend;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Icon(
          Icons.mark_email_read_outlined,
          size: 54,
          color: AppColors.primary,
        ),
        const SizedBox(height: 14),
        const Text(
          'تحقق من بريدك الإلكتروني',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        Text(
          'أرسلنا رابط تسجيل الدخول إلى\n$email\nافتح الرابط على هذا الجهاز لإكمال الدخول.',
          textAlign: TextAlign.center,
          textDirection: TextDirection.rtl,
          style: TextStyle(color: colors.onSurfaceVariant, height: 1.6),
        ),
        const SizedBox(height: 8),
        Text(
          'إذا لم تجده خلال دقائق، تحقق من مجلد الرسائل غير المرغوب فيها.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: colors.onSurfaceVariant,
            fontSize: 12,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 16),
        TextButton.icon(
          onPressed: isLoading ? null : onResend,
          icon: isLoading
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.refresh),
          label: const Text('إعادة إرسال الرابط'),
        ),
        TextButton(
          onPressed: onBack,
          child: const Text('العودة إلى خيارات الدخول'),
        ),
      ],
    );
  }
}

String? _validateEmail(String? value) {
  if (value == null || value.trim().isEmpty) return 'أدخل بريدك الإلكتروني';
  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value.trim())) {
    return 'أدخل بريداً إلكترونياً صحيحاً';
  }
  return null;
}

class _LoginButton extends StatelessWidget {
  const _LoginButton({
    required this.title,
    required this.icon,
    required this.backgroundColor,
    required this.foregroundColor,
    required this.onTap,
    this.borderColor,
    this.isLoading = false,
    this.isEnabled = true,
  });

  final String title;
  final Widget icon;
  final Color backgroundColor;
  final Color foregroundColor;
  final Color? borderColor;
  final VoidCallback onTap;
  final bool isLoading;
  final bool isEnabled;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 57,
      child: Material(
        color: backgroundColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: borderColor == null
              ? BorderSide.none
              : BorderSide(color: borderColor!),
        ),
        child: InkWell(
          onTap: isLoading || !isEnabled ? null : onTap,
          borderRadius: BorderRadius.circular(10),
          child: Center(
            child: isLoading
                ? SizedBox(
                    width: 21,
                    height: 21,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: foregroundColor,
                    ),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      icon,
                      const SizedBox(width: 9),
                      Text(
                        title,
                        style: TextStyle(
                          color: foregroundColor,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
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

class _GoogleIcon extends StatelessWidget {
  const _GoogleIcon();

  @override
  Widget build(BuildContext context) {
    return const Text(
      'G',
      textDirection: TextDirection.ltr,
      style: TextStyle(
        fontSize: 21,
        fontWeight: FontWeight.w900,
        color: Color(0xFF4285F4),
      ),
    );
  }
}

class _TermsText extends StatelessWidget {
  const _TermsText();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Text.rich(
      TextSpan(
        style: TextStyle(
          fontSize: 12,
          color: colors.onSurfaceVariant,
          height: 1.65,
        ),
        children: const [
          TextSpan(text: 'بالمتابعة أنت توافق على '),
          TextSpan(
            text: 'شروط الاستخدام',
            style: TextStyle(
              color: Color(0xFFB3122E),
              decoration: TextDecoration.underline,
              fontWeight: FontWeight.w700,
            ),
          ),
          TextSpan(text: ' وسياسة '),
          TextSpan(
            text: 'الخصوصية',
            style: TextStyle(
              color: Color(0xFFB3122E),
              decoration: TextDecoration.underline,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
      textAlign: TextAlign.center,
    );
  }
}
