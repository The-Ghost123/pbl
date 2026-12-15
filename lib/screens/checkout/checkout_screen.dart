import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/currency_formatter.dart';
import '../../state/app_state.dart';
import '../../widgets/oishi_app_bar.dart';
import '../../widgets/oishi_button.dart';
import '../../widgets/oishi_card.dart';
import '../orders/order_detail_screen.dart';

/// Matches Figma frame `OISHI — 05 Checkout` (node 7:175).
class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  static const List<String> _paymentMethods = [
    'Bayar di Tempat (COD)',
    'Transfer Bank',
    'E-Wallet (GoPay, OVO, DANA)',
  ];

  String _selectedPayment = _paymentMethods.first;
  final _noteController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _editAddressDialog(BuildContext context) async {
    final appState = AppStateScope.of(context);
    final addressCtrl = TextEditingController(text: appState.deliveryAddress);
    final detailCtrl = TextEditingController(text: appState.addressDetail);

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          title: const Text('Ubah Alamat', style: AppTextStyles.sectionTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: addressCtrl,
                decoration: const InputDecoration(labelText: 'Alamat Lengkap'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: detailCtrl,
                decoration: const InputDecoration(labelText: 'Detail Penerima'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                appState.updateAddress(
                  address: addressCtrl.text,
                  detail: detailCtrl.text,
                );
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );

    addressCtrl.dispose();
    detailCtrl.dispose();
  }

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
              const OishiAppBar(title: 'Checkout'),
              const SizedBox(height: 12),
              OishiCard(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.my_location_rounded,
                          size: 18,
                          color: AppColors.accentOrange,
                        ),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Text(
                            'Alamat Pengiriman',
                            style: AppTextStyles.cardTitle,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => _editAddressDialog(context),
                          child: Text(
                            'Ubah',
                            style: AppTextStyles.label.copyWith(
                              color: AppColors.accentOrange,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      appState.deliveryAddress,
                      style: AppTextStyles.body.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      appState.addressDetail,
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Metode Pembayaran',
                style: AppTextStyles.sectionTitle,
              ),
              const SizedBox(height: 8),
              ...List.generate(_paymentMethods.length, (index) {
                final method = _paymentMethods[index];
                final isSelected = method == _selectedPayment;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => setState(() => _selectedPayment = method),
                    child: Container(
                      height: 48,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.accentOrange
                              : AppColors.border,
                          width: isSelected ? 1.4 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            isSelected
                                ? Icons.radio_button_checked_rounded
                                : Icons.radio_button_off_rounded,
                            size: 20,
                            color: isSelected
                                ? AppColors.accentOrange
                                : AppColors.textSecondary,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            method,
                            style: AppTextStyles.body.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
              const SizedBox(height: 6),
              OishiCard(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Catatan untuk penjual',
                      style: AppTextStyles.label,
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _noteController,
                      style: AppTextStyles.body,
                      decoration: const InputDecoration(
                        filled: false,
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                        isDense: true,
                        hintText: 'Contoh: antar ke lobby, sambal dipisah...',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              OishiCard(
                padding: const EdgeInsets.all(14),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Total Pesanan',
                      style: AppTextStyles.cardTitle,
                    ),
                    Text(
                      formatRupiah(appState.totalPayment),
                      style: AppTextStyles.priceLarge,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              OishiPrimaryButton(
                label: _isSubmitting ? 'Memproses...' : 'Pesan Sekarang',
                trailingArrow: !_isSubmitting,
                onPressed: (appState.cartItems.isEmpty || _isSubmitting)
                    ? null
                    : () async {
                        setState(() => _isSubmitting = true);
                        try {
                          final order = await appState.placeOrder(
                            paymentMethod: _selectedPayment,
                            note: _noteController.text.trim(),
                          );
                          if (!context.mounted) return;
                          Navigator.of(context).pushReplacement(
                            MaterialPageRoute<void>(
                              builder: (_) => OrderDetailScreen(order: order),
                            ),
                          );
                        } catch (e) {
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(e.toString())),
                          );
                        } finally {
                          if (mounted) {
                            setState(() => _isSubmitting = false);
                          }
                        }
                      },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
