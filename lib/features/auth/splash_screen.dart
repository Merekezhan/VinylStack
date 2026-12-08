import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../roulette/vinyl_disc.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: AppColors.burgundy,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const VinylDisc(size: 180),

                const SizedBox(height: 32),

                Text(
                  'VinylStack',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.displayMedium?.copyWith(
                    color: AppColors.ivory,
                  ),
                ),

                const SizedBox(height: 12),

                Text(
                  'Collect. Listen. Remember.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.cream,
                  ),
                ),

                const SizedBox(height: 40),

                const CircularProgressIndicator(
                  color: AppColors.gold,
                  strokeWidth: 2,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
