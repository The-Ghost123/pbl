import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/currency_formatter.dart';
import '../../data/models/menu_item.dart';
import '../../state/app_state.dart';
import '../../widgets/oishi_app_bar.dart';
import '../../widgets/oishi_button.dart';
import '../../widgets/oishi_card.dart';

/// Matches Figma frame `OISHI — 06 Detail Pesanan` (node 7:208).
class OrderDetailScreen extends StatelessWidget {
  const OrderDetailScreen({super.key, required this.order});

  final OrderRecord order;

  @override
  Widget build(BuildContext context) {
    final activeStepIndex = OrderStatus.values.indexOf(order.status);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const OishiAppBar(title: 'Detail Pesanan'),
              const SizedBox(height: 12),
              Container(
                width: 76,
                height: 76,
                decoration: const BoxDecoration(
                  color: AppColors.successTint,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.check_rounded,
                  size: 36,
                  color: AppColors.forestGreenAlt,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Pesanan Diterima!',
                style: AppTextStyles.pageTitle,
              ),
              const SizedBox(height: 4),
              Text(
                'Pesanan kamu sedang diproses oleh penjual.',
                style: AppTextStyles.bodyMuted,
              ),
              const SizedBox(height: 16),
              Row(
                children: List.generate(OrderStatus.values.length, (index) {
                  final step = OrderStatus.values[index];
                  final isDone = index <= activeStepIndex;
                  return Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            color: isDone
                                ? AppColors.accentOrange
                                : AppColors.dotInactive,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          step.label,
                          style: AppTextStyles.caption.copyWith(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ),
              const SizedBox(height: 16),
              OishiCard(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    _OrderInfoRow(
                      label: 'No. Pesanan',
                      value: order.orderNumber,
                    ),
                    const SizedBox(height: 10),
                    _OrderInfoRow(
                      label: 'Tanggal',
                      value: order.dateLabel,
                    ),
                    const SizedBox(height: 10),
                    _OrderInfoRow(
                      label: 'Pembayaran',
                      value: order.paymentMethod,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              OishiCard(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: List.generate(order.items.length, (index) {
                    final cartItem = order.items[index];
                    return Padding(
                      padding: EdgeInsets.only(
                        bottom: index == order.items.length - 1 ? 0 : 12,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 58,
                            height: 55,
                            decoration: BoxDecoration(
                              color: AppColors.surfaceWarm,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              cartItem.menuItem.emoji,
                              style: const TextStyle(fontSize: 28),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  cartItem.menuItem.name,
                                  style: AppTextStyles.label,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  formatRupiah(cartItem.menuItem.price),
                                  style: AppTextStyles.priceMedium,
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '${cartItem.quantity}x',
                            style: AppTextStyles.label.copyWith(
                              color: AppColors.accentOrange,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ),
              ),
              const SizedBox(height: 16),
              OishiPrimaryButton(
                label: 'Kembali ke Beranda',
                onPressed: () {
                  AppStateScope.of(context).setTabIndex(0);
                  Navigator.of(context).popUntil((route) => route.isFirst);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OrderInfoRow extends StatelessWidget {
  const _OrderInfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTextStyles.bodyMuted),
        Text(
          value,
          style: AppTextStyles.label.copyWith(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}
