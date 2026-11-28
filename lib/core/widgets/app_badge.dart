import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_typography.dart';

class LevelBadge extends StatelessWidget {
  final String level;
  final bool isLarge;

  const LevelBadge({
    super.key,
    required this.level,
    this.isLarge = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = AppColors.getLevelColor(level);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isLarge ? 12 : 8,
        vertical: isLarge ? 6 : 3,
      ),
      decoration: BoxDecoration(
        color: color.withAlpha(30),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withAlpha(90), width: 1),
      ),
      child: Text(
        level.toUpperCase(),
        style: AppTypography.caption.copyWith(
          color: color,
          fontWeight: FontWeight.w700,
          fontSize: isLarge ? 13 : 11,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

class StreakBadge extends StatelessWidget {
  final int streakDays;

  const StreakBadge({
    super.key,
    required this.streakDays,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.accentLight,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.accent.withAlpha(90)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.local_fire_department, size: 16, color: AppColors.accentOrange),
          const SizedBox(width: 4),
          Text(
            '$streakDays Days',
            style: AppTypography.caption.copyWith(
              color: AppColors.accentOrange,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
