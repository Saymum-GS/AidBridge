import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:aidbridge/core/models/activity_log_item.dart';
import 'package:aidbridge/core/models/shelter.dart';
import 'package:aidbridge/features/history/data/history_repository.dart';

class SheltersRepository {
  SheltersRepository(this._historyRepository);

  final HistoryRepository _historyRepository;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  static const String _collectionPath = 'shelters';

  Future<List<Shelter>> getAll() async {
    final snapshot = await _db
        .collection(_collectionPath)
        .orderBy('name')
        .get();

    return snapshot.docs.map((doc) => Shelter.fromJson(doc.data())).toList();
  }

  Stream<List<Shelter>> watchAll() {
    return _db
        .collection(_collectionPath)
        .orderBy('name')
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => Shelter.fromJson(doc.data())).toList(),
        );
  }

  Future<Shelter?> getById(String id) async {
    final doc = await _db.collection(_collectionPath).doc(id).get();
    if (!doc.exists) {
      return null;
    }
    return Shelter.fromJson(doc.data()!);
  }

  Future<void> upsert(
    Shelter shelter, {
    required String actorUserId,
    required String actorName,
    bool log = true,
  }) async {
    final docRef = _db.collection(_collectionPath).doc(shelter.id);
    final doc = await docRef.get();
    final isExisting = doc.exists;

    await docRef.set(shelter.toJson());

    if (log) {
      await _historyRepository.logSimple(
        entityId: shelter.id,
        entityType: 'shelter',
        title: !isExisting ? 'Shelter added' : 'Shelter updated',
        description: !isExisting
            ? '${shelter.name} was added as a local support site.'
            : '${shelter.name} occupancy/status was updated.',
        actorUserId: actorUserId,
        actorName: actorName,
        activityType: ActivityType.shelter,
        locationLabel: shelter.neighborhood,
      );
    }
  }

  Future<void> delete(
    Shelter shelter, {
    required String actorUserId,
    required String actorName,
    bool log = true,
  }) async {
    await _db.collection(_collectionPath).doc(shelter.id).delete();

    if (log) {
      await _historyRepository.logSimple(
        entityId: shelter.id,
        entityType: 'shelter',
        title: 'Shelter removed',
        description: '${shelter.name} was removed from the local demo list.',
        actorUserId: actorUserId,
        actorName: actorName,
        activityType: ActivityType.shelter,
        locationLabel: shelter.neighborhood,
      );
    }
  }
}
