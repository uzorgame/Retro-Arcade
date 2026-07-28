import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class LicensesPage extends StatelessWidget {
  const LicensesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [

            _buildTopBar(context),

            _buildTitle(),

            const SizedBox(height: 24),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionTitle('PROJECT LICENSE'),
                    const SizedBox(height: 16),
                    _buildRetroTextBox(
                      'Retro Arcade Collection\n\n'
                      'Copyright (c) 2024 UzorGame Inc.\n\n'
                      'This project is distributed under the MIT License.\n\n'
                      'Permission is hereby granted, free of charge, to any person obtaining a copy '
                      'of this software and associated documentation files (the "Software"), to deal '
                      'in the Software without restriction, including without limitation the rights '
                      'to use, copy, modify, merge, publish, distribute, sublicense, and/or sell '
                      'copies of the Software, and to permit persons to whom the Software is furnished '
                      'to do so, subject to the following conditions:\n\n'
                      'The above copyright notice and this permission notice shall be included in all '
                      'copies or substantial portions of the Software.',
                    ),
                    const SizedBox(height: 24),
                    
                    _buildSectionTitle('THIRD-PARTY LICENSES'),
                    const SizedBox(height: 16),
                    _buildRetroTextBox(
                      'This application uses the following open-source packages:\n\n'
                      '• audioplayers (MIT)\n'
                      '• device_info_plus (BSD-3-Clause)\n'
                      '• equatable (MIT)\n'
                      '• flame (MIT)\n'
                      '• flame_audio (MIT)\n'
                      '• flutter_bloc (MIT)\n'
                      '• get_it (MIT)\n'
                      '• go_router (BSD-3-Clause)\n'
                      '• google_fonts (Apache 2.0)\n'
                      '• hive_flutter (Apache 2.0)\n'
                      '• shared_preferences (BSD-3-Clause)\n'
                      '• url_launcher (BSD-3-Clause)\n'
                      '• uuid (MIT)\n'
                      '• vector_math (Zlib)\n'
                      '• vibration (MIT)\n\n'
                      'Flutter SDK (BSD-3-Clause)\n'
                      'Dart SDK (BSD-3-Clause)\n\n'
                      'All third-party libraries and assets remain the property of their respective owners.',
                    ),
                    const SizedBox(height: 24),
                    _buildDecorativeBricks(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [

          _buildRetroButton(
            icon: Icons.arrow_back,
            onPressed: () => context.pop(),
          ),
          const Spacer(),
        ],
      ),
    );
  }

  Widget _buildRetroButton({
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(4),
        splashColor: const Color(0xFFB85C38).withOpacity(0.3),
        highlightColor: const Color(0xFFB85C38).withOpacity(0.1),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            border: Border.all(
              color: const Color(0xFF636363),
              width: 2,
            ),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Icon(
            icon,
            color: const Color(0xFFB0B0B0),
            size: 24,
          ),
        ),
      ),
    );
  }

  Widget _buildTitle() {
    return ShaderMask(
      shaderCallback: (bounds) => const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFFFFD700),
          Color(0xFFB85C38),
        ],
      ).createShader(bounds),
      child: const Text(
        'LICENSES',
        style: TextStyle(
          fontSize: 36,
          fontWeight: FontWeight.bold,
          color: Colors.white,
          fontFamily: 'monospace',
          letterSpacing: 6,
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Row(
      children: [
        SizedBox(
          width: 24,
          height: 24,
          child: Image.asset(
            'assets/retro_tanks/sprites/flag.png',
            fit: BoxFit.contain,
            filterQuality: FilterQuality.none,
            errorBuilder: (context, error, stackTrace) {
              return const Icon(
                Icons.star,
                color: Color(0xFFFFD700),
                size: 20,
              );
            },
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: Color(0xFFFFD700),
              fontSize: 18,
              fontWeight: FontWeight.bold,
              fontFamily: 'monospace',
              letterSpacing: 2,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRetroTextBox(String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        border: Border.all(
          color: const Color(0xFF636363),
          width: 2,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Color(0xFFB0B0B0),
          fontSize: 14,
          fontFamily: 'monospace',
          height: 1.5,
        ),
      ),
    );
  }

  Widget _buildDecorativeBricks() {
    return Center(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(6, (index) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: SizedBox(
              width: 20,
              height: 20,
              child: Image.asset(
                'assets/retro_tanks/sprites/brick.png',
                fit: BoxFit.contain,
                filterQuality: FilterQuality.none,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: const Color(0xFF8B4513),
                  );
                },
              ),
            ),
          );
        }),
      ),
    );
  }
}













