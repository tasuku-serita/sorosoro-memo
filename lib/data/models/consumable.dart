import 'package:hive/hive.dart';

part 'consumable.g.dart';

@HiveType(typeId: 0)
class Consumable extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  int cycleDays;

  @HiveField(3)
  DateTime lastReplacedAt;

  @HiveField(4)
  int? priceYen;

  @HiveField(5)
  int replacementCount;

  @HiveField(6)
  String iconKey;

  @HiveField(7)
  DateTime createdAt;

  Consumable({
    required this.id,
    required this.name,
    required this.cycleDays,
    required this.lastReplacedAt,
    this.priceYen,
    this.replacementCount = 0,
    this.iconKey = 'default',
    required this.createdAt,
  });

  DateTime get nextReplacementDate =>
      lastReplacedAt.add(Duration(days: cycleDays));

  int get daysOverdue =>
      DateTime.now().difference(nextReplacementDate).inDays;

  ConsumableStatus get status {
    final days = daysOverdue;
    if (days >= 0) return ConsumableStatus.overdue;
    if (days >= -3) return ConsumableStatus.soon;
    return ConsumableStatus.normal;
  }
}

enum ConsumableStatus { normal, soon, overdue }
