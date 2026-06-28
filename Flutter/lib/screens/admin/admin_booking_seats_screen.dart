import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/network/api_client.dart';
import '../../data/models/admin_booking_seats_bundle.dart';
import '../../data/services/admin_service.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/empty_state.dart';

class AdminBookingSeatsScreen extends StatefulWidget {
  final int bookingId;

  const AdminBookingSeatsScreen({super.key, required this.bookingId});

  @override
  State<AdminBookingSeatsScreen> createState() => _AdminBookingSeatsScreenState();
}

class _AdminBookingSeatsScreenState extends State<AdminBookingSeatsScreen> {
  final AdminService _adminService = AdminService();
  late Future<AdminBookingSeatsBundle> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<AdminBookingSeatsBundle> _load() {
    final token = context.read<AuthProvider>().token!;
    return _adminService.getBookingSeatsForAdmin(token, widget.bookingId);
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
          title: const Text('المقاعد المحجوزة'),
        ),
        body: RefreshIndicator(
          onRefresh: _refresh,
          child: FutureBuilder<AdminBookingSeatsBundle>(
            future: _future,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (snapshot.hasError) {
                final message = snapshot.error is ApiException
                    ? (snapshot.error as ApiException).message
                    : 'تعذر تحميل المقاعد.';
                return EmptyState(
                  title: 'حدث خطأ',
                  subtitle: message,
                  icon: Icons.error_outline_rounded,
                );
              }

              final bundle = snapshot.data!;
              final seats = bundle.seats;

              if (seats.isEmpty) {
                return const EmptyState(
                  title: 'لا توجد مقاعد فعالة',
                  subtitle: 'هذا الحجز لا يحتوي حالياً على مقاعد محجوزة فعالة.',
                  icon: Icons.event_seat_outlined,
                );
              }

              return ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                children: [
                  Container(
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
                          bundle.booking.event?.title ?? 'بدون عنوان',
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(fontWeight: FontWeight.w900),
                        ),
                        const SizedBox(height: 8),
                        Text(bundle.booking.user?.fullName ?? 'مستخدم'),
                        const SizedBox(height: 8),
                        Text('عدد المقاعد الحالية: ${bundle.booking.bookedSeatsCount}'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: seats.map((seat) {
                      return Container(
                        width: 100,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 16,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: const Color(0xFFEAECEF)),
                        ),
                        child: Column(
                          children: [
                            const Icon(Icons.event_seat_rounded),
                            const SizedBox(height: 8),
                            Text(
                              seat.seatNumber,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w900),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}