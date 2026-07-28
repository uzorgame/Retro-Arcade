import 'package:flutter/material.dart';
import 'package:retro_arcade_collection/core/constants/app_colors.dart';

class GameScaffold extends StatelessWidget {
  final Widget body;
  final String? title;
  final Widget? leading;
  final List<Widget>? actions;
  final bool showAppBar;

  const GameScaffold({
    super.key,
    required this.body,
    this.title,
    this.leading,
    this.actions,
    this.showAppBar = true,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: showAppBar
          ? AppBar(
              backgroundColor: AppColors.boardBackground,
              foregroundColor: AppColors.textPrimary,
              title: title != null
                  ? Text(
                      title!,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    )
                  : null,
              leading: leading,
              actions: actions,
              elevation: 0,
            )
          : null,
      body: SafeArea(
        child: body,
      ),
    );
  }
}

