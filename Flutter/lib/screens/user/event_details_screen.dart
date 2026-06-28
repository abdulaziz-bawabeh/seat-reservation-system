import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/network/api_client.dart';
import '../../core/utils/app_date_utils.dart';
import '../../core/utils/app_snackbar.dart';
import '../../core/utils/status_translator.dart';
import '../../data/models/event_model.dart';
import '../../data/models/seat_model.dart';
import '../../data/services/booking_service.dart';
import '../../data/services/event_service.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/info_tile.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/seat_map.dart';
import '../../widgets/status_chip.dart';

class EventDetailsScreen extends StatefulWidget {
  final int eventId;

  const EventDetailsScreen({super.key, required this.eventId});

  @override
  State<EventDetailsScreen> createState() => _EventDetailsScreenState();
}

class _EventDetailsScreenState extends State<EventDetailsScreen> {
  final EventService _eventService = EventService();
  final BookingService _bookingService = BookingService();

  late Future<EventModel> _future;
  final Set<int> _selectedSeatIds = <int>{};

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<EventModel> _load() {
    final token = context.read<AuthProvider>().token!;
    return _eventService.getEventDetails(token, widget.eventId);
  }

  Future<void> _refresh() async {
    setState(() => _future = _load());
    await _future;
  }

  List<SeatModel> _selectedAvailableSeats(EventModel event) {
    return event.seats
        .where((seat) => _selectedSeatIds.contains(seat.id) && seat.isAvailable)
        .toList();
  }

  void _syncSelectionWithLatestEvent(EventModel event) {
    final latestAvailableIds = event.seats
        .where((seat) => seat.isAvailable)
        .map((seat) => seat.id)
        .toSet();

    _selectedSeatIds.removeWhere((id) => !latestAvailableIds.contains(id));
  }

  Future<void> _openBookingSheet(EventModel event) async {
    final selectedSeats = _selectedAvailableSeats(event);

    if (selectedSeats.isEmpty) {
      showAppSnackBar(context, 'اختر مقعداً واحداً على الأقل.', isError: true);
      return;
    }

    final pinController = TextEditingController();
    final holderController = TextEditingController();
    final cardController = TextEditingController();
    final brandController = TextEditingController(text: 'visa');
    final expMonthController = TextEditingController();
    final expYearController = TextEditingController();

    final formKey = GlobalKey<FormState>();
    bool isLoading = false;

    final totalAmount = event.price * selectedSeats.length;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            Future<void> submitBooking() async {
              if (!formKey.currentState!.validate()) return;

              setModalState(() => isLoading = true);
              try {
                final token = this.context.read<AuthProvider>().token!;

                await _bookingService.createBooking(
                  token: token,
                  eventId: event.id,
                  seatIds: selectedSeats.map((e) => e.id).toList(),
                  pin: pinController.text.trim(),
                  cardHolderName: holderController.text.trim().isEmpty
                      ? null
                      : holderController.text.trim(),
                  cardNumber: cardController.text.trim().isEmpty
                      ? null
                      : cardController.text.trim(),
                  brand: brandController.text.trim().isEmpty
                      ? null
                      : brandController.text.trim(),
                  expMonth: expMonthController.text.trim().isEmpty
                      ? null
                      : int.tryParse(expMonthController.text.trim()),
                  expYear: expYearController.text.trim().isEmpty
                      ? null
                      : int.tryParse(expYearController.text.trim()),
                );

                if (!mounted) return;

                Navigator.pop(sheetContext);

                showDialog<void>(
                  context: this.context,
                  builder: (dialogContext) => AlertDialog(
                    title: const Text('تم الحجز بنجاح'),
                    content: Text(
                      'تم حجز ${selectedSeats.length} مقعد بنجاح في فعالية "${event.title}".',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(dialogContext),
                        child: const Text('رائع'),
                      ),
                    ],
                  ),
                );

                setState(() => _selectedSeatIds.clear());
                await _refresh();
              } on ApiException catch (e) {
                if (!mounted) return;
                showAppSnackBar(this.context, e.message, isError: true);
              } catch (_) {
                if (!mounted) return;
                showAppSnackBar(
                  this.context,
                  'تعذر إتمام عملية الحجز.',
                  isError: true,
                );
              } finally {
                if (mounted) {
                  setModalState(() => isLoading = false);
                }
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
                child: Form(
                  key: formKey,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          height: 5,
                          width: 60,
                          decoration: BoxDecoration(
                            color: AppColors.border,
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'إتمام الحجز',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w900),
                        ),
                        const SizedBox(height: 8),
                        Text('عدد المقاعد المختارة: ${selectedSeats.length}'),
                        const SizedBox(height: 8),
                        Text(
                          'المقاعد: ${selectedSeats.map((e) => e.seatNumber).join('، ')}',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'المبلغ الإجمالي: $totalAmount USD',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w900),
                        ),
                        const SizedBox(height: 18),
                        TextFormField(
                          controller: pinController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'PIN البطاقة',
                            prefixIcon: Icon(Icons.password_rounded),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'أدخل PIN';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.softGradient.colors.first,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Text(
                            'املأ بيانات البطاقة فقط إذا كانت هذه أول عملية دفع لهذا الحساب. في المرات التالية يكفي إدخال PIN فقط.',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: holderController,
                          decoration: const InputDecoration(
                            labelText: 'اسم حامل البطاقة',
                            prefixIcon: Icon(Icons.badge_rounded),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: cardController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'رقم البطاقة',
                            prefixIcon: Icon(Icons.credit_card_rounded),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: brandController,
                          decoration: const InputDecoration(
                            labelText: 'العلامة',
                            prefixIcon: Icon(Icons.style_rounded),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: expMonthController,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  labelText: 'الشهر',
                                  prefixIcon: Icon(
                                    Icons.calendar_month_rounded,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextFormField(
                                controller: expYearController,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  labelText: 'السنة',
                                  prefixIcon: Icon(
                                    Icons.calendar_today_rounded,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        PrimaryButton(
                          label: 'تأكيد الدفع والحجز',
                          icon: Icons.check_circle_rounded,
                          isLoading: isLoading,
                          onPressed: isLoading ? null : submitBooking,
                        ),
                      ],
                    ),
                  ),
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
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: FutureBuilder<EventModel>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              final message = snapshot.error is ApiException
                  ? (snapshot.error as ApiException).message
                  : 'تعذر تحميل الحدث.';
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(message),
                ),
              );
            }

            final event = snapshot.data!;
            _syncSelectionWithLatestEvent(event);

            final selectedSeats = _selectedAvailableSeats(event);
            final totalAmount = selectedSeats.length * event.price;
            final canBookNow = event.isBookable;

            return RefreshIndicator(
              onRefresh: _refresh,
              child: CustomScrollView(
                slivers: [
                  SliverAppBar(
                    expandedHeight: 230,
                    pinned: true,
                    stretch: true,
                    flexibleSpace: FlexibleSpaceBar(
                      titlePadding: const EdgeInsetsDirectional.only(
                        start: 18,
                        bottom: 18,
                      ),
                      title: Text(
                        event.title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                      background: Stack(
                        fit: StackFit.expand,
                        children: [
                          Container(
                            decoration: const BoxDecoration(
                              gradient: AppColors.primaryGradient,
                            ),
                          ),
                          Positioned(
                            left: -20,
                            top: 30,
                            child: Container(
                              height: 120,
                              width: 120,
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.12),
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                          Positioned(
                            right: -10,
                            bottom: -10,
                            child: Hero(
                              tag: 'event-${event.id}',
                              child: Container(
                                height: 150,
                                width: 150,
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(34),
                                ),
                                child: const Icon(
                                  Icons.event_seat_rounded,
                                  size: 64,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    leading: IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back_ios_new_rounded),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: StatusChip(
                                  label: eventStatusLabel(event.status),
                                  color: statusColor(event.status),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: StatusChip(
                                  label: 'المتاح ${event.availableSeats}',
                                  color: AppColors.info,
                                ),
                              ),
                            ],
                          ).animate().fade(),
                          const SizedBox(height: 16),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(28),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'عن الفعالية',
                                  style: Theme.of(context).textTheme.titleLarge
                                      ?.copyWith(fontWeight: FontWeight.w900),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  event.description.isEmpty
                                      ? 'لا يوجد وصف لهذه الفعالية.'
                                      : event.description,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                          InfoTile(
                            icon: Icons.location_on_rounded,
                            label: 'الموقع',
                            value: event.location,
                          ),
                          const SizedBox(height: 12),
                          InfoTile(
                            icon: Icons.schedule_rounded,
                            label: 'بداية الحدث',
                            value: AppDateUtils.full(event.eventStartAt),
                          ),
                          const SizedBox(height: 12),
                          InfoTile(
                            icon: Icons.schedule_send_rounded,
                            label: 'نهاية الحدث',
                            value: AppDateUtils.full(event.eventEndAt),
                          ),
                          const SizedBox(height: 12),
                          InfoTile(
                            icon: Icons.event_busy_rounded,
                            label: 'آخر موعد للتسجيل',
                            value: AppDateUtils.full(
                              event.registrationDeadline,
                            ),
                          ),
                          const SizedBox(height: 12),
                          InfoTile(
                            icon: Icons.payments_rounded,
                            label: 'السعر للمقعد الواحد',
                            value: '${event.price} USD',
                          ),
                          const SizedBox(height: 18),
                          SeatMap(
                            seats: event.seats,
                            selectedSeatIds: _selectedSeatIds,
                            onSeatToggled: (SeatModel seat) {
                              setState(() {
                                if (_selectedSeatIds.contains(seat.id)) {
                                  _selectedSeatIds.remove(seat.id);
                                } else {
                                  _selectedSeatIds.add(seat.id);
                                }
                              });
                            },
                          ),
                          const SizedBox(height: 14),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Column(
                              children: [
                                _summaryLine(
                                  context,
                                  'عدد المقاعد المختارة',
                                  '${selectedSeats.length}',
                                ),
                                const SizedBox(height: 10),
                                _summaryLine(
                                  context,
                                  'المقاعد المختارة',
                                  selectedSeats.isEmpty
                                      ? '-'
                                      : selectedSeats
                                            .map((e) => e.seatNumber)
                                            .join('، '),
                                ),
                                const SizedBox(height: 10),
                                _summaryLine(
                                  context,
                                  'الإجمالي',
                                  '$totalAmount USD',
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 18),
                          PrimaryButton(
                            label: !canBookNow
                                ? 'الحجز غير متاح حالياً'
                                : selectedSeats.isEmpty
                                ? 'اختر مقعداً واحداً على الأقل'
                                : 'احجز ${selectedSeats.length} مقعد الآن',
                            icon: Icons.verified_rounded,
                            onPressed: !canBookNow || selectedSeats.isEmpty
                                ? null
                                : () => _openBookingSheet(event),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _summaryLine(BuildContext context, String label, String value) {
    return Row(
      children: [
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
