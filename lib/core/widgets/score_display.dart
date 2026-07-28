import 'package:flutter/material.dart';
import 'package:retro_arcade_collection/core/constants/app_colors.dart';
import 'package:retro_arcade_collection/core/constants/app_dimensions.dart';

class ScoreDisplay extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const ScoreDisplay({
    super.key,
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: AppDimensions.fontSizeS,
          ),
        ),
        const SizedBox(height: AppDimensions.spacingXS),
        Text(
          value,
          style: TextStyle(
            color: valueColor ?? AppColors.textAccent,
            fontSize: AppDimensions.fontSizeXL,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}



