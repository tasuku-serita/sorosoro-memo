import 'package:hive_flutter/hive_flutter.dart';
import '../models/consumable.dart';

class ConsumableRepository {
  Box<Consumable> get _box => Hive.box<Consumable>('consumables');

  List<Consumable> getAll() => _box.values.toList();

  Consumable? getById(String id) {
    try {
      return _box.values.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> save(Consumable item) async {
    await _box.put(item.id, item);
  }

  Future<void> delete(String id) async {
    await _box.delete(id);
  }

  int get count => _box.length;
}
