import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../providers/consumable_provider.dart';

class SavingsCard extends ConsumerWidget {
  const SavingsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final consumables = ref.watch(consumablesProvider);

    final now = DateTime.now();
    final firstOfMonth = DateTime(now.year, now.month, 1);

    int totalSavings = 0;
    for (final c in consumables) {
      if (c.priceYen != null &&
          c.lastReplacedAt.isAfter(firstOfMonth)) {
        totalSavings += c.priceYen!;
      }
    }

    final formatter = NumberFormat('#,###', 'ja_JP');

    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.savings_outlined,
                color: AppColors.primary, size: 24),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '今月の節約額',
                style: AppTextStyles.caption
                    .copyWith(color: AppColors.primary),
              ),
              Text(
                '¥${formatter.format(totalSavings)}',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
