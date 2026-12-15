import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../state/app_state.dart';
import '../../widgets/oishi_app_bar.dart';
import '../../widgets/oishi_card.dart';
import '../auth/login_screen.dart';
import '../voucher/voucher_points_screen.dart';

/// Matches Figma frame `OISHI — 08 Profil` (node 7:304).
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);

    final menuEntries = <({
      IconData icon,
      String title,
      VoidCallback onTap,
    })>[
      (
        icon: Icons.person_outline_rounded,
        title: 'Informasi Pribadi',
        onTap: () => _showInfoSnack(context, 'Informasi Pribadi'),
      ),
      (
        icon: Icons.my_location_rounded,
        title: 'Alamat Saya',
        onTap: () => _showInfoSnack(context, appState.deliveryAddress),
      ),
      (
        icon: Icons.receipt_long_outlined,
        title: 'Riwayat Pesanan',
        onTap: () => appState.setTabIndex(1),
      ),
      (
        icon: Icons.confirmation_number_outlined,
        title: 'Voucher & Poin',
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const VoucherPointsScreen(),
            ),
          );
        },
      ),
      (
        icon: Icons.favorite_border_rounded,
        title: 'Favorit Saya',
        onTap: () => _showInfoSnack(context, 'Favorit Saya'),
      ),
      (
        icon: Icons.settings_outlined,
        title: 'Pengaturan',
        onTap: () => _showInfoSnack(context, 'Pengaturan'),
      ),
      (
        icon: Icons.help_outline_rounded,
        title: 'Bantuan',
        onTap: () => _showInfoSnack(context, 'Pusat Bantuan OISHI'),
      ),
    ];

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          18,
          12,
          18,
          104 + MediaQuery.paddingOf(context).bottom,
        ),
        child: Column(
          children: [
            OishiAppBar(
              title: 'Profil Saya',
              onBack: () => appState.setTabIndex(0),
            ),
            const SizedBox(height: 12),
            OishiCard(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: const BoxDecoration(
                      color: AppColors.surfaceWarm,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.person_rounded,
                      size: 32,
                      color: AppColors.accentOrange,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          appState.userName,
                          style: AppTextStyles.sectionTitle.copyWith(
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          appState.userPhone,
                          style: AppTextStyles.bodyMuted,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Member OISHI',
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.accentOrange,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            OishiCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Column(
                children: List.generate(menuEntries.length, (index) {
                  final entry = menuEntries[index];
                  return InkWell(
                    onTap: entry.onTap,
                    child: SizedBox(
                      height: 44,
                      child: Row(
                        children: [
                          Icon(
                            entry.icon,
                            size: 20,
                            color: AppColors.accentOrange,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              entry.title,
                              style: AppTextStyles.body.copyWith(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right_rounded,
                            size: 20,
                            color: AppColors.textSecondary,
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: TextButton(
                onPressed: () async {
                  await appState.logout();
                  if (!context.mounted) return;
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute<void>(
                      builder: (_) => const LoginScreen(),
                    ),
                    (_) => false,
                  );
                },
                style: TextButton.styleFrom(
                  backgroundColor: AppColors.surfaceWarm,
                  foregroundColor: AppColors.dangerText,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),
                child: const Text(
                  'Keluar dari Akun',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showInfoSnack(BuildContext context, String label) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(label), duration: const Duration(seconds: 1)),
    );
  }
}
