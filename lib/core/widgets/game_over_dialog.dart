import 'package:flutter/material.dart';
import 'package:retro_arcade_collection/core/constants/app_colors.dart';
import 'package:retro_arcade_collection/core/constants/app_dimensions.dart';
import 'package:retro_arcade_collection/core/constants/app_strings.dart';

class GameOverDialog extends StatelessWidget {
  final String gameName;
  final int score;
  final int? bestScore;
  final int? level;
  final int? lines;
  final VoidCallback? onRestart;
  final VoidCallback? onHome;
  final bool isNewRecord;

  const GameOverDialog({
    super.key,
    required this.gameName,
    required this.score,
    this.bestScore,
    this.level,
    this.lines,
    this.onRestart,
    this.onHome,
    this.isNewRecord = false,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.boardBackground,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusL),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.spacingL),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  AppStrings.gameOver,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: AppDimensions.fontSizeXL,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (isNewRecord)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimensions.spacingS,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.success,
                      borderRadius: BorderRadius.circular(AppDimensions.radiusS),
                    ),
                    child: const Text(
                      AppStrings.newRecord,
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: AppDimensions.fontSizeXS,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppDimensions.spacingL),

            _ScoreRow(label: AppStrings.finalScore, value: score.toString()),
            if (bestScore != null)
              _ScoreRow(
                label: AppStrings.bestScore,
                value: bestScore.toString(),
                valueColor: AppColors.textAccent,
              ),
            if (level != null)
              _ScoreRow(label: 'Level', value: level.toString()),
            if (lines != null)
              _ScoreRow(label: AppStrings.lines, value: lines.toString()),
            
            const SizedBox(height: AppDimensions.spacingXL),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                if (onHome != null)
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
                if (onRestart != null)
                  ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      onRestart?.call();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                    ),
                    child: Text(AppStrings.restart),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ScoreRow extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;

  const _ScoreRow({
    required this.label,
    required this.value,
    this.valueColor = AppColors.textPrimary,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppDimensions.spacingS),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: AppDimensions.fontSizeM,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: valueColor,
              fontSize: AppDimensions.fontSizeL,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}



