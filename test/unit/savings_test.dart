import 'package:flutter_test/flutter_test.dart';
import 'package:sorosoro_memo/data/models/consumable.dart';

// 節約金額の計算ロジック(SavingsCardと同一)
int calcMonthlySavings(List<Consumable> items) {
  final now = DateTime.now();
  final firstOfMonth = DateTime(now.year, now.month, 1);
  int total = 0;
  for (final c in items) {
    if (c.priceYen != null && c.lastReplacedAt.isAfter(firstOfMonth)) {
      total += c.priceYen!;
    }
  }
  return total;
}

Consumable _make({
  required DateTime lastReplacedAt,
  int? priceYen,
}) =>
    Consumable(
      id: 'id-${lastReplacedAt.toIso8601String()}',
      name: 'テスト',
      cycleDays: 30,
      lastReplacedAt: lastReplacedAt,
      priceYen: priceYen,
      createdAt: DateTime(2024, 1, 1),
    );

void main() {
  group('節約金額計算', () {
    test('今月交換した消耗品の合計が返ること', () {
      final now = DateTime.now();
      final items = [
        _make(lastReplacedAt: now, priceYen: 200),
        _make(lastReplacedAt: now, priceYen: 1500),
      ];
      expect(calcMonthlySavings(items), 1700);
    });

    test('先月以前の交換は含まれないこと', () {
      final now = DateTime.now();
      final lastMonth =
          DateTime(now.year, now.month - 1, 15);
      final items = [
        _make(lastReplacedAt: now, priceYen: 500),
        _make(lastReplacedAt: lastMonth, priceYen: 999),
      ];
      expect(calcMonthlySavings(items), 500);
    });

    test('priceYen未設定のアイテムは除外されること', () {
      final now = DateTime.now();
      final items = [
        _make(lastReplacedAt: now, priceYen: 300),
        _make(lastReplacedAt: now, priceYen: null),
      ];
      expect(calcMonthlySavings(items), 300);
    });

    test('アイテムがない場合は0', () {
      expect(calcMonthlySavings([]), 0);
    });

    test('今月交換したものが0円のとき0', () {
      final items = [
        _make(
            lastReplacedAt: DateTime.now().subtract(const Duration(days: 60)),
            priceYen: 500),
      ];
      expect(calcMonthlySavings(items), 0);
    });
  });
}
