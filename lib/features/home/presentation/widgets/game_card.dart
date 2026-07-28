import 'package:flutter/material.dart';
import 'package:retro_arcade_collection/core/constants/app_colors.dart';
import 'package:retro_arcade_collection/core/constants/app_dimensions.dart';
import 'package:retro_arcade_collection/core/widgets/app_button.dart';

class GameCard extends StatelessWidget {
  final String title;
  final String? bestScore;
  final VoidCallback onTap;

  const GameCard({
    super.key,
    required this.title,
    this.bestScore,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppDimensions.spacingL),
        decoration: BoxDecoration(
          color: AppColors.boardBackground,
          borderRadius: BorderRadius.circular(AppDimensions.radiusL),
          border: Border.all(
            color: AppColors.primary,
            width: 2,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: AppDimensions.fontSizeXL,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (bestScore != null) ...[
              const SizedBox(height: AppDimensions.spacingS),
              Text(
                'Best Score: $bestScore',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: AppDimensions.fontSizeM,
                ),
              ),
            ],
            const SizedBox(height: AppDimensions.spacingM),
            AppButton(
              text: 'Play',
              width: double.infinity,
              onPressed: onTap,
            ),
          ],
        ),
      ),
    );
  }
}



