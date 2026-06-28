import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../core/network/api_client.dart';
import '../../core/routing/app_router.dart';
import '../../core/utils/app_snackbar.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/animated_gradient_background.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/brand_logo.dart';
import '../../widgets/glowing_card.dart';
import '../../widgets/primary_button.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscure = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final auth = context.read<AuthProvider>();

    if (!_formKey.currentState!.validate()) return;

    try {
      await auth.login(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      if (!mounted) return;

      if (auth.secret != null || auth.otpauthUrl != null) {
        await showDialog<void>(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text('Google Authenticator'),
            content: SingleChildScrollView(
              child: Text(
                [
                  'تم توليد مفتاح OTP لأول مرة لهذا الحساب.',
                  if (auth.secret != null) 'Secret: ${auth.secret}',
                  if (auth.otpauthUrl != null) 'OTP URL: ${auth.otpauthUrl}',
                  if (auth.note != null) auth.note!,
                ].join('\n\n'),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('تم'),
              ),
            ],
          ),
        );

        auth.clearTemporarySecrets();
      }

      if (!mounted) return;

      Navigator.pushNamedAndRemoveUntil(
        context,
        auth.isAdmin ? AppRouter.adminShell : AppRouter.userShell,
        (_) => false,
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      showAppSnackBar(context, e.message, isError: true);
    } catch (_) {
      if (!mounted) return;
      showAppSnackBar(context, 'تعذر تسجيل الدخول.', isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: AnimatedGradientBackground(
          padding: const EdgeInsets.all(22),
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(
                    child: Column(
                      children: [
                        const SizedBox(height: 24),
                        const Align(
                          alignment: Alignment.centerRight,
                          child: BrandLogo(size: 52),
                        ).animate().fade().slideX(begin: 0.08, end: 0),
                        const Spacer(),
                        GlowingCard(
                          child: Form(
                            key: _formKey,
                            child: Column(
                              children: [
                                Text(
                                  'أهلاً بك في Venezia',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineMedium
                                      ?.copyWith(fontWeight: FontWeight.w900),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'سجّل دخولك واحجز مقعدك بكل سهولة',
                                  style: Theme.of(context).textTheme.bodyMedium,
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 24),
                                AppTextField(
                                  controller: _emailController,
                                  label: 'البريد الإلكتروني',
                                  prefixIcon: Icons.alternate_email_rounded,
                                  keyboardType: TextInputType.emailAddress,
                                  validator: (value) {
                                    if (value == null || value.trim().isEmpty) {
                                      return 'أدخل البريد الإلكتروني';
                                    }
                                    if (!value.contains('@')) {
                                      return 'صيغة البريد غير صحيحة';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 14),
                                TextFormField(
                                  controller: _passwordController,
                                  obscureText: _obscure,
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'أدخل كلمة المرور';
                                    }
                                    return null;
                                  },
                                  decoration: InputDecoration(
                                    labelText: 'كلمة المرور',
                                    prefixIcon:
                                        const Icon(Icons.lock_rounded),
                                    suffixIcon: IconButton(
                                      onPressed: () {
                                        setState(() => _obscure = !_obscure);
                                      },
                                      icon: Icon(
                                        _obscure
                                            ? Icons.visibility_rounded
                                            : Icons.visibility_off_rounded,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: TextButton(
                                    onPressed: () {
                                      Navigator.pushNamed(
                                        context,
                                        AppRouter.forgotPassword,
                                      );
                                    },
                                    child: const Text('نسيت كلمة السر؟'),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                PrimaryButton(
                                  label: 'تسجيل الدخول',
                                  icon: Icons.login_rounded,
                                  isLoading: auth.isLoading,
                                  onPressed: auth.isLoading ? null : _submit,
                                ),
                                const SizedBox(height: 14),
                                TextButton(
                                  onPressed: () {
                                    Navigator.pushNamed(
                                      context,
                                      AppRouter.register,
                                    );
                                  },
                                  child: const Text('إنشاء حساب جديد'),
                                ),
                              ],
                            ),
                          ),
                        )
                            .animate()
                            .fade(duration: 500.ms)
                            .slideY(begin: 0.08, end: 0),
                        const Spacer(),
                        Text(
                          'واجهة أنيقة، حجوزات أسرع، وتجربة أقرب لفخامة المؤتمرات.',
                          style:
                              Theme.of(context).textTheme.bodyMedium,
                          textAlign: TextAlign.center,
                        ).animate().fade(delay: 300.ms),
                        const SizedBox(height: 18),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
