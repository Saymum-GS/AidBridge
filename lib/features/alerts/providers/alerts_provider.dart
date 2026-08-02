import 'package:aidbridge/core/models/alert_item.dart';
import 'package:aidbridge/features/alerts/data/alerts_repository.dart';
import 'package:aidbridge/features/history/providers/history_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final alertsRepositoryProvider = Provider<AlertsRepository>((ref) {
  return AlertsRepository(ref.watch(historyRepositoryProvider));
});

class AlertsController extends StreamNotifier<List<AlertItem>> {
  @override
  Stream<List<AlertItem>> build() {
    return ref.watch(alertsRepositoryProvider).watchAll();
  }

  Future<void> saveAlert(
    AlertItem alert, {
    required String actorUserId,
    required String actorName,
  }) async {
    await ref
        .read(alertsRepositoryProvider)
        .upsert(alert, actorUserId: actorUserId, actorName: actorName);
  }

  Future<void> deleteAlert(
    AlertItem alert, {
    required String actorUserId,
    required String actorName,
  }) async {
    await ref
        .read(alertsRepositoryProvider)
        .delete(alert, actorUserId: actorUserId, actorName: actorName);
  }
}

final alertsControllerProvider =
    StreamNotifierProvider<AlertsController, List<AlertItem>>(
      AlertsController.new,
    );
