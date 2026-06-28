import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/network/api_client.dart';
import '../../core/routing/app_router.dart';
import '../../core/utils/app_snackbar.dart';
import '../../data/services/auth_service.dart';
import '../../data/services/storage_service.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/primary_button.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();

  late final AuthService _authService = AuthService(StorageService());

  bool _isLoading = false;

  Future<void> _changePassword() async {
  final auth = context.read<AuthProvider>();

  if (!_formKey.currentState!.validate()) return;
  if (auth.token == null) return;

  setState(() => _isLoading = true);

  try {
    await _authService.changePassword(
      token: auth.token!,
      currentPassword: _currentController.text.trim(),
      newPassword: _newController.text.trim(),
      newPasswordConfirmation: _confirmController.text.trim(),
    );

    if (!mounted) return;

    showAppSnackBar(
      context,
      'تم تغيير كلمة المرور بنجاح.',
    );

    await Future.delayed(const Duration(milliseconds: 1200));

    if (!mounted) return;

    await auth.logout();

    if (!mounted) return;

    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRouter.login,
      (_) => false,
    );
  } on ApiException catch (e) {
    if (!mounted) return;
    showAppSnackBar(context, e.message, isError: true);
  } catch (_) {
    if (!mounted) return;
    showAppSnackBar(context, 'تعذر تغيير كلمة المرور.', isError: true);
  } finally {
    if (mounted) setState(() => _isLoading = false);
  }
}

  Future<void> _logout() async {
    await context.read<AuthProvider>().logout();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, AppRouter.login, (_) => false);
  }

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;

    if (user == null) {
      return const EmptyState(
        title: 'لا توجد بيانات مستخدم',
        subtitle: 'يرجى تسجيل الدخول من جديد.',
        icon: Icons.person_off_rounded,
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 120),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(26),
            ),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 34,
                  child: Text(
                    user.fullName.isNotEmpty ? user.fullName[0] : 'V',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  user.fullName,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                ),
                const SizedBox(height: 6),
                Text(user.email),
                const SizedBox(height: 6),
                Text(user.phoneNumber ?? '-'),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(26),
            ),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      'تغيير كلمة المرور',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w900,
                          ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  TextFormField(
                    controller: _currentController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'كلمة المرور الحالية',
                      prefixIcon: Icon(Icons.lock_clock_rounded),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'أدخل كلمة المرور الحالية';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _newController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'كلمة المرور الجديدة',
                      prefixIcon: Icon(Icons.lock_reset_rounded),
                    ),
                    validator: (value) {
                      if (value == null || value.length < 8) {
                        return 'كلمة المرور يجب ألا تقل عن 8 أحرف';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _confirmController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'تأكيد كلمة المرور الجديدة',
                      prefixIcon: Icon(Icons.verified_user_rounded),
                    ),
                    validator: (value) {
                      if (value != _newController.text) {
                        return 'كلمتا المرور غير متطابقتين';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 18),
                  PrimaryButton(
                    label: 'حفظ التغيير',
                    icon: Icons.save_rounded,
                    isLoading: _isLoading,
                    onPressed: _isLoading ? null : _changePassword,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          PrimaryButton(
            label: 'تسجيل الخروج',
            icon: Icons.logout_rounded,
            onPressed: _logout,
          ),
        ],
      ),
    );
  }
}
