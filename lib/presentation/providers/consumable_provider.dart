import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../data/models/consumable.dart';
import '../../data/repositories/consumable_repository.dart';
import '../../data/services/notification_service.dart';

final consumableRepositoryProvider = Provider<ConsumableRepository>(
  (_) => ConsumableRepository(),
);

final consumablesProvider =
    StateNotifierProvider<ConsumableNotifier, List<Consumable>>(
  (ref) => ConsumableNotifier(ref.read(consumableRepositoryProvider)),
);

class ConsumableNotifier extends StateNotifier<List<Consumable>> {
  ConsumableNotifier(this._repo) : super([]) {
    _load();
  }

  final ConsumableRepository _repo;
  final _uuid = const Uuid();

  void _load() {
    final items = _repo.getAll();
    items.sort(
        (a, b) => a.nextReplacementDate.compareTo(b.nextReplacementDate));
    state = items;
  }

  Future<void> add(Consumable item) async {
    await _repo.save(item);
    await NotificationService.instance.scheduleForConsumable(item);
    _load();
  }

  Future<void> update(Consumable item) async {
    await _repo.save(item);
    await NotificationService.instance.scheduleForConsumable(item);
    _load();
  }

  Future<void> delete(String id) async {
    await NotificationService.instance.cancelForConsumable(id);
    await _repo.delete(id);
    _load();
  }

  Future<void> markReplaced(String id) async {
    final item = _repo.getById(id);
    if (item == null) return;
    item.lastReplacedAt = DateTime.now();
    item.replacementCount += 1;
    await _repo.save(item);
    await NotificationService.instance.scheduleForConsumable(item);
    _load();
  }

  String generateId() => _uuid.v4();

  int get count => state.length;
}
