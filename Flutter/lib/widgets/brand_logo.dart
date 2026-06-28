import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';

class BrandLogo extends StatelessWidget {
  final double size;
  final bool showText;
  final Color? textColor;

  const BrandLogo({
    super.key,
    this.size = 44,
    this.showText = true,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    final color = textColor ?? AppColors.textPrimary;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(size * 0.32),
          child: Image.asset(
            'assets/images/venezia_logo.png',
            height: size,
            width: size,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(
              height: size,
              width: size,
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(size * 0.32),
              ),
              child: Icon(
                Icons.event_seat_rounded,
                color: Colors.white,
                size: size * 0.56,
              ),
            ),
          ),
        ),
        if (showText) ...[
          const SizedBox(width: 10),
          Text(
            'Venezia',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: color,
                ),
          ),
        ],
      ],
    );
  }
}
