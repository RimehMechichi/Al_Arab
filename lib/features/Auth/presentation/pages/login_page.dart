import 'package:flutter/material.dart';

import '../../../../core/core.dart';

class LoginPage extends StatefulWidget {
  final Future<bool> Function(String email, String password)? onLogin;
  final Future<bool> Function()? onGoogleLogin;
  final Future<bool> Function()? onFacebookLogin;
  final VoidCallback? onLoginSuccess;

  const LoginPage({
    super.key,
    this.onLogin,
    this.onGoogleLogin,
    this.onFacebookLogin,
    this.onLoginSuccess,
  });

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;
  bool _showEmailForm = false;
  bool _loading = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submitEmail() async {
    FocusScope.of(context).unfocus();

    // Static mode: no account service yet, so the button enters immediately.
    if (widget.onLogin == null) {
      widget.onLoginSuccess?.call();
      return;
    }

    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    final success = await widget.onLogin!(_email.text.trim(), _password.text);
    if (!mounted) return;
    setState(() => _loading = false);
    if (success) {
      widget.onLoginSuccess?.call();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('تعذر تسجيل الدخول. تحقق من البيانات وحاول مجدداً'),
      ));
    }
  }

  Future<void> _submitSocial(Future<bool> Function()? action) async {
    if (action == null) {
      widget.onLoginSuccess?.call();
      return;
    }
    setState(() => _loading = true);
    final success = await action();
    if (!mounted) return;
    setState(() => _loading = false);
    if (success) {
      widget.onLoginSuccess?.call();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('تعذر تسجيل الدخول. حاول مجدداً'),
      ));
    }
  }

  InputDecoration _decoration(String label, IconData icon) => InputDecoration(
    labelText: label,
    prefixIcon: Icon(icon),
    filled: true,
    fillColor: Theme.of(context).colorScheme.surfaceContainerHighest,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide.none,
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1C1B1A),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // ---- Dark hero header -------------------------------------
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.xl,
                AppSpacing.lg,
                AppSpacing.xl,
              ),
              child: Column(
                children: [
                  Text(
                    'العرب',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 34,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'سجّل الدخول لمتابعة الأخبار ومقالات الرأي المفضّلة لديك',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white70, fontSize: 14, height: 1.5),
                  ),
                ],
              ),
            ),
            // ---- White sheet --------------------------------------------
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.xl,
                    AppSpacing.lg,
                    AppSpacing.lg,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'مرحبا بك',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'اختر إحدى الطرق التالية لتسجيل الدخول',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                      ),
                      const SizedBox(height: 26),

                      if (!_showEmailForm) ...[
                        _SocialButton(
                          label: 'المتابعة عبر Google',
                          backgroundColor: Colors.white,
                          foregroundColor: AppColors.textPrimary,
                          borderColor: const Color(0xFFE0DCDC),
                          loading: _loading,
                          onTap: () => _submitSocial(widget.onGoogleLogin),
                          leading: const _GoogleIcon(),
                        ),
                        const SizedBox(height: 12),
                        _SocialButton(
                          label: 'المتابعة عبر Facebook',
                          backgroundColor: const Color(0xFF1877F2),
                          foregroundColor: Colors.white,
                          loading: _loading,
                          onTap: () => _submitSocial(widget.onFacebookLogin),
                          leading: const CircleAvatar(
                            radius: 11,
                            backgroundColor: Colors.white,
                            child: Icon(Icons.facebook, size: 16, color: Color(0xFF1877F2)),
                          ),
                        ),
                        const SizedBox(height: 22),
                        Row(
                          children: const [
                            Expanded(child: Divider(color: Color(0xFFE0DCDC))),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 12),
                              child: Text('أو', style: TextStyle(color: AppColors.textHint)),
                            ),
                            Expanded(child: Divider(color: Color(0xFFE0DCDC))),
                          ],
                        ),
                        const SizedBox(height: 22),
                        _SocialButton(
                          label: 'المتابعة كزائر',
                          backgroundColor: const Color(0xFFEDE6DA),
                          foregroundColor: AppColors.textPrimary,
                          loading: false,
                          onTap: () => widget.onLoginSuccess?.call(),
                          leading: const Icon(Icons.person_outline, size: 18),
                        ),
                        const SizedBox(height: 18),
                        Center(
                          child: TextButton.icon(
                            onPressed: () => setState(() => _showEmailForm = true),
                            icon: const Icon(Icons.mail_outline, size: 18, color: AppColors.primary),
                            label: const Text(
                              'تسجيل الدخول بالبريد الإلكتروني',
                              style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ),
                      ] else ...[
                        Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              TextFormField(
                                controller: _email,
                                keyboardType: TextInputType.emailAddress,
                                autofillHints: const [AutofillHints.email],
                                decoration: _decoration('البريد الإلكتروني', Icons.email_outlined),
                                validator: (value) {
                                  final email = value?.trim() ?? '';
                                  if (email.isEmpty) return 'أدخل البريد الإلكتروني';
                                  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
                                    return 'أدخل بريداً إلكترونياً صحيحاً';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 14),
                              TextFormField(
                                controller: _password,
                                obscureText: _obscure,
                                autofillHints: const [AutofillHints.password],
                                onFieldSubmitted: (_) => _submitEmail(),
                                decoration: _decoration('كلمة المرور', Icons.lock_outline).copyWith(
                                  suffixIcon: IconButton(
                                    onPressed: () => setState(() => _obscure = !_obscure),
                                    icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                                  ),
                                ),
                                validator: (value) {
                                  if (value == null || value.isEmpty) return 'أدخل كلمة المرور';
                                  if (value.length < 6) return 'كلمة المرور يجب أن تتكون من 6 أحرف على الأقل';
                                  return null;
                                },
                              ),
                              const SizedBox(height: 18),
                              SizedBox(
                                height: AppSpacing.buttonHeight,
                                child: FilledButton(
                                  onPressed: _loading ? null : _submitEmail,
                                  style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
                                  child: _loading
                                      ? const SizedBox.square(
                                          dimension: 22,
                                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                        )
                                      : const Text('تسجيل الدخول'),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Center(
                                child: TextButton(
                                  onPressed: () => setState(() => _showEmailForm = false),
                                  child: const Text('العودة لطرق تسجيل الدخول الأخرى'),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],

                      const SizedBox(height: 18),
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                        child: RichText(
                          textAlign: TextAlign.center,
                          text: const TextSpan(
                            style: TextStyle(color: AppColors.textHint, fontSize: 11.5, height: 1.6),
                            children: [
                              TextSpan(text: 'بالمتابعة أنت توافق على '),
                              TextSpan(
                                text: 'شروط الاستخدام',
                                style: TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w700,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                              TextSpan(text: ' و'),
                              TextSpan(
                                text: 'سياسة الخصوصية',
                                style: TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w700,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SocialButton extends StatelessWidget {
  final String label;
  final Color backgroundColor;
  final Color foregroundColor;
  final Color? borderColor;
  final Widget leading;
  final bool loading;
  final VoidCallback onTap;

  const _SocialButton({
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
    required this.leading,
    required this.loading,
    required this.onTap,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppSpacing.buttonHeight,
      child: Material(
        color: backgroundColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: borderColor != null ? BorderSide(color: borderColor!) : BorderSide.none,
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: loading ? null : onTap,
          child: Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  style: TextStyle(color: foregroundColor, fontSize: 14.5, fontWeight: FontWeight.w700),
                ),
                const SizedBox(width: 10),
                leading,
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
    return const SizedBox(
      width: 20,
      height: 20,
      child: Icon(Icons.g_mobiledata, size: 26, color: Color(0xFFEA4335)),
    );
  }
}