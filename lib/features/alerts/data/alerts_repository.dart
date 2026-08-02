import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:aidbridge/core/models/activity_log_item.dart';
import 'package:aidbridge/core/models/alert_item.dart';
import 'package:aidbridge/features/history/data/history_repository.dart';

class AlertsRepository {
  AlertsRepository(this._historyRepository);

  final HistoryRepository _historyRepository;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  static const String _collectionPath = 'alerts';

  Future<List<AlertItem>> getAll() async {
    final snapshot = await _db
        .collection(_collectionPath)
        .orderBy('createdAt', descending: true)
        .get();

    return snapshot.docs.map((doc) => AlertItem.fromJson(doc.data())).toList();
  }

  Stream<List<AlertItem>> watchAll() {
    return _db
        .collection(_collectionPath)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => AlertItem.fromJson(doc.data()))
              .toList(),
        );
  }

  Future<AlertItem?> getById(String id) async {
    final doc = await _db.collection(_collectionPath).doc(id).get();
    if (!doc.exists) {
      return null;
    }
    return AlertItem.fromJson(doc.data()!);
  }

  Future<void> upsert(
    AlertItem alert, {
    required String actorUserId,
    required String actorName,
    bool log = true,
  }) async {
    final docRef = _db.collection(_collectionPath).doc(alert.id);
    final doc = await docRef.get();
    final isExisting = doc.exists;

    await docRef.set(alert.toJson());

    if (log) {
      await _historyRepository.logSimple(
        entityId: alert.id,
        entityType: 'alert',
        title: !isExisting ? 'Alert published' : 'Alert updated',
        description: alert.title,
        actorUserId: actorUserId,
        actorName: actorName,
        activityType: ActivityType.alert,
        locationLabel: alert.areaFocus,
        importance: alert.severity.name,
      );
    }
  }

  Future<void> delete(
    AlertItem alert, {
    required String actorUserId,
    required String actorName,
    bool log = true,
  }) async {
    await _db.collection(_collectionPath).doc(alert.id).delete();

    if (log) {
      await _historyRepository.logSimple(
        entityId: alert.id,
        entityType: 'alert',
        title: 'Alert removed',
        description: '${alert.title} was removed from the in-app feed.',
        actorUserId: actorUserId,
        actorName: actorName,
        activityType: ActivityType.alert,
        locationLabel: alert.areaFocus,
      );
    }
  }
}
