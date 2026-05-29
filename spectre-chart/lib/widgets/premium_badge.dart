import 'package:flutter/material.dart';
import '../utils/theme_constants.dart';

class PremiumBadge extends StatelessWidget {
  final bool isPremium;
  final int? daysRemaining;
  final double size;

  const PremiumBadge({
    super.key,
    required this.isPremium,
    this.daysRemaining,
    this.size = 24,
  });

  @override
  Widget build(BuildContext context) {
    if (!isPremium) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: AppColors.darkGrey,
          borderRadius: BorderRadius.circular(size / 2),
        ),
        child: const Icon(Icons.lock_outline, size: 14, color: AppColors.greyText),
      );
    }

    return Tooltip(
      message: daysRemaining != null ? 'Premium active: $daysRemaining days left' : 'Premium active',
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          gradient: AppColors.goldGradient,
          borderRadius: BorderRadius.circular(size / 2),
          boxShadow: [AppShadows.glowGold],
        ),
        child: const Icon(Icons.star, size: 14, color: Colors.white),
      ),
    );
  }
}