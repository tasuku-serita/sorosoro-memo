import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:timezone/data/latest.dart' as tz;

import 'app.dart';
import 'data/models/consumable.dart';
import 'data/services/notification_service.dart';
import 'data/services/ad_service.dart';
import 'data/services/purchase_service.dart';
import 'data/repositories/consumable_repository.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Hive (Web は IndexedDB を使用)
  await Hive.initFlutter();
  Hive.registerAdapter(ConsumableAdapter());
  await Hive.openBox<Consumable>('consumables');

  // タイムゾーン
  tz.initializeTimeZones();

  // プラットフォーム固有サービス(Webではスタブが呼ばれる)
  await NotificationService.instance.initialize();
  await AdService.instance.initialize();
  await PurchaseService.instance.initialize();

  // 起動時に通知再スケジュール(モバイルのみ意味あり)
  if (!kIsWeb) {
    final items = ConsumableRepository().getAll();
    await NotificationService.instance.rescheduleAll(items);
  }

  runApp(const ProviderScope(child: SorosoroApp()));
}
