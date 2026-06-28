import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/network/api_client.dart';
import '../../core/routing/app_router.dart';
import '../../core/utils/app_date_utils.dart';
import '../../core/utils/status_translator.dart';
import '../../data/models/event_model.dart';
import '../../data/services/admin_service.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/status_chip.dart';

class AdminParticipantEventsScreen extends StatefulWidget {
  const AdminParticipantEventsScreen({super.key});

  @override
  State<AdminParticipantEventsScreen> createState() =>
      _AdminParticipantEventsScreenState();
}

class _AdminParticipantEventsScreenState
    extends State<AdminParticipantEventsScreen> {
  final AdminService _adminService = AdminService();
  late Future<List<EventModel>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<EventModel>> _load() {
    final token = context.read<AuthProvider>().token!;
    return _adminService.getParticipantEvents(token);
  }

  Future<void> _refresh() async {
    setState(() => _future = _load());
    await _future;
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('الفعاليات التي فيها مشتركون'),
        ),
        body: RefreshIndicator(
          onRefresh: _refresh,
          child: FutureBuilder<List<EventModel>>(
            future: _future,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (snapshot.hasError) {
                final message = snapshot.error is ApiException
                    ? (snapshot.error as ApiException).message
                    : 'تعذر تحميل الفعاليات.';
                return EmptyState(
                  title: 'حدث خطأ',
                  subtitle: message,
                  icon: Icons.error_outline_rounded,
                );
              }

              final events = snapshot.data ?? [];
              if (events.isEmpty) {
                return const EmptyState(
                  title: 'لا توجد فعاليات بمشتركين حالياً',
                  subtitle: 'ستظهر هنا الفعاليات التي يوجد فيها حجوزات فعالة.',
                  icon: Icons.groups_outlined,
                );
              }

              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                itemCount: events.length,
                separatorBuilder: (_, __) => const SizedBox(height: 14),
                itemBuilder: (_, index) {
                  final event = events[index];

                  return Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(26),
                      border: Border.all(color: const Color(0xFFEAECEF)),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                event.title,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleLarge
                                    ?.copyWith(fontWeight: FontWeight.w900),
                              ),
                            ),
                            StatusChip(
                              label: eventStatusLabel(event.status),
                              color: statusColor(event.status),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _line(context, 'الموقع', event.location),
                        const SizedBox(height: 8),
                        _line(
                          context,
                          'موعد الحدث',
                          AppDateUtils.range(event.eventStartAt, event.eventEndAt),
                        ),
                        const SizedBox(height: 8),
                        _line(
                          context,
                          'عدد المشاركين',
                          '${event.participantsCount}',
                        ),
                        const SizedBox(height: 8),
                        _line(
                          context,
                          'إجمالي المقاعد المحجوزة',
                          '${event.reservedSeatsCount}',
                        ),
                        const SizedBox(height: 14),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: () {
                              Navigator.pushNamed(
                                context,
                                AppRouter.adminEventParticipants,
                                arguments: event.id,
                              );
                            },
                            icon: const Icon(Icons.visibility_rounded),
                            label: const Text('عرض المستخدمين المشتركين'),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _line(BuildContext context, String label, String value) {
    return Row(
      children: [
        Text(
          '$label: ',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: Colors.black87,
              ),
        ),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
          ),
        ),
      ],
    );
  }
}