import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:aidbridge/core/models/activity_log_item.dart';
import 'package:aidbridge/core/models/incident.dart';
import 'package:aidbridge/features/history/data/history_repository.dart';

class IncidentsRepository {
  IncidentsRepository(this._historyRepository);

  final HistoryRepository _historyRepository;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  static const String _collectionPath = 'incidents';

  Future<List<Incident>> getAll() async {
    final snapshot = await _db
        .collection(_collectionPath)
        .orderBy('updatedAt', descending: true)
        .get();

    return snapshot.docs.map((doc) => Incident.fromJson(doc.data())).toList();
  }

  Stream<List<Incident>> watchAll() {
    return _db
        .collection(_collectionPath)
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Incident.fromJson(doc.data()))
              .toList(),
        );
  }

  Future<Incident?> getById(String id) async {
    final doc = await _db.collection(_collectionPath).doc(id).get();
    if (!doc.exists) {
      return null;
    }
    return Incident.fromJson(doc.data()!);
  }

  Future<void> upsert(
    Incident incident, {
    required String actorUserId,
    required String actorName,
    bool log = true,
  }) async {
    final docRef = _db.collection(_collectionPath).doc(incident.id);
    final doc = await docRef.get();
    final isExisting = doc.exists;

    await docRef.set(incident.toJson());

    if (log) {
      await _historyRepository.logSimple(
        entityId: incident.id,
        entityType: 'incident',
        title: !isExisting ? 'Incident reported' : 'Incident updated',
        description: !isExisting
            ? '${incident.title} was reported in ${incident.neighborhood}.'
            : '${incident.title} was updated with latest response details.',
        actorUserId: actorUserId,
        actorName: actorName,
        activityType: ActivityType.incident,
        locationLabel: incident.neighborhood,
        importance: incident.priority.name,
      );
    }
  }

  Future<void> delete(
    Incident incident, {
    required String actorUserId,
    required String actorName,
    bool log = true,
  }) async {
    await _db.collection(_collectionPath).doc(incident.id).delete();

    if (log) {
      await _historyRepository.logSimple(
        entityId: incident.id,
        entityType: 'incident',
        title: 'Incident deleted',
        description: '${incident.title} was removed from local records.',
        actorUserId: actorUserId,
        actorName: actorName,
        activityType: ActivityType.incident,
        locationLabel: incident.neighborhood,
        importance: 'medium',
      );
    }
  }
}
