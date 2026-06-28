import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../core/constants/app_colors.dart';
import '../core/utils/app_date_utils.dart';
import '../core/utils/status_translator.dart';
import '../data/models/event_model.dart';
import 'status_chip.dart';

class EventCard extends StatelessWidget {
  final EventModel event;
  final VoidCallback? onTap;
  final Widget? trailing;

  const EventCard({
    super.key,
    required this.event,
    this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final status = eventStatusLabel(event.status);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(28),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  height: 54,
                  width: 54,
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Icon(
                    Icons.event_seat_rounded,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        event.title,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w900,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        event.location,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                trailing ??
                    StatusChip(
                      label: status,
                      color: statusColor(event.status),
                    ),
              ],
            ),
            const SizedBox(height: 16),
            _infoRow(
              context,
              icon: Icons.schedule_rounded,
              label: 'موعد الحدث',
              value: AppDateUtils.range(event.eventStartAt, event.eventEndAt),
            ),
            const SizedBox(height: 10),
            _infoRow(
              context,
              icon: Icons.event_available_rounded,
              label: 'المقاعد المتاحة',
              value: '${event.availableSeats} / ${event.totalSeats}',
            ),
            const SizedBox(height: 10),
            _infoRow(
              context,
              icon: Icons.payments_rounded,
              label: 'السعر',
              value: '${event.price} USD',
            ),
          ],
        ),
      ),
    ).animate().fade(duration: 380.ms).slideY(
          begin: 0.12,
          end: 0,
          curve: Curves.easeOutCubic,
        );
  }

  Widget _infoRow(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, color: AppColors.secondary, size: 20),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
        ),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      ],
    );
  }
}