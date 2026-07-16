import 'package:flutter/material.dart';

import '../../../../core/core.dart';

class LoginPage extends StatefulWidget {
  final Future<bool> Function(String email, String password)? onLogin;
  final VoidCallback? onLoginSuccess;

  const LoginPage({super.key, this.onLogin, this.onLoginSuccess});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;
  bool _remember = false;
  bool _loading = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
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
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Theme.of(context).scaffoldBackgroundColor,
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Card(
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const CircleAvatar(
                        radius: 34,
                        backgroundColor: AppColors.primary,
                        child: Icon(Icons.newspaper, color: Colors.white, size: 34),
                      ),
                      const SizedBox(height: 18),
                      const Text('مرحباً بك في العرب', textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 6),
                      const Text('سجل الدخول لحفظ الأخبار ومتابعة اهتماماتك',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.textSecondary)),
                      const SizedBox(height: 28),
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
                        onFieldSubmitted: (_) => _submit(),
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
                      CheckboxListTile(
                        value: _remember,
                        contentPadding: EdgeInsets.zero,
                        controlAffinity: ListTileControlAffinity.leading,
                        title: const Text('تذكرني'),
                        onChanged: (value) => setState(() => _remember = value ?? false),
                      ),
                      SizedBox(
                        height: AppSpacing.buttonHeight,
                        child: FilledButton(
                          onPressed: _loading ? null : _submit,
                          style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
                          child: _loading
                              ? const SizedBox.square(dimension: 22,
                                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                              : const Text('تسجيل الدخول'),
                        ),
                      ),
                      TextButton(
                        onPressed: widget.onLoginSuccess,
                        child: const Text('المتابعة كزائر'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
