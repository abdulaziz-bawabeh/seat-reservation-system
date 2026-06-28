import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/network/api_client.dart';
import '../../core/routing/app_router.dart';
import '../../data/models/event_model.dart';
import '../../data/services/event_service.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/event_card.dart';

class EventsScreen extends StatefulWidget {
  const EventsScreen({super.key});

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  final EventService _eventService = EventService();
  late Future<List<EventModel>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<EventModel>> _load() {
    final token = context.read<AuthProvider>().token!;
    return _eventService.getAvailableEvents(token);
  }

  Future<void> _refresh() async {
    setState(() => _future = _load());
    await _future;
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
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
                : 'تعذر تحميل الأحداث.';
            return EmptyState(
              title: 'حدث خطأ',
              subtitle: message,
              icon: Icons.error_outline_rounded,
            );
          }

          final events = snapshot.data ?? [];
          if (events.isEmpty) {
            return const EmptyState(
              title: 'لا توجد أحداث متاحة حالياً',
              subtitle: 'عند توفر فعاليات جديدة ستظهر هنا.',
              icon: Icons.event_busy_outlined,
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
            itemCount: events.length,
            separatorBuilder: (_, __) => const SizedBox(height: 14),
            itemBuilder: (context, index) {
              final event = events[index];
              return EventCard(
                event: event,
                onTap: () {
                  Navigator.pushNamed(
                    context,
                    AppRouter.eventDetails,
                    arguments: event.id,
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
