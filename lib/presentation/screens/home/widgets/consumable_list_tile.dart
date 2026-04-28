import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../data/models/consumable.dart';

class ConsumableListTile extends StatelessWidget {
  const ConsumableListTile({super.key, required this.item});

  final Consumable item;

  @override
  Widget build(BuildContext context) {
    final (bgColor, textColor) = _statusColors();
    final label = AppDateUtils.overdueLabel(item.daysOverdue);

    return GestureDetector(
      onTap: () => context.push('/detail/${item.id}'),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Text(_iconEmoji(),
                style: const TextStyle(fontSize: 26)),
            const SizedBox(width: 12),
            Expanded(
              child: Text(item.name,
                  style: AppTextStyles.sectionTitle),
            ),
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                label,
                style: AppTextStyles.caption.copyWith(
                    color: textColor,
                    fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }

  (Color, Color) _statusColors() {
    switch (item.status) {
      case ConsumableStatus.overdue:
        return (AppColors.dangerBg, AppColors.danger);
      case ConsumableStatus.soon:
        return (AppColors.warningBg, AppColors.warning);
      case ConsumableStatus.normal:
        return (const Color(0xFFF0F0F0), AppColors.textSecondary);
    }
  }

  String _iconEmoji() {
    const map = {
      'toothbrush': '🪥',
      'contact': '👁',
      'aircon': '❄️',
      'water': '💧',
      'shampoo': '🧴',
      'sponge': '🧽',
      'cutting_board': '🔪',
      'cloth': '🧹',
      'cosmetic': '💄',
      'humidifier': '💨',
      'air_purifier': '🌬',
      'supplement': '💊',
      'pillow': '🛏',
      'shoes': '👟',
      'car': '🚗',
      'laundry': '🌀',
      'fridge': '🧊',
      'default': '📦',
    };
    return map[item.iconKey] ?? '📦';
  }
}
