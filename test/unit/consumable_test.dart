import 'package:flutter_test/flutter_test.dart';
import 'package:sorosoro_memo/data/models/consumable.dart';

Consumable _make({
  required int cycleDays,
  required DateTime lastReplacedAt,
}) =>
    Consumable(
      id: 'test-id',
      name: 'テスト',
      cycleDays: cycleDays,
      lastReplacedAt: lastReplacedAt,
      createdAt: DateTime(2024, 1, 1),
    );

void main() {
  group('Consumable.nextReplacementDate', () {
    test('lastReplacedAt + cycleDays になること', () {
      final item = _make(
        cycleDays: 30,
        lastReplacedAt: DateTime(2024, 1, 1),
      );
      expect(item.nextReplacementDate, DateTime(2024, 1, 31));
    });

    test('cycleDays=14 のとき2週間後', () {
      final item = _make(
        cycleDays: 14,
        lastReplacedAt: DateTime(2024, 3, 1),
      );
      expect(item.nextReplacementDate, DateTime(2024, 3, 15));
    });
  });

  group('Consumable.daysOverdue', () {
    test('期限切れの場合は正の値', () {
      final item = _make(
        cycleDays: 30,
        // 過去に設定して期限切れ状態を確認
        lastReplacedAt: DateTime.now().subtract(const Duration(days: 60)),
      );
      expect(item.daysOverdue, greaterThan(0));
    });

    test('まだ期限前の場合は負の値', () {
      final item = _make(
        cycleDays: 30,
        lastReplacedAt: DateTime.now().subtract(const Duration(days: 10)),
      );
      expect(item.daysOverdue, lessThan(0));
    });

    test('今日が交換日の場合は0', () {
      final item = _make(
        cycleDays: 30,
        lastReplacedAt: DateTime.now().subtract(const Duration(days: 30)),
      );
      expect(item.daysOverdue, 0);
    });
  });

  group('Consumable.status', () {
    test('期限超過でoverdueになること', () {
      final item = _make(
        cycleDays: 7,
        lastReplacedAt: DateTime.now().subtract(const Duration(days: 10)),
      );
      expect(item.status, ConsumableStatus.overdue);
    });

    test('3日以内はsoonになること', () {
      final item = _make(
        cycleDays: 7,
        lastReplacedAt: DateTime.now().subtract(const Duration(days: 5)),
      );
      // nextReplacementDate = now+2日 → daysOverdue = -2
      expect(item.status, ConsumableStatus.soon);
    });

    test('余裕があるときnormalになること', () {
      final item = _make(
        cycleDays: 30,
        lastReplacedAt: DateTime.now().subtract(const Duration(days: 5)),
      );
      // nextReplacementDate = now+25日 → normal
      expect(item.status, ConsumableStatus.normal);
    });

    test('今日が交換日はoverdueになること', () {
      final item = _make(
        cycleDays: 30,
        lastReplacedAt: DateTime.now().subtract(const Duration(days: 30)),
      );
      expect(item.status, ConsumableStatus.overdue);
    });
  });

  group('replacementCount', () {
    test('デフォルトは0', () {
      final item = _make(
        cycleDays: 30,
        lastReplacedAt: DateTime.now(),
      );
      expect(item.replacementCount, 0);
    });
  });
}
