import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/network/api_client.dart';
import '../../core/utils/app_snackbar.dart';
import '../../data/models/admin_events_bundle.dart';
import '../../data/models/event_model.dart';
import '../../data/services/admin_service.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/event_card.dart';
import '../../widgets/primary_button.dart';

class CancelEventScreen extends StatefulWidget {
  const CancelEventScreen({super.key});

  @override
  State<CancelEventScreen> createState() => _CancelEventScreenState();
}

class _CancelEventScreenState extends State<CancelEventScreen> {
  final AdminService _adminService = AdminService();
  late Future<AdminEventsBundle> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<AdminEventsBundle> _load() async {
    final token = context.read<AuthProvider>().token!;
    final all = await _adminService.getEvents(token);
    final filtered = all.events
        .where((e) => e.status == 'active' || e.status == 'registration_closed')
        .toList();

    return AdminEventsBundle(
      summary: all.summary,
      events: filtered,
      filterStatus: all.filterStatus,
    );
  }

  Future<void> _refresh() async {
    setState(() => _future = _load());
    await _future;
  }

  Future<void> _cancel(EventModel event) async {
    final shouldCancel = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('تأكيد الإلغاء'),
        content: Text('هل تريد إلغاء الحدث "${event.title}"؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('تراجع'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('إلغاء الحدث'),
          ),
        ],
      ),
    );

    if (shouldCancel != true || !mounted) return;

    try {
      final token = context.read<AuthProvider>().token!;
      await _adminService.cancelEvent(token, event.id);
      if (!mounted) return;
      showAppSnackBar(context, 'تم إلغاء الحدث بنجاح.');
      _refresh();
    } on ApiException catch (e) {
      if (!mounted) return;
      showAppSnackBar(context, e.message, isError: true);
    } catch (_) {
      if (!mounted) return;
      showAppSnackBar(context, 'تعذر إلغاء الحدث.', isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _refresh,
      child: FutureBuilder<AdminEventsBundle>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            final message = snapshot.error is ApiException
                ? (snapshot.error as ApiException).message
                : 'تعذر تحميل الأحداث.';
            return EmptyState(
              title: 'حدث خطأ',
              subtitle: message,
              icon: Icons.error_outline_rounded,
            );
          }

          final events = snapshot.data?.events ?? [];
          if (events.isEmpty) {
            return const EmptyState(
              title: 'لا توجد أحداث قابلة للإلغاء',
              subtitle: 'لن تظهر هنا الأحداث المنتهية أو الملغاة مسبقاً.',
              icon: Icons.check_circle_outline_rounded,
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 120),
            itemCount: events.length,
            separatorBuilder: (_, __) => const SizedBox(height: 14),
            itemBuilder: (_, index) {
              final event = events[index];
              return EventCard(
                event: event,
                trailing: SizedBox(
                  width: 110,
                  child: PrimaryButton(
                    label: 'Cancel',
                    icon: Icons.cancel_rounded,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 12,
                    ),
                    onPressed: () => _cancel(event),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
