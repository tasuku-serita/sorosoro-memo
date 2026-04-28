import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../data/services/notification_service.dart';
import '../../../data/services/purchase_service.dart';
import '../../../data/repositories/consumable_repository.dart';
import '../../providers/consumable_provider.dart';
import '../../providers/purchase_provider.dart';
import '../../providers/settings_provider.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  String _version = '';
  bool _isRestoring = false;

  @override
  void initState() {
    super.initState();
    PackageInfo.fromPlatform()
        .then((info) => setState(() => _version = info.version));
  }

  Future<void> _selectNotificationTime() async {
    final settings = ref.read(settingsProvider);
    final picked = await showTimePicker(
      context: context,
      initialTime:
          TimeOfDay(hour: settings.hour, minute: settings.minute),
    );
    if (picked != null) {
      final updated =
          settings.copyWith(hour: picked.hour, minute: picked.minute);
      await ref.read(settingsProvider.notifier).update(updated);
      // 全通知を新しい時刻で再スケジュール
      final items = ref.read(consumableRepositoryProvider).getAll();
      await NotificationService.instance.rescheduleAll(items);
    }
  }

  Future<void> _restorePurchases() async {
    setState(() => _isRestoring = true);
    try {
      await PurchaseService.instance.restorePurchases();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('購入の復元が完了しました')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('復元に失敗しました: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isRestoring = false);
    }
  }

  Future<void> _openUrl(String url) async {
    final uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('リンクを開けませんでした')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final isPremium =
        ref.watch(isPremiumProvider).valueOrNull ?? false;
    final timeLabel =
        '${settings.hour.toString().padLeft(2, '0')}:${settings.minute.toString().padLeft(2, '0')}';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('設定', style: AppTextStyles.sectionTitle),
        backgroundColor: AppColors.background,
      ),
      body: ListView(
        children: [
          _SectionHeader(title: '通知'),
          _SettingsTile(
            title: '通知時刻',
            trailing: Text(timeLabel,
                style: AppTextStyles.body
                    .copyWith(color: AppColors.primary)),
            onTap: _selectNotificationTime,
          ),
          _AdvanceNoticeTile(
            label: '3日前に通知',
            value: settings.notify3DaysBefore,
            onChanged: (v) async {
              final updated =
                  settings.copyWith(notify3DaysBefore: v);
              await ref
                  .read(settingsProvider.notifier)
                  .update(updated);
              final items =
                  ref.read(consumableRepositoryProvider).getAll();
              await NotificationService.instance
                  .rescheduleAll(items);
            },
          ),
          _AdvanceNoticeTile(
            label: '1日前に通知',
            value: settings.notify1DayBefore,
            onChanged: (v) async {
              final updated =
                  settings.copyWith(notify1DayBefore: v);
              await ref
                  .read(settingsProvider.notifier)
                  .update(updated);
              final items =
                  ref.read(consumableRepositoryProvider).getAll();
              await NotificationService.instance
                  .rescheduleAll(items);
            },
          ),
          _AdvanceNoticeTile(
            label: '当日に通知',
            value: settings.notifyOnDay,
            onChanged: (v) async {
              final updated = settings.copyWith(notifyOnDay: v);
              await ref
                  .read(settingsProvider.notifier)
                  .update(updated);
              final items =
                  ref.read(consumableRepositoryProvider).getAll();
              await NotificationService.instance
                  .rescheduleAll(items);
            },
          ),
          _SectionHeader(title: 'プレミアム'),
          if (!isPremium)
            _PremiumUpgradeTile(
              onTap: () async {
                try {
                  await PurchaseService.instance.buyRemoveAds();
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                          content: Text('購入に失敗しました: $e')),
                    );
                  }
                }
              },
            )
          else
            const _SettingsTile(
              title: '広告を消す',
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.check_circle,
                      color: AppColors.success, size: 18),
                  SizedBox(width: 4),
                  Text('ご購入済み',
                      style: TextStyle(color: AppColors.success)),
                ],
              ),
            ),
          _SettingsTile(
            title: '購入を復元',
            onTap: _isRestoring ? null : _restorePurchases,
            trailing: _isRestoring
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2))
                : null,
          ),
          _SectionHeader(title: 'その他'),
          _SettingsTile(
            title: 'レビューを書く',
            onTap: () => _openUrl(
                // TODO: 本番URLに差し替え
                'https://apps.apple.com/jp/app/id0000000000'),
          ),
          _SettingsTile(
            title: 'お問い合わせ',
            onTap: () => _openUrl(
                'mailto:support@example.com?subject=そろそろメモ%20お問い合わせ'),
          ),
          _SettingsTile(
            title: 'プライバシーポリシー',
            onTap: () => _openUrl(
                // TODO: 本番URLに差し替え
                'https://example.com/privacy'),
          ),
          _SettingsTile(
            title: '利用規約',
            onTap: () => _openUrl(
                // TODO: 本番URLに差し替え
                'https://example.com/terms'),
          ),
          _SettingsTile(
            title: 'バージョン',
            trailing: Text(_version,
                style: AppTextStyles.body
                    .copyWith(color: AppColors.textSecondary)),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
      child: Text(
        title,
        style: AppTextStyles.caption.copyWith(
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.title,
    this.trailing,
    this.onTap,
  });

  final String title;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      tileColor: AppColors.surface,
      title: Text(title, style: AppTextStyles.bodyLarge),
      trailing: trailing ??
          (onTap != null
              ? const Icon(Icons.chevron_right,
                  color: AppColors.textTertiary)
              : null),
      onTap: onTap,
    );
  }
}

class _AdvanceNoticeTile extends StatelessWidget {
  const _AdvanceNoticeTile({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      tileColor: AppColors.surface,
      title: Text(label, style: AppTextStyles.bodyLarge),
      value: value,
      activeColor: AppColors.primary,
      onChanged: onChanged,
    );
  }
}

class _PremiumUpgradeTile extends StatelessWidget {
  const _PremiumUpgradeTile({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      tileColor: AppColors.primaryLight,
      leading: const Icon(Icons.workspace_premium,
          color: AppColors.primary),
      title: const Text('広告を消す',
          style: TextStyle(
              fontWeight: FontWeight.w600, color: AppColors.primary)),
      subtitle: Text('¥490 買い切り・登録無制限',
          style: AppTextStyles.caption
              .copyWith(color: AppColors.primary)),
      trailing: const Icon(Icons.chevron_right,
          color: AppColors.primary),
      onTap: onTap,
    );
  }
}
