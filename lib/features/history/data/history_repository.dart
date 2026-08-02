import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:aidbridge/core/models/activity_log_item.dart';
import 'package:aidbridge/core/utils/id_generator.dart';

class HistoryRepository {
  HistoryRepository();

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  static const String _collectionPath = 'activity_history';

  Future<List<ActivityLogItem>> getAll({String? actorUserId}) async {
    Query<Map<String, dynamic>> query = _db
        .collection(_collectionPath)
        .orderBy('timestamp', descending: true);

    if (actorUserId != null) {
      query = query.where('actorUserId', isEqualTo: actorUserId);
    }

    final snapshot = await query.get();
    return snapshot.docs
        .map((doc) => ActivityLogItem.fromJson(doc.data()))
        .toList();
  }

  Stream<List<ActivityLogItem>> watchAll({String? actorUserId}) {
    Query<Map<String, dynamic>> query = _db
        .collection(_collectionPath)
        .orderBy('timestamp', descending: true);

    if (actorUserId != null) {
      query = query.where('actorUserId', isEqualTo: actorUserId);
    }

    return query.snapshots().map(
      (snapshot) => snapshot.docs
          .map((doc) => ActivityLogItem.fromJson(doc.data()))
          .toList(),
    );
  }

  Future<List<ActivityLogItem>> getForEntity(String entityId) async {
    final snapshot = await _db
        .collection(_collectionPath)
        .where('entityId', isEqualTo: entityId)
        .orderBy('timestamp', descending: true)
        .get();

    return snapshot.docs
        .map((doc) => ActivityLogItem.fromJson(doc.data()))
        .toList();
  }

  Future<void> log(ActivityLogItem item) async {
    await _db.collection(_collectionPath).doc(item.id).set(item.toJson());
  }

  Future<void> logSimple({
    required String entityId,
    required String entityType,
    required String title,
    required String description,
    required String actorUserId,
    required String actorName,
    required ActivityType activityType,
    required String locationLabel,
    String importance = 'medium',
  }) {
    return log(
      ActivityLogItem(
        id: IdGenerator.generate(prefix: 'log'),
        entityId: entityId,
        entityType: entityType,
        title: title,
        description: description,
        actorUserId: actorUserId,
        actorName: actorName,
        activityType: activityType,
        timestamp: DateTime.now(),
        importance: importance,
        locationLabel: locationLabel,
      ),
    );
  }
}
