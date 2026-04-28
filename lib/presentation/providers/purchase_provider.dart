import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/services/purchase_service.dart';

final isPremiumProvider = StreamProvider<bool>(
  (_) => PurchaseService.instance.isPremiumStream,
);
