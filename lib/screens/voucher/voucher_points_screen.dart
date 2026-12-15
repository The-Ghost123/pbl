import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../state/app_state.dart';
import '../../widgets/oishi_app_bar.dart';
import '../../widgets/oishi_card.dart';

/// Matches Figma frame `OISHI — 07 Voucher & Poin` (node 7:248).
class VoucherPointsScreen extends StatelessWidget {
  const VoucherPointsScreen({super.key, this.fromCart = false});

  final bool fromCart;

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const OishiAppBar(title: 'Voucher & Poin'),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'OISHI REWARDS',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textOnPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${appState.points} Poin',
                      style: AppTextStyles.rewardPoints,
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Kumpulkan poin dari setiap pesananmu',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.textOnPrimary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Lihat Riwayat Poin →',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textOnPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Voucher Tersedia',
                style: AppTextStyles.sectionTitle,
              ),
              const SizedBox(height: 10),
              ...List.generate(appState.vouchers.length, (index) {
                final voucher = appState.vouchers[index];
                final isApplied = appState.appliedVoucher?.id == voucher.id;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: OishiCard(
                    padding: const EdgeInsets.all(10),
                    borderRadius: 14,
                    child: Row(
                      children: [
                        Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: AppColors.surfaceWarm,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            voucher.emoji,
                            style: const TextStyle(fontSize: 24),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                voucher.title,
                                style: AppTextStyles.cardTitle,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                voucher.subtitle,
                                style: AppTextStyles.caption,
                              ),
                              Text(
                                voucher.expiryText,
                                style: AppTextStyles.caption,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: () async {
                            try {
                              await appState
                                  .applyVoucher(isApplied ? null : voucher);
                              if (!context.mounted) return;
                              if (fromCart && !isApplied) {
                                Navigator.of(context).pop();
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      isApplied
                                          ? 'Voucher dilepas'
                                          : 'Voucher ${voucher.title} diterapkan',
                                    ),
                                  ),
                                );
                              }
                            } catch (e) {
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(e.toString())),
                              );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isApplied
                                ? AppColors.forestGreen
                                : AppColors.primary,
                            foregroundColor: AppColors.textOnPrimary,
                            minimumSize: const Size(74, 34),
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            isApplied ? 'Dipakai' : 'Pakai',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
              const SizedBox(height: 4),
              OishiCard(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '1. Pesan makanan favoritmu',
                      style: AppTextStyles.body,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '2. Dapatkan poin dari transaksi',
                      style: AppTextStyles.body,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '3. Tukarkan poin dengan voucher',
                      style: AppTextStyles.body,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
