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
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Column(
            children: [
              const Spacer(),
              const Text(
                '☁  ☁  ☁',
                style: TextStyle(
                  fontSize: 22,
                  color: AppColors.cloudAccent,
                ),
              ),
              const SizedBox(height: 18),
              Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  color: AppColors.surfaceAuthWarm,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.12),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Image.asset(
                    'assets/images/oishi_bowl.png',
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text('OISHI', style: AppTextStyles.brandHero),
              const SizedBox(height: 10),
              Text(
                'Pesan Makanan Favoritmu',
                style: AppTextStyles.sectionTitle.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.splashSubtitle,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Masakan lezat, hangat, dan dekat denganmu.',
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMuted.copyWith(fontSize: 13),
              ),
              const SizedBox(height: 24),
              const Text(
                '🍲   🍛   🍗',
                style: TextStyle(fontSize: 30),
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
