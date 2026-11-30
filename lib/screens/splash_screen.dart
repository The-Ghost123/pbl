import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_text_styles.dart';
import '../widgets/oishi_button.dart';
import 'auth/login_screen.dart';
import 'main_shell.dart';

/// Matches Figma frame `OISHI — 01 Splash Screen` (node 7:2).
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 20),
          child: Column(
            children: [
              const Spacer(),
              Text(
                '☁  ☁  ☁',
                style: TextStyle(
                  fontSize: 22,
                  color: AppColors.cloudAccent,
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                '🍲',
                style: TextStyle(fontSize: 82),
              ),
              const SizedBox(height: 14),
              const Text(
                'OISHI',
                style: AppTextStyles.brandHero,
              ),
              const SizedBox(height: 10),
              Text(
                'Pesan Makanan Favoritmu',
                style: AppTextStyles.sectionTitle.copyWith(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.splashSubtitle,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Masakan lezat, hangat, dan dekat denganmu.',
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMuted,
              ),
              const SizedBox(height: 18),
              const Text(
                '🍛   🍚   🍗',
                style: TextStyle(fontSize: 34),
              ),
              const Spacer(),
              OishiPrimaryButton(
                label: 'Mulai Pesan',
                trailingArrow: true,
                onPressed: () {
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute<void>(
                      builder: (_) => const LoginScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () {
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute<void>(
                      builder: (_) => const MainShell(),
                    ),
                  );
                },
                child: Text(
                  'Masuk sebagai Tamu',
                  style: AppTextStyles.label.copyWith(
                    color: AppColors.forestGreen,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
