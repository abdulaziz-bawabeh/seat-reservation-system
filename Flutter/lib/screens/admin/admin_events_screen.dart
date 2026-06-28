import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/network/api_client.dart';
import '../../core/utils/status_translator.dart';
import '../../data/models/admin_events_bundle.dart';
import '../../data/services/admin_service.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/event_card.dart';
import '../../widgets/status_chip.dart';

class AdminEventsScreen extends StatefulWidget {
  const AdminEventsScreen({super.key});

  @override
  State<AdminEventsScreen> createState() => _AdminEventsScreenState();
}

class _AdminEventsScreenState extends State<AdminEventsScreen> {
  final AdminService _adminService = AdminService();
  String? _status;
  late Future<AdminEventsBundle> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<AdminEventsBundle> _load() {
    final token = context.read<AuthProvider>().token!;
    return _adminService.getEvents(token, status: _status);
  }

  Future<void> _refresh() async {
    setState(() => _future = _load());
    await _future;
  }

  Widget _summaryChip(String label, int value, String status) {
    return StatusChip(
      label: '$label: $value',
      color: statusColor(status),
    );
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
              title: 'تعذر تحميل الأحداث',
              subtitle: message,
              icon: Icons.error_outline_rounded,
            );
          }

          final bundle = snapshot.data!;
          final events = bundle.events;
          final summary = bundle.summary;

          return Column(
            children: [
              SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _filterChip('الكل', null),
                    const SizedBox(width: 8),
                    _filterChip('نشط', 'active'),
                    const SizedBox(width: 8),
                    _filterChip('التسجيل مغلق', 'registration_closed'),
                    const SizedBox(width: 8),
                    _filterChip('منتهي', 'ended'),
                    const SizedBox(width: 8),
                    _filterChip('ملغي', 'cancelled'),
                  ],
                ),
              ),
              SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _summaryChip('نشط', summary['active'] ?? 0, 'active'),
                    const SizedBox(width: 8),
                    _summaryChip(
                      'مغلق التسجيل',
                      summary['registration_closed'] ?? 0,
                      'registration_closed',
                    ),
                    const SizedBox(width: 8),
                    _summaryChip('منتهي', summary['ended'] ?? 0, 'ended'),
                    const SizedBox(width: 8),
                    _summaryChip('ملغي', summary['cancelled'] ?? 0, 'cancelled'),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: events.isEmpty
                    ? const EmptyState(
                        title: 'لا توجد أحداث ضمن الفلتر الحالي',
                        subtitle: 'جرّب فلتر آخر أو أنشئ حدثاً جديداً.',
                        icon: Icons.event_note_rounded,
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 120),
                        itemCount: events.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 14),
                        itemBuilder: (_, index) => EventCard(event: events[index]),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _filterChip(String label, String? value) {
    final selected = value == _status;

    return ChoiceChip(
      selected: selected,
      label: Text(label),
      onSelected: (_) {
        setState(() {
          _status = value;
          _future = _load();
        });
      },
    );
  }
}
