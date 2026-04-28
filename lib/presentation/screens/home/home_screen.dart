import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../data/models/consumable.dart';
import '../../providers/consumable_provider.dart';
import '../../providers/purchase_provider.dart';
import 'widgets/savings_card.dart';
import 'widgets/consumable_list_tile.dart';
import 'widgets/banner_ad_widget.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final consumables = ref.watch(consumablesProvider);
    final isPremium =
        ref.watch(isPremiumProvider).valueOrNull ?? false;

    final urgentItems = consumables
        .where((c) => c.status != ConsumableStatus.normal)
        .toList();
    final normalItems = consumables
        .where((c) => c.status == ConsumableStatus.normal)
        .toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'そろそろメモ',
          style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary),
        ),
        backgroundColor: AppColors.background,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined,
                color: AppColors.textSecondary),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: consumables.isEmpty
          ? const _EmptyState()
          : Column(
              children: [
                Expanded(
                  child: ListView(
                    padding:
                        const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    children: [
                      const SavingsCard(),
                      if (urgentItems.isNotEmpty) ...[
                        const SizedBox(height: 24),
                        const Text('そろそろ交換',
                            style: AppTextStyles.sectionTitle),
                        const SizedBox(height: 8),
                        ...urgentItems.map(
                            (c) => ConsumableListTile(item: c)),
                      ],
                      if (normalItems.isNotEmpty) ...[
                        const SizedBox(height: 24),
                        const Text('その他',
                            style: AppTextStyles.sectionTitle),
                        const SizedBox(height: 8),
                        ...normalItems.map(
                            (c) => ConsumableListTile(item: c)),
                      ],
                    ],
                  ),
                ),
                if (!isPremium) const BannerAdWidget(),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/add'),
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inbox_outlined,
              size: 72, color: AppColors.textTertiary),
          const SizedBox(height: 16),
          Text(
            '消耗品がありません',
            style: AppTextStyles.bodyLarge
                .copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 8),
          Text(
            '+ボタンから消耗品を追加',
            style: AppTextStyles.body
                .copyWith(color: AppColors.textTertiary),
          ),
        ],
      ),
    );
  }
}
