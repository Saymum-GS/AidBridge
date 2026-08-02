import 'package:aidbridge/core/models/activity_log_item.dart';
import 'package:aidbridge/features/history/data/history_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final historyRepositoryProvider = Provider<HistoryRepository>((ref) {
  return HistoryRepository();
});

final historyFeedProvider = StreamProvider<List<ActivityLogItem>>((ref) {
  final repository = ref.watch(historyRepositoryProvider);
  return repository.watchAll();
});

final entityHistoryProvider =
    FutureProvider.family<List<ActivityLogItem>, String>((ref, entityId) {
      final repository = ref.watch(historyRepositoryProvider);
      return repository.getForEntity(entityId);
    });
