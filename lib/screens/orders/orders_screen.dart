import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/currency_formatter.dart';
import '../../state/app_state.dart';
import '../../widgets/oishi_app_bar.dart';
import '../../widgets/oishi_card.dart';
import 'order_detail_screen.dart';

/// Orders tab listing active and historical orders and linking to `OrderDetailScreen`.
class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final orders = appState.orders;

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 14),
        child: Column(
          children: [
            OishiAppBar(
              title: 'Pesanan Saya',
              onBack: () => appState.setTabIndex(0),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: orders.isEmpty
                  ? Center(
                      child: Text(
                        'Belum ada pesanan.',
                        style: AppTextStyles.bodyMuted,
                      ),
                    )
                  : ListView.separated(
                      padding: EdgeInsets.only(
                        bottom: 92 + MediaQuery.paddingOf(context).bottom,
                      ),
                      itemCount: orders.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final order = orders[index];
                        final firstItem =
                            order.items.isNotEmpty ? order.items.first : null;
                        return InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => OrderDetailScreen(order: order),
                              ),
                            );
                          },
                          child: OishiCard(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      order.orderNumber,
                                      style: AppTextStyles.cardTitle,
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.surfaceWarm,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        order.status.label,
                                        style: AppTextStyles.caption.copyWith(
                                          color: AppColors.primary,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  order.dateLabel,
                                  style: AppTextStyles.caption,
                                ),
                                if (firstItem != null) ...[
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      Text(
                                        firstItem.menuItem.emoji,
                                        style: const TextStyle(fontSize: 22),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          order.items.length > 1
                                              ? '${firstItem.menuItem.name} (+${order.items.length - 1} lainnya)'
                                              : firstItem.menuItem.name,
                                          style: AppTextStyles.body,
                                        ),
                                      ),
                                      Text(
                                        formatRupiah(order.totalAmount),
                                        style: AppTextStyles.priceMedium,
                                      ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
