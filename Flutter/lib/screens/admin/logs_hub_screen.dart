import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routing/app_router.dart';
import '../../data/models/log_type.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/log_type_card.dart';
import '../../widgets/primary_button.dart';

class LogsHubScreen extends StatelessWidget {
  const LogsHubScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('تسجيل الخروج'),
          content: const Text(
            'هل أنت متأكد أنك تريد تسجيل الخروج من حساب الأدمن؟',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('تسجيل الخروج'),
            ),
          ],
        );
      },
    );

    if (confirm != true || !context.mounted) return;

    try {
      await context.read<AuthProvider>().logout();

      if (!context.mounted) return;

      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRouter.login,
        (route) => false,
      );
    } catch (_) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تعذر تسجيل الخروج حالياً')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
      children: [
        PrimaryButton(
          label: 'تسجيل خروج الأدمن',
          icon: Icons.logout_rounded,
          isLoading: authProvider.isLoading,
          onPressed: authProvider.isLoading ? null : () => _logout(context),
        ),
        const SizedBox(height: 18),

        LogTypeCard(
          title: 'المشاركون في الفعاليات',
          subtitle: 'عرض الفعاليات التي فيها مشتركين ثم عرض المستخدمين والمقاعد',
          icon: Icons.groups_rounded,
          onTap: () {
            Navigator.pushNamed(
              context,
              AppRouter.adminParticipantEvents,
            );
          },
        ),

        const SizedBox(height: 14),

        LogTypeCard(
          title: 'سجلات الأحداث',
          subtitle: 'إنشاء، تحديث، إلغاء، انتهاء، إغلاق التسجيل',
          icon: Icons.event_note_rounded,
          onTap: () {
            Navigator.pushNamed(
              context,
              AppRouter.logsList,
              arguments: LogType.events,
            );
          },
        ),

        const SizedBox(height: 14),

        LogTypeCard(
          title: 'سجلات الحجوزات',
          subtitle: 'التأكيد، الدفع، الفشل، الإلغاء، السحب الجزئي',
          icon: Icons.confirmation_number_rounded,
          onTap: () {
            Navigator.pushNamed(
              context,
              AppRouter.logsList,
              arguments: LogType.bookings,
            );
          },
        ),

        const SizedBox(height: 14),

        LogTypeCard(
          title: 'سجلات تسجيل الدخول',
          subtitle: 'دخول ناجح، فاشل، خروج، OTP',
          icon: Icons.admin_panel_settings_rounded,
          onTap: () {
            Navigator.pushNamed(
              context,
              AppRouter.logsList,
              arguments: LogType.logins,
            );
          },
        ),
      ],
    );
  }
}