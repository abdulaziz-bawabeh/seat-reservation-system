import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/network/api_client.dart';
import '../../core/utils/app_date_utils.dart';
import '../../core/utils/app_snackbar.dart';
import '../../core/utils/status_translator.dart';
import '../../data/models/booking_model.dart';
import '../../data/models/booking_seat_model.dart';
import '../../data/services/booking_service.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/status_chip.dart';

class BookingsScreen extends StatefulWidget {
  const BookingsScreen({super.key});

  @override
  State<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends State<BookingsScreen> {
  final BookingService _bookingService = BookingService();
  String? _statusFilter;

  late Future<List<BookingModel>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<BookingModel>> _load() {
    final token = context.read<AuthProvider>().token;

    if (token == null || token.isEmpty) {
      return Future.value(const []);
    }

    return _bookingService.getMyBookings(token, status: _statusFilter);
  }

  Future<void> _refresh() async {
    setState(() => _future = _load());
    await _future;
  }

  Future<void> _openCancelSeatsSheet(BookingModel booking) async {
    final token = context.read<AuthProvider>().token;

    if (token == null || token.isEmpty) {
      showAppSnackBar(
        context,
        'انتهت الجلسة، سجّل الدخول من جديد.',
        isError: true,
      );
      return;
    }

    final seatsFuture = _bookingService.getBookingSeats(token, booking.id);

    final selectedSeatIds = <int>{};
    bool isSubmitting = false;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            Future<void> submit() async {
              if (selectedSeatIds.isEmpty) {
                showAppSnackBar(
                  this.context,
                  'اختر مقعداً واحداً على الأقل للسحب.',
                  isError: true,
                );
                return;
              }

              setModalState(() => isSubmitting = true);

              try {
                await _bookingService.cancelSeats(
                  token: token,
                  bookingId: booking.id,
                  seatIds: selectedSeatIds.toList(),
                );

                if (!mounted) return;

                Navigator.of(sheetContext).pop();

                showAppSnackBar(
                  this.context,
                  'تم سحب المقاعد المحددة بدون استرجاع المبلغ.',
                );

                setState(() {
                  _future = _load();
                });
              } on ApiException catch (e) {
                if (!mounted) return;

                setModalState(() => isSubmitting = false);

                showAppSnackBar(this.context, e.message, isError: true);
              } catch (e) {
                if (!mounted) return;

                setModalState(() => isSubmitting = false);

                showAppSnackBar(
                  this.context,
                  'تعذر سحب المقاعد المحددة.',
                  isError: true,
                );
              }
            }

            return Padding(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 16,
                bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 20,
              ),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: FutureBuilder<List<BookingSeatModel>>(
                  future: seatsFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 30),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }

                    if (snapshot.hasError) {
                      final message = snapshot.error is ApiException
                          ? (snapshot.error as ApiException).message
                          : 'تعذر تحميل المقاعد.';
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        child: Text(message, textAlign: TextAlign.center),
                      );
                    }

                    final seats = snapshot.data ?? [];

                    if (seats.isEmpty) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 20),
                        child: Text(
                          'لا توجد مقاعد فعالة داخل هذا الحجز.',
                          textAlign: TextAlign.center,
                        ),
                      );
                    }

                    return SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            height: 5,
                            width: 60,
                            decoration: BoxDecoration(
                              color: const Color(0xFFE6E8EF),
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'سحب مقاعد من الحجز',
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.w900),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'اختر المقعد أو المقاعد التي تريد سحبها. لن يتم استرجاع المبلغ.',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 18),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: seats.map((seat) {
                              final selected = selectedSeatIds.contains(
                                seat.seatId,
                              );
                              return FilterChip(
                                selected: selected,
                                label: Text(seat.seatNumber),
                                onSelected: (_) {
                                  setModalState(() {
                                    if (selected) {
                                      selectedSeatIds.remove(seat.seatId);
                                    } else if (seat.seatId != null) {
                                      selectedSeatIds.add(seat.seatId!);
                                    }
                                  });
                                },
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 18),
                          PrimaryButton(
                            label: selectedSeatIds.isEmpty
                                ? 'اختر المقاعد أولاً'
                                : 'تأكيد سحب ${selectedSeatIds.length} مقعد',
                            icon: Icons.remove_circle_rounded,
                            isLoading: isSubmitting,
                            onPressed: isSubmitting ? null : submit,
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _refresh,
      child: Column(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _filterChip('الكل', null),
                const SizedBox(width: 8),
                _filterChip('محجوز', 'booked'),
                const SizedBox(width: 8),
                _filterChip('ملغي', 'cancelled'),
                const SizedBox(width: 8),
                _filterChip('قيد الانتظار', 'pending'),
              ],
            ),
          ),
          Expanded(
            child: FutureBuilder<List<BookingModel>>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  final message = snapshot.error is ApiException
                      ? (snapshot.error as ApiException).message
                      : 'تعذر تحميل الحجوزات.';
                  return EmptyState(
                    title: 'تعذر تحميل البيانات',
                    subtitle: message,
                    icon: Icons.error_outline_rounded,
                  );
                }

                final bookings = snapshot.data ?? [];
                if (bookings.isEmpty) {
                  return const EmptyState(
                    title: 'لا يوجد حجوزات بعد',
                    subtitle: 'عندما تحجز مقعداً أو أكثر سيظهر هنا مباشرة.',
                    icon: Icons.confirmation_number_outlined,
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 120),
                  itemCount: bookings.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 14),
                  itemBuilder: (context, index) {
                    final booking = bookings[index];
                    final canCancelSeats =
                        booking.status == 'booked' &&
                        booking.activeSeats.isNotEmpty &&
                        booking.bookedSeatsCount > 0;

                    return Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(26),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.03),
                            blurRadius: 16,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Container(
                                height: 48,
                                width: 48,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(16),
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFFF4A64D),
                                      Color(0xFFF07071),
                                    ],
                                  ),
                                ),
                                child: const Icon(
                                  Icons.local_activity_rounded,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  booking.event?.title ?? 'بدون عنوان',
                                  style: Theme.of(context).textTheme.titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w900),
                                ),
                              ),
                              StatusChip(
                                label: bookingStatusLabel(booking.status),
                                color: statusColor(booking.status),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          _line(
                            context,
                            'الموقع',
                            booking.event?.location ?? '-',
                            Icons.location_on_rounded,
                          ),
                          const SizedBox(height: 10),
                          _line(
                            context,
                            'عدد المقاعد الحالية',
                            '${booking.bookedSeatsCount}',
                            Icons.event_seat_rounded,
                          ),
                          const SizedBox(height: 10),
                          _line(
                            context,
                            'المقاعد الحالية',
                            booking.activeSeatNumbersLabel,
                            Icons.chair_alt_rounded,
                          ),
                          const SizedBox(height: 10),
                          _line(
                            context,
                            'موعد الحجز',
                            AppDateUtils.full(booking.bookingDate),
                            Icons.access_time_filled_rounded,
                          ),
                          const SizedBox(height: 10),
                          _line(
                            context,
                            'إجمالي المدفوع',
                            '${booking.payment?.amount ?? booking.paidAmount} USD',
                            Icons.payments_rounded,
                          ),
                          if (canCancelSeats) ...[
                            const SizedBox(height: 16),
                            PrimaryButton(
                              label: 'سحب كرسي أو أكثر',
                              icon: Icons.remove_circle_outline_rounded,
                              onPressed: () => _openCancelSeatsSheet(booking),
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip(String label, String? value) {
    final selected = value == _statusFilter;

    return ChoiceChip(
      selected: selected,
      label: Text(label),
      onSelected: (_) {
        setState(() {
          _statusFilter = value;
          _future = _load();
        });
      },
    );
  }

  Widget _line(
    BuildContext context,
    String label,
    String value,
    IconData icon,
  ) {
    return Row(
      children: [
        Icon(icon, size: 18),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w800,
            color: Colors.black87,
          ),
        ),
        Expanded(child: Text(value, textAlign: TextAlign.end)),
      ],
    );
  }
}
