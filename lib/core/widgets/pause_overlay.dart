import 'package:flutter/material.dart';
import 'package:retro_arcade_collection/core/constants/app_colors.dart';
import 'package:retro_arcade_collection/core/constants/app_dimensions.dart';
import 'package:retro_arcade_collection/core/constants/app_strings.dart';

class PauseOverlay extends StatelessWidget {
  final VoidCallback onResume;
  final VoidCallback? onRestart;
  final VoidCallback? onHome;

  const PauseOverlay({
    super.key,
    required this.onResume,
    this.onRestart,
    this.onHome,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withOpacity(0.7),
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(AppDimensions.spacingXL),
          decoration: BoxDecoration(
            color: AppColors.boardBackground,
            borderRadius: BorderRadius.circular(AppDimensions.radiusL),
            border: Border.all(color: AppColors.primary, width: 2),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.pause_circle_filled,
                size: 64,
                color: AppColors.primary,
              ),
              const SizedBox(height: AppDimensions.spacingL),
              Text(
                AppStrings.pause.toUpperCase(),
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: AppDimensions.fontSizeXL,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: AppDimensions.spacingXL),
              SizedBox(
                width: 200,
                child: ElevatedButton(
                  onPressed: onResume,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      vertical: AppDimensions.spacingM,
                    ),
                  ),
                  child: Text(AppStrings.resume),
                ),
              ),
              if (onRestart != null) ...[
                const SizedBox(height: AppDimensions.spacingM),
                SizedBox(
                  width: 200,
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      onRestart?.call();
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.textPrimary,
                      side: const BorderSide(color: AppColors.primary),
                      padding: const EdgeInsets.symmetric(
                        vertical: AppDimensions.spacingM,
                      ),
                    ),
                    child: Text(AppStrings.restart),
                  ),
                ),
              ],
              if (onHome != null) ...[
                const SizedBox(height: AppDimensions.spacingM),
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    onHome?.call();
                  },
                  child: Text(
                    AppStrings.home,
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}



