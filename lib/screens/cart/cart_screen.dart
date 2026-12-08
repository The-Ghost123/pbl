import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/currency_formatter.dart';
import '../../state/app_state.dart';
import '../../widgets/oishi_app_bar.dart';
import '../../widgets/oishi_button.dart';
import '../../widgets/oishi_card.dart';
import '../../widgets/quantity_stepper.dart';
import '../checkout/checkout_screen.dart';
import '../menu/menu_list_screen.dart';
import '../voucher/voucher_points_screen.dart';

/// Matches Figma frame `OISHI — 04 Keranjang` (node 7:120).
class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final items = appState.cartItems;
    final voucher = appState.appliedVoucher;

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          18,
          12,
          18,
          92 + MediaQuery.paddingOf(context).bottom,
        ),
        child: Column(
          children: [
            OishiAppBar(
              title: 'Keranjang',
              onBack: () => appState.setTabIndex(0),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: items.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('🛒', style: TextStyle(fontSize: 52)),
                          const SizedBox(height: 12),
                          const Text(
                            'Keranjang masih kosong',
                            style: AppTextStyles.sectionTitle,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Yuk pilih menu favoritmu dulu!',
                            style: AppTextStyles.bodyMuted,
                          ),
                          const SizedBox(height: 18),
                          SizedBox(
                            width: 210,
                            child: OishiPrimaryButton(
                              label: 'Lihat Daftar Menu',
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => const MenuListScreen(),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    )
                  : SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          OishiCard(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              children: List.generate(items.length, (index) {
                                final cartItem = items[index];
                                return Padding(
                                  padding: EdgeInsets.only(
                                    bottom: index == items.length - 1 ? 0 : 12,
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 58,
                                        height: 55,
                                        decoration: BoxDecoration(
                                          color: AppColors.surfaceWarm,
                                          borderRadius:
                                              BorderRadius.circular(10),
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
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              cartItem.menuItem.name,
                                              style: AppTextStyles.label,
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              formatRupiah(
                                                cartItem.menuItem.price,
                                              ),
                                              style: AppTextStyles.priceMedium,
                                            ),
                                          ],
                                        ),
                                      ),
                                      QuantityStepper(
                                        quantity: cartItem.quantity,
                                        onDecrement: () =>
                                            appState.updateCartQuantity(
                                          cartItem.menuItem.id,
                                          -1,
                                        ),
                                        onIncrement: () =>
                                            appState.updateCartQuantity(
                                          cartItem.menuItem.id,
                                          1,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }),
                            ),
                          ),
                          const SizedBox(height: 12),
                          InkWell(
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => const MenuListScreen(),
                                ),
                              );
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Text(
                                '+ Tambah menu lainnya',
                                style: AppTextStyles.label.copyWith(
                                  color: AppColors.accentOrange,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) =>
                                      const VoucherPointsScreen(fromCart: true),
                                ),
                              );
                            },
                            child: OishiCard(
                              padding: const EdgeInsets.all(13),
                              child: Row(
                                children: [
                                  const Text(
                                    '🎟️',
                                    style: TextStyle(fontSize: 22),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          voucher == null
                                              ? 'Punya voucher?'
                                              : 'Voucher: ${voucher.title}',
                                          style: AppTextStyles.label,
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          voucher == null
                                              ? 'Gunakan promo untuk hemat'
                                              : voucher.subtitle,
                                          style: AppTextStyles.caption,
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    voucher == null ? 'Pakai →' : 'Ganti →',
                                    style: AppTextStyles.label.copyWith(
                                      color: AppColors.accentOrange,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          OishiCard(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              children: [
                                _SummaryRow(
                                  label: 'Subtotal',
                                  value: formatRupiah(appState.subtotal),
                                ),
                                const SizedBox(height: 8),
                                _SummaryRow(
                                  label: 'Ongkir',
                                  value: formatRupiah(appState.deliveryFee),
                                ),
                                if (appState.voucherDiscount > 0) ...[
                                  const SizedBox(height: 8),
                                  _SummaryRow(
                                    label: 'Diskon Voucher',
                                    value:
                                        '-${formatRupiah(appState.voucherDiscount)}',
                                    valueColor: AppColors.forestGreen,
                                  ),
                                ],
                                const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 10),
                                  child: Divider(color: AppColors.border),
                                ),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Total Pembayaran',
                                      style: AppTextStyles.bodyMuted,
                                    ),
                                    Text(
                                      formatRupiah(appState.totalPayment),
                                      style: AppTextStyles.priceLarge.copyWith(
                                        fontSize: 16,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
            if (items.isNotEmpty) ...[
              const SizedBox(height: 12),
              OishiPrimaryButton(
                label: 'Checkout',
                trailingArrow: true,
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const CheckoutScreen(),
                    ),
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTextStyles.bodyMuted),
        Text(
          value,
          style: AppTextStyles.label.copyWith(
            color: valueColor ?? AppColors.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
