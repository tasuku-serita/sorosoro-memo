import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/utils/date_utils.dart';
import '../../../data/models/consumable.dart';
import '../../../data/services/purchase_service.dart';
import '../../providers/consumable_provider.dart';
import '../../providers/purchase_provider.dart';

class AddEditScreen extends ConsumerStatefulWidget {
  const AddEditScreen({super.key, this.consumableId});

  final String? consumableId;

  @override
  ConsumerState<AddEditScreen> createState() => _AddEditScreenState();
}

class _AddEditScreenState extends ConsumerState<AddEditScreen> {
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _customDaysController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  static const _cycleOptions = [
    ('3日', 3),
    ('1週間', 7),
    ('2週間', 14),
    ('1ヶ月', 30),
    ('3ヶ月', 90),
    ('6ヶ月', 180),
    ('1年', 365),
    ('カスタム', -1),
  ];

  int? _selectedCycleDays;
  bool _isCustom = false;
  DateTime _lastReplacedAt = DateTime.now();
  Consumable? _existingItem;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    if (widget.consumableId != null) {
      _loadExisting();
    }
  }

  void _loadExisting() {
    final repo = ref.read(consumableRepositoryProvider);
    _existingItem = repo.getById(widget.consumableId!);
    if (_existingItem == null) return;

    _nameController.text = _existingItem!.name;
    if (_existingItem!.priceYen != null) {
      _priceController.text = _existingItem!.priceYen.toString();
    }
    _lastReplacedAt = _existingItem!.lastReplacedAt;

    const knownCycles = [3, 7, 14, 30, 90, 180, 365];
    if (knownCycles.contains(_existingItem!.cycleDays)) {
      _selectedCycleDays = _existingItem!.cycleDays;
    } else {
      _isCustom = true;
      _selectedCycleDays = -1;
      _customDaysController.text = _existingItem!.cycleDays.toString();
    }
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _lastReplacedAt,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      locale: const Locale('ja'),
    );
    if (picked != null) setState(() => _lastReplacedAt = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    int cycleDays;
    if (_isCustom) {
      cycleDays = int.tryParse(_customDaysController.text.trim()) ?? 0;
      if (cycleDays <= 0) {
        _showSnack('周期の日数を正しく入力してください');
        return;
      }
    } else if (_selectedCycleDays == null || _selectedCycleDays! < 0) {
      _showSnack('交換周期を選択してください');
      return;
    } else {
      cycleDays = _selectedCycleDays!;
    }

    // 無料版5件制限チェック(新規追加時のみ)
    if (_existingItem == null) {
      final isPremium =
          ref.read(isPremiumProvider).valueOrNull ?? false;
      final count = ref.read(consumablesProvider.notifier).count;
      if (!isPremium && count >= 5) {
        _showPremiumModal();
        return;
      }
    }

    setState(() => _isSaving = true);
    try {
      final notifier = ref.read(consumablesProvider.notifier);
      final priceYen =
          int.tryParse(_priceController.text.trim());

      if (_existingItem != null) {
        _existingItem!
          ..name = _nameController.text.trim()
          ..cycleDays = cycleDays
          ..priceYen = priceYen
          ..lastReplacedAt = _lastReplacedAt;
        await notifier.update(_existingItem!);
      } else {
        await notifier.add(Consumable(
          id: const Uuid().v4(),
          name: _nameController.text.trim(),
          cycleDays: cycleDays,
          lastReplacedAt: _lastReplacedAt,
          priceYen: priceYen,
          createdAt: DateTime.now(),
        ));
      }

      if (mounted) context.pop();
    } catch (e) {
      _showSnack('保存に失敗しました: $e');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('削除しますか?'),
        content: Text('「${_existingItem!.name}」を削除します。'),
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
          .delete(_existingItem!.id);
      if (mounted) context.go('/');
    }
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  void _showPremiumModal() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('登録件数の上限に達しました',
                style: AppTextStyles.header),
            const SizedBox(height: 12),
            Text(
              '無料版では5件まで登録できます。\nプレミアムにアップグレードすると無制限に登録できます。',
              style: AppTextStyles.body
                  .copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(ctx);
                try {
                  await PurchaseService.instance.buyRemoveAds();
                } catch (e) {
                  if (mounted) _showSnack('購入に失敗しました: $e');
                }
              },
              child: const Text('¥490でプレミアムへ'),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('キャンセル'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _customDaysController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = _existingItem != null;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          isEditing ? '${_existingItem!.name}を編集' : '消耗品を追加',
          style: AppTextStyles.sectionTitle,
        ),
        backgroundColor: AppColors.background,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // 名前
            const Text('名前', style: AppTextStyles.sectionTitle),
            const SizedBox(height: 8),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                  hintText: '例: 歯ブラシ、コンタクトレンズ'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? '名前を入力してください' : null,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 24),

            // 交換周期
            const Text('交換周期', style: AppTextStyles.sectionTitle),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _cycleOptions.map((option) {
                  final (label, days) = option;
                  final isSelected = days == -1
                      ? _isCustom
                      : _selectedCycleDays == days && !_isCustom;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(label),
                      selected: isSelected,
                      selectedColor: AppColors.primary,
                      labelStyle: TextStyle(
                        color: isSelected
                            ? Colors.white
                            : AppColors.textPrimary,
                        fontWeight: FontWeight.w500,
                      ),
                      onSelected: (_) => setState(() {
                        if (days == -1) {
                          _isCustom = true;
                          _selectedCycleDays = -1;
                        } else {
                          _isCustom = false;
                          _selectedCycleDays = days;
                        }
                      }),
                    ),
                  );
                }).toList(),
              ),
            ),
            if (_isCustom) ...[
              const SizedBox(height: 12),
              TextFormField(
                controller: _customDaysController,
                decoration: const InputDecoration(
                  labelText: 'カスタム周期(日数)',
                  suffixText: '日ごと',
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly
                ],
              ),
            ],
            const SizedBox(height: 24),

            // 価格(任意)
            const Text('価格(任意)', style: AppTextStyles.sectionTitle),
            const SizedBox(height: 8),
            TextFormField(
              controller: _priceController,
              decoration: const InputDecoration(
                prefixText: '¥',
                hintText: '例: 200',
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            ),
            const SizedBox(height: 24),

            // 最終交換日
            const Text('最終交換日', style: AppTextStyles.sectionTitle),
            const SizedBox(height: 8),
            InkWell(
              onTap: _selectDate,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today_outlined,
                        size: 18, color: AppColors.textSecondary),
                    const SizedBox(width: 10),
                    Text(
                      AppDateUtils.formatDate(_lastReplacedAt),
                      style: AppTextStyles.bodyLarge,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),

            // 保存ボタン
            ElevatedButton(
              onPressed: _isSaving ? null : _save,
              child: _isSaving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                  : Text(isEditing ? '変更を保存' : '追加する'),
            ),

            // 削除ボタン(編集時のみ)
            if (isEditing) ...[
              const SizedBox(height: 12),
              TextButton(
                onPressed: _delete,
                child: const Text('この消耗品を削除',
                    style: TextStyle(color: AppColors.danger)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
