import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/constants/preset_items.dart';
import '../../../core/utils/date_utils.dart';
import '../../../data/models/consumable.dart';
import '../../../data/services/notification_service.dart';
import '../../providers/consumable_provider.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  late Set<int> _selectedIndices;
  bool _isLoading = false;
  final _uuid = const Uuid();

  @override
  void initState() {
    super.initState();
    _selectedIndices = Set.from(defaultSelectedIndices);
  }

  Future<void> _start() async {
    if (_selectedIndices.isEmpty) return;
    setState(() => _isLoading = true);
    try {
      await NotificationService.instance.requestPermission();

      final notifier = ref.read(consumablesProvider.notifier);
      final now = DateTime.now();

      for (final i in _selectedIndices) {
        final preset = presetItems[i];
        await notifier.add(Consumable(
          id: _uuid.v4(),
          name: preset.name,
          cycleDays: preset.cycleDays,
          lastReplacedAt: now,
          priceYen: preset.defaultPriceYen,
          iconKey: preset.iconKey,
          createdAt: now,
        ));
      }

      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('onboarding_completed', true);

      if (mounted) context.go('/');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('エラーが発生しました: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _skip() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_completed', true);
    if (mounted) context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('よく使うものを選んでください',
                      style: AppTextStyles.header),
                  const SizedBox(height: 4),
                  Text(
                    'あとで変更できます',
                    style: AppTextStyles.body
                        .copyWith(color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: AppColors.border),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 8),
                itemCount: presetItems.length,
                itemBuilder: (context, i) {
                  final preset = presetItems[i];
                  final selected = _selectedIndices.contains(i);
                  return CheckboxListTile(
                    value: selected,
                    onChanged: (v) => setState(() {
                      if (v == true) {
                        _selectedIndices.add(i);
                      } else {
                        _selectedIndices.remove(i);
                      }
                    }),
                    title: Text(preset.name,
                        style: AppTextStyles.bodyLarge),
                    subtitle: Text(
                      AppDateUtils.cycleDaysLabel(preset.cycleDays),
                      style: AppTextStyles.caption
                          .copyWith(color: AppColors.textSecondary),
                    ),
                    activeColor: AppColors.primary,
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 8),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  );
                },
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              decoration: BoxDecoration(
                color: AppColors.surface,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 8,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ElevatedButton(
                    onPressed: _isLoading || _selectedIndices.isEmpty
                        ? null
                        : _start,
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white),
                          )
                        : Text('${_selectedIndices.length}件で開始する'),
                  ),
                  TextButton(
                    onPressed: _skip,
                    child: Text(
                      'あとで追加もできます >',
                      style: AppTextStyles.caption
                          .copyWith(color: AppColors.textSecondary),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
