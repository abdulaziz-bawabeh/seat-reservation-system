import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/network/api_client.dart';
import '../../core/utils/app_date_utils.dart';
import '../../core/utils/status_translator.dart';
import '../../data/models/log_entry.dart';
import '../../data/models/log_type.dart';
import '../../data/services/admin_service.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/status_chip.dart';

class LogsListScreen extends StatefulWidget {
  final LogType type;

  const LogsListScreen({super.key, required this.type});

  @override
  State<LogsListScreen> createState() => _LogsListScreenState();
}

class _LogsListScreenState extends State<LogsListScreen> {
  final AdminService _adminService = AdminService();
  late Future<List<LogEntry>> _future;
  String? _action;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<LogEntry>> _load() {
    final token = context.read<AuthProvider>().token!;
    return _adminService.getLogs(
      token,
      widget.type,
      filters: {'action': _action},
    );
  }

  List<String> get _actions {
    switch (widget.type) {
      case LogType.events:
        return [
          'created',
          'updated',
          'deleted',
          'registration_closed',
          'ended',
          'cancelled',
        ];
      case LogType.bookings:
        return [
          'booking_created',
          'booking_confirmed',
          'booking_seats_cancelled',
          'booking_cancelled',
          'payment_success',
          'payment_failed',
        ];
      case LogType.logins:
        return [
          'login_success',
          'login_failed',
          'logout',
          'two_factor_success',
          'two_factor_failed',
        ];
    }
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
          title: Text(
            widget.type.label,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
          ),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
              child: DropdownButtonFormField<String?>(
                value: _action,
                decoration: const InputDecoration(
                  labelText: 'فلترة حسب الإجراء',
                  prefixIcon: Icon(Icons.filter_alt_rounded),
                ),
                items: [
                  const DropdownMenuItem<String?>(
                    value: null,
                    child: Text('الكل'),
                  ),
                  ..._actions.map(
                    (e) => DropdownMenuItem<String?>(
                      value: e,
                      child: Text(logActionLabel(e)),
                    ),
                  ),
                ],
                onChanged: (value) {
                  setState(() {
                    _action = value;
                    _future = _load();
                  });
                },
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _refresh,
                child: FutureBuilder<List<LogEntry>>(
                  future: _future,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (snapshot.hasError) {
                      final message = snapshot.error is ApiException
                          ? (snapshot.error as ApiException).message
                          : 'تعذر تحميل السجلات.';
                      return EmptyState(
                        title: 'تعذر تحميل السجلات',
                        subtitle: message,
                        icon: Icons.error_outline_rounded,
                      );
                    }

                    final logs = snapshot.data ?? [];
                    if (logs.isEmpty) {
                      return const EmptyState(
                        title: 'لا توجد سجلات',
                        subtitle: 'غيّر الفلتر أو انتظر ورود عمليات جديدة.',
                        icon: Icons.receipt_long_outlined,
                      );
                    }

                    return ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                      itemCount: logs.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 14),
                      itemBuilder: (_, index) {
                        final log = logs[index];
                        final actionLabel = logActionLabel(log.action);

                        return Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: const Color(0xFFEAECEF)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      actionLabel,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(fontWeight: FontWeight.w900),
                                    ),
                                  ),
                                  StatusChip(
                                    label: actionLabel,
                                    color: statusColor(log.action),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              _item(context, 'الوقت', AppDateUtils.full(log.createdAt)),
                              if (log.eventTitle != null) ...[
                                const SizedBox(height: 8),
                                _item(context, 'الحدث', log.eventTitle!),
                              ],
                              if (log.performerName != null) ...[
                                const SizedBox(height: 8),
                                _item(context, 'المنفذ', log.performerName!),
                              ],
                              if (log.userName != null) ...[
                                const SizedBox(height: 8),
                                _item(context, 'المستخدم', log.userName!),
                              ],
                              if (log.emailAttempted != null) ...[
                                const SizedBox(height: 8),
                                _item(
                                  context,
                                  'البريد المدخل',
                                  log.emailAttempted!,
                                ),
                              ],
                              if (log.bookingStatus != null) ...[
                                const SizedBox(height: 8),
                                _item(
                                  context,
                                  'حالة الحجز',
                                  bookingStatusLabel(log.bookingStatus!),
                                ),
                              ],
                              if (log.description != null &&
                                  log.description!.trim().isNotEmpty) ...[
                                const SizedBox(height: 10),
                                Text(
                                  log.description!,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ],
                              if (log.editedColumns.isNotEmpty) ...[
                                const SizedBox(height: 10),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: log.editedColumns
                                      .map(
                                        (e) => Chip(
                                          label: Text(e),
                                          visualDensity: VisualDensity.compact,
                                        ),
                                      )
                                      .toList(),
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
            ),
          ],
        ),
      ),
    );
  }

  Widget _item(BuildContext context, String label, String value) {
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