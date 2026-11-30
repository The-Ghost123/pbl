import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_text_styles.dart';

/// Compact quantity stepper (`−  1  +`) in `#EA5B0B` matching Detail Menu & Keranjang.
class QuantityStepper extends StatelessWidget {
  const QuantityStepper({
    super.key,
    required this.quantity,
    required this.onDecrement,
    required this.onIncrement,
  });

  final int quantity;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _StepperTapButton(symbol: '−', onTap: onDecrement),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Text(
            '$quantity',
            style: AppTextStyles.cardTitle.copyWith(
              color: AppColors.accentOrange,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        _StepperTapButton(symbol: '+', onTap: onIncrement),
      ],
    );
  }
}

class _StepperTapButton extends StatelessWidget {
  const _StepperTapButton({
    required this.symbol,
    required this.onTap,
  });

  final String symbol;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: Text(
          symbol,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.accentOrange,
          ),
        ),
      ),
    );
  }
}
