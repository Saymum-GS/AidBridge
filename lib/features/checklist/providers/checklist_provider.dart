import 'package:aidbridge/core/models/checklist_item.dart';
import 'package:aidbridge/features/auth/providers/session_provider.dart';
import 'package:aidbridge/features/checklist/data/checklist_repository.dart';
import 'package:aidbridge/features/history/providers/history_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final checklistRepositoryProvider = Provider<ChecklistRepository>((ref) {
  return ChecklistRepository(ref.watch(historyRepositoryProvider));
});

class ChecklistController extends StreamNotifier<List<ChecklistItem>> {
  @override
  Stream<List<ChecklistItem>> build() {
    final session = ref.watch(sessionProvider);
    if (session == null) {
      return Stream.value([]);
    }
    return ref.watch(checklistRepositoryProvider).watchForUser(session.userId);
  }

  Future<void> toggleItem(
    ChecklistItem item, {
    required String actorUserId,
    required String actorName,
  }) async {
    await ref
        .read(checklistRepositoryProvider)
        .upsert(
          item.copyWith(
            isCompleted: !item.isCompleted,
            updatedAt: DateTime.now(),
          ),
          actorUserId: actorUserId,
          actorName: actorName,
        );
  }
}

final checklistControllerProvider =
    StreamNotifierProvider<ChecklistController, List<ChecklistItem>>(
      ChecklistController.new,
    );
