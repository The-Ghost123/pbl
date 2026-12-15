import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/currency_formatter.dart';
import '../../data/models/menu_item.dart';
import '../../state/app_state.dart';
import '../../widgets/oishi_app_bar.dart';
import '../../widgets/oishi_button.dart';
import '../../widgets/oishi_card.dart';
import '../../widgets/quantity_stepper.dart';

/// Matches Figma frame `OISHI — 03 Detail Menu` (node 7:97).
class MenuDetailScreen extends StatefulWidget {
  const MenuDetailScreen({super.key, required this.item});

  final MenuItem item;

  @override
  State<MenuDetailScreen> createState() => _MenuDetailScreenState();
}

class _MenuDetailScreenState extends State<MenuDetailScreen> {
  final _noteController = TextEditingController();
  int _quantity = 1;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const OishiAppBar(title: 'Detail Menu'),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                height: 220,
                decoration: BoxDecoration(
                  color: AppColors.surfaceWarm,
                  borderRadius: BorderRadius.circular(20),
                ),
                alignment: Alignment.center,
                child: Text(item.emoji, style: const TextStyle(fontSize: 100)),
              ),
              const SizedBox(height: 14),
              Text(
                item.name,
                style: AppTextStyles.pageTitle.copyWith(fontSize: 20),
              ),
              const SizedBox(height: 6),
              Text(
                formatRupiah(item.price),
                style: AppTextStyles.priceLarge,
              ),
              const SizedBox(height: 8),
              Text(
                item.description,
                style: AppTextStyles.bodyMuted,
              ),
              const SizedBox(height: 8),
              Text(
                '★★★★★  ${item.rating} • ${item.soldLabel}',
                style: AppTextStyles.label.copyWith(
                  fontSize: 12,
                  color: AppColors.goldStar,
                ),
              ),
              const SizedBox(height: 16),
              OishiCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Jumlah Pesanan', style: AppTextStyles.label),
                    QuantityStepper(
                      quantity: _quantity,
                      onDecrement: () {
                        if (_quantity > 1) {
                          setState(() => _quantity--);
                        }
                      },
                      onIncrement: () => setState(() => _quantity++),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              const Text('Catatan (Opsional)', style: AppTextStyles.label),
              const SizedBox(height: 6),
              TextField(
                controller: _noteController,
                style: AppTextStyles.body,
                decoration: const InputDecoration(
                  hintText: 'Contoh: tidak pedas, extra sambal...',
                ),
              ),
              const SizedBox(height: 18),
              OishiPrimaryButton(
                label: 'Tambah ke Keranjang',
                leadingIcon: Icons.shopping_cart_outlined,
                onPressed: () async {
                  try {
                    await AppStateScope.of(context).addToCart(
                      item,
                      quantity: _quantity,
                      note: _noteController.text.trim(),
                    );
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          '${item.name} ($_quantity) ditambahkan ke keranjang',
                        ),
                      ),
                    );
                    Navigator.of(context).pop();
                  } catch (e) {
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(e.toString())),
                    );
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
