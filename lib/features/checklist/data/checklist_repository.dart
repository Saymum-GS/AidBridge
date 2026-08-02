import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:aidbridge/core/models/activity_log_item.dart';
import 'package:aidbridge/core/models/checklist_item.dart';
import 'package:aidbridge/features/history/data/history_repository.dart';

class ChecklistRepository {
  ChecklistRepository(this._historyRepository);

  final HistoryRepository _historyRepository;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  static const String _collectionPath = 'checklist';

  Future<List<ChecklistItem>> getForUser(String userId) async {
    final snapshot = await _db
        .collection(_collectionPath)
        .where('ownerUserId', isEqualTo: userId)
        .get();

    final items =
        snapshot.docs.map((doc) => ChecklistItem.fromJson(doc.data())).toList()
          ..sort((a, b) => a.title.compareTo(b.title));
    return items;
  }

  Stream<List<ChecklistItem>> watchForUser(String userId) {
    return _db
        .collection(_collectionPath)
        .where('ownerUserId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
          final items =
              snapshot.docs
                  .map((doc) => ChecklistItem.fromJson(doc.data()))
                  .toList()
                ..sort((a, b) => a.title.compareTo(b.title));
          return items;
        });
  }

  Future<void> upsert(
    ChecklistItem item, {
    required String actorUserId,
    required String actorName,
  }) async {
    await _db.collection(_collectionPath).doc(item.id).set(item.toJson());
    await _historyRepository.logSimple(
      entityId: item.id,
      entityType: 'checklist',
      title: 'Checklist updated',
      description:
          '${item.title} is now ${item.isCompleted ? 'completed' : 'pending'}.',
      actorUserId: actorUserId,
      actorName: actorName,
      activityType: ActivityType.checklist,
      locationLabel: item.category,
      importance: 'low',
    );
  }
}
