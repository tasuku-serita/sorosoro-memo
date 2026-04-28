import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/utils/date_utils.dart';
import '../../../data/models/consumable.dart';
import '../../../data/services/ad_service.dart';
import '../../../data/services/purchase_service.dart';
import '../../providers/consumable_provider.dart';
import '../../providers/purchase_provider.dart';

class DetailScreen extends ConsumerStatefulWidget {
  const DetailScreen({super.key, required this.consumableId});

  final String consumableId;

  @override
  ConsumerState<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends ConsumerState<DetailScreen> {
  bool _isReplacing = false;

  Future<void> _markReplaced(Consumable item) async {
    setState(() => _isReplacing = true);
    try {
      await ref
          .read(consumablesProvider.notifier)
          .markReplaced(item.id);

      // インタースティシャル広告の条件チェック
      final isPremium =
          ref.read(isPremiumProvider).valueOrNull ?? false;
      if (!isPremium) {
        await _handleInterstitialLogic();
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('お疲れさまでした！')),
        );
        context.go('/');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('エラーが発生しました: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isReplacing = false);
    }
  }

  Future<void> _handleInterstitialLogic() async {
    final prefs = await SharedPreferences.getInstance();
    final lastResetStr = prefs.getString('interstitial_reset_date');
    final count = prefs.getInt('replace_count_last_7days') ?? 0;

    final now = DateTime.now();
    DateTime? lastReset;
    if (lastResetStr != null) {
      lastReset = DateTime.tryParse(lastResetStr);
    }

    // 7日経過していたらリセット
    if (lastReset == null ||
        now.difference(lastReset).inDays >= 7) {
      await prefs.setInt('replace_count_last_7days', 1);
      await prefs.setString(
          'interstitial_reset_date', now.toIso8601String());
      return;
    }

    final newCount = count + 1;
    await prefs.setInt('replace_count_last_7days', newCount);

    if (newCount >= 3) {
      await AdService.instance.showInterstitialIfReady();
      // 表示後カウントをリセット
      await prefs.setInt('replace_count_last_7days', 0);
      await prefs.setString(
          'interstitial_reset_date', now.toIso8601String());
    }
  }

  Future<void> _deleteItem(Consumable item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('削除しますか?'),
        content: Text('「${item.name}」を削除します。'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('キャンセル')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('削除',
                style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await ref
          .read(consumablesProvider.notifier)
          .delete(item.id);
      if (mounted) context.go('/');
    }
  }

  @override
  Widget build(BuildContext context) {
    final consumables = ref.watch(consumablesProvider);
    final item = consumables
        .cast<Consumable?>()
        .firstWhere((c) => c?.id == widget.consumableId,
            orElse: () => null);

    if (item == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('消耗品が見つかりません')),
      );
    }

    final (statusBg, statusText) = _statusColors(item);
    final overdueLabel = AppDateUtils.overdueLabel(item.daysOverdue);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: Text(item.name, style: AppTextStyles.sectionTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined,
                color: AppColors.textSecondary),
            onPressed: () => context.push('/edit/${item.id}'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // アイコン + 名前
          Center(
            child: Column(
              children: [
                Text(_iconEmoji(item.iconKey),
                    style: const TextStyle(fontSize: 64)),
                const SizedBox(height: 12),
                Text(item.name,
                    style: const TextStyle(
                        fontSize: 24, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(
                  AppDateUtils.formatCycleDays(item.cycleDays),
                  style: AppTextStyles.body
                      .copyWith(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: statusBg,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(overdueLabel,
                      style: AppTextStyles.body.copyWith(
                          color: statusText,
                          fontWeight: FontWeight.w600)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),

          // 情報セクション
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                _InfoRow(
                  label: '前回交換',
                  value:
                      AppDateUtils.formatDate(item.lastReplacedAt),
                ),
                const Divider(height: 20, color: AppColors.border),
                _InfoRow(
                  label: '次回予定',
                  value: AppDateUtils.formatDate(
                      item.nextReplacementDate),
                ),
                const Divider(height: 20, color: AppColors.border),
                _InfoRow(
                  label: '経過/残り',
                  value: overdueLabel,
                  valueColor: statusText,
                ),
                const Divider(height: 20, color: AppColors.border),
                _InfoRow(
                  label: 'これまで交換',
                  value: '${item.replacementCount}回',
                ),
                if (item.priceYen != null) ...[
                  const Divider(height: 20, color: AppColors.border),
                  _InfoRow(
                    label: '登録価格',
                    value: '¥${item.priceYen}',
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 32),

          // 今日交換したボタン
          ElevatedButton.icon(
            onPressed: _isReplacing ? null : () => _markReplaced(item),
            icon: _isReplacing
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white))
                : const Icon(Icons.check_circle_outline),
            label: const Text('今日交換した',
                style: TextStyle(fontSize: 18)),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(double.infinity, 60),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
            ),
          ),
          const SizedBox(height: 20),

          // 削除リンク
          Center(
            child: TextButton(
              onPressed: () => _deleteItem(item),
              child: const Text('この消耗品を削除',
                  style: TextStyle(color: AppColors.danger)),
            ),
          ),
        ],
      ),
    );
  }

  (Color, Color) _statusColors(Consumable item) {
    switch (item.status) {
      case ConsumableStatus.overdue:
        return (AppColors.dangerBg, AppColors.danger);
      case ConsumableStatus.soon:
        return (AppColors.warningBg, AppColors.warning);
      case ConsumableStatus.normal:
        return (AppColors.successBg, AppColors.success);
    }
  }

  String _iconEmoji(String iconKey) {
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
    return map[iconKey] ?? '📦';
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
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
        Text(label,
            style: AppTextStyles.body
                .copyWith(color: AppColors.textSecondary)),
        Text(
          value,
          style: AppTextStyles.body.copyWith(
            fontWeight: FontWeight.w600,
            color: valueColor ?? AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
