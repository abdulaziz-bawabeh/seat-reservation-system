import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/network/api_client.dart';
import '../../core/routing/app_router.dart';
import '../../core/utils/app_date_utils.dart';
import '../../data/models/event_participants_bundle.dart';
import '../../data/services/admin_service.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/empty_state.dart';

class AdminEventParticipantsScreen extends StatefulWidget {
  final int eventId;

  const AdminEventParticipantsScreen({super.key, required this.eventId});

  @override
  State<AdminEventParticipantsScreen> createState() =>
      _AdminEventParticipantsScreenState();
}

class _AdminEventParticipantsScreenState
    extends State<AdminEventParticipantsScreen> {
  final AdminService _adminService = AdminService();
  late Future<EventParticipantsBundle> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<EventParticipantsBundle> _load() {
    final token = context.read<AuthProvider>().token!;
    return _adminService.getEventParticipants(token, widget.eventId);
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
          title: const Text('المستخدمون المشتركون'),
        ),
        body: RefreshIndicator(
          onRefresh: _refresh,
          child: FutureBuilder<EventParticipantsBundle>(
            future: _future,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (snapshot.hasError) {
                final message = snapshot.error is ApiException
                    ? (snapshot.error as ApiException).message
                    : 'تعذر تحميل المشاركين.';
                return EmptyState(
                  title: 'حدث خطأ',
                  subtitle: message,
                  icon: Icons.error_outline_rounded,
                );
              }

              final bundle = snapshot.data!;
              final participants = bundle.participants;

              if (participants.isEmpty) {
                return const EmptyState(
                  title: 'لا يوجد مشتركون حالياً',
                  subtitle: 'هذه الفعالية لا تحتوي على حجوزات فعالة الآن.',
                  icon: Icons.person_off_rounded,
                );
              }

              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                itemCount: participants.length + 1,
                separatorBuilder: (_, __) => const SizedBox(height: 14),
                itemBuilder: (_, index) {
                  if (index == 0) {
                    return Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: const Color(0xFFEAECEF)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            bundle.event.title,
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(fontWeight: FontWeight.w900),
                          ),
                          const SizedBox(height: 8),
                          Text(bundle.event.location),
                          const SizedBox(height: 8),
                          Text(
                            'عدد المشاركين: ${bundle.event.participantsCount} | المقاعد المحجوزة: ${bundle.event.reservedSeatsCount}',
                          ),
                        ],
                      ),
                    );
                  }

                  final booking = participants[index - 1];
                  final user = booking.user;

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
                            CircleAvatar(
                              radius: 24,
                              child: Text(
                                user?.fullName.isNotEmpty == true
                                    ? user!.fullName[0]
                                    : 'U',
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                user?.fullName ?? 'مستخدم',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w900),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        _line(context, 'البريد', user?.email ?? '-'),
                        const SizedBox(height: 8),
                        _line(context, 'الهاتف', user?.phoneNumber ?? '-'),
                        const SizedBox(height: 8),
                        _line(
                          context,
                          'تاريخ الحجز',
                          AppDateUtils.full(booking.bookingDate),
                        ),
                        const SizedBox(height: 8),
                        _line(
                          context,
                          'عدد المقاعد الحالية',
                          '${booking.bookedSeatsCount}',
                        ),
                        const SizedBox(height: 8),
                        _line(
                          context,
                          'إجمالي المدفوع',
                          '${booking.payment?.amount ?? booking.paidAmount} USD',
                        ),
                        const SizedBox(height: 14),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: () {
                              Navigator.pushNamed(
                                context,
                                AppRouter.adminBookingSeats,
                                arguments: booking.id,
                              );
                            },
                            icon: const Icon(Icons.event_seat_rounded),
                            label: const Text('عرض المقاعد التي حجزها'),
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