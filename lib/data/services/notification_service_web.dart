import '../models/consumable.dart';

class NotificationService {
  NotificationService._();
  static final instance = NotificationService._();

  Future<void> initialize() async {}
  Future<bool> requestPermission() async => false;
  Future<void> scheduleForConsumable(Consumable item) async {}
  Future<void> cancelForConsumable(String consumableId) async {}
  Future<void> rescheduleAll(List<Consumable> items) async {}
}
