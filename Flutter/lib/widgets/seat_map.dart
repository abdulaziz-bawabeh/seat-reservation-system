import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../core/constants/app_colors.dart';
import '../data/models/seat_model.dart';

class SeatMap extends StatelessWidget {
  final List<SeatModel> seats;
  final Set<int> selectedSeatIds;
  final ValueChanged<SeatModel> onSeatToggled;

  const SeatMap({
    super.key,
    required this.seats,
    required this.selectedSeatIds,
    required this.onSeatToggled,
  });

  @override
  Widget build(BuildContext context) {
    if (seats.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Container(
            height: 12,
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'واجهة القاعة',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 18),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: seats.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.05,
            ),
            itemBuilder: (context, index) {
              final seat = seats[index];
              final isSelected = selectedSeatIds.contains(seat.id);
              final isAvailable = seat.isAvailable;

              return GestureDetector(
                onTap: isAvailable ? () => onSeatToggled(seat) : null,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 260),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.accent
                        : isAvailable
                            ? Colors.white
                            : AppColors.secondary.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primary
                          : isAvailable
                              ? AppColors.border
                              : AppColors.secondary,
                      width: 1.2,
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: AppColors.accent.withOpacity(0.35),
                              blurRadius: 16,
                              offset: const Offset(0, 8),
                            ),
                          ]
                        : null,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.event_seat_rounded,
                        color: isSelected
                            ? Colors.white
                            : isAvailable
                                ? AppColors.primary
                                : Colors.white,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        seat.seatNumber,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w900,
                              color: isSelected
                                  ? Colors.white
                                  : isAvailable
                                      ? AppColors.textPrimary
                                      : Colors.white,
                            ),
                      ),
                    ],
                  ),
                ),
              ).animate().fade(duration: 250.ms, delay: (index * 20).ms);
            },
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            alignment: WrapAlignment.center,
            children: const [
              _Legend(color: Colors.white, border: true, label: 'متاح'),
              _Legend(color: AppColors.accent, label: 'مختار'),
              _Legend(color: AppColors.secondary, label: 'محجوز'),
            ],
          ),
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  final Color color;
  final String label;
  final bool border;

  const _Legend({
    required this.color,
    required this.label,
    this.border = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: 18,
          width: 18,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(6),
            border: border ? Border.all(color: AppColors.border) : null,
          ),
        ),
        const SizedBox(width: 6),
        Text(label),
      ],
    );
  }
}