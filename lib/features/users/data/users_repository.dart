import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:aidbridge/core/models/activity_log_item.dart';
import 'package:aidbridge/core/models/app_user.dart';
import 'package:aidbridge/features/history/data/history_repository.dart';

class UsersRepository {
  UsersRepository(this._historyRepository);

  final HistoryRepository _historyRepository;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  static const String _collectionPath = 'users';

  Future<List<AppUser>> getAllUsers() async {
    final snapshot = await _db
        .collection(_collectionPath)
        .orderBy('fullName')
        .get();

    return snapshot.docs.map((doc) => AppUser.fromJson(doc.data())).toList();
  }

  Stream<List<AppUser>> watchAllUsers() {
    return _db
        .collection(_collectionPath)
        .orderBy('fullName')
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => AppUser.fromJson(doc.data())).toList(),
        );
  }

  Future<List<AppUser>> getResponders() async {
    final snapshot = await _db
        .collection(_collectionPath)
        .where('role', isEqualTo: 'responder')
        .get();

    final users =
        snapshot.docs.map((doc) => AppUser.fromJson(doc.data())).toList()
          ..sort((a, b) => a.fullName.compareTo(b.fullName));
    return users;
  }

  Future<AppUser?> getById(String id) async {
    final doc = await _db.collection(_collectionPath).doc(id).get();
    if (!doc.exists) {
      return null;
    }
    return AppUser.fromJson(doc.data()!);
  }

  Future<AppUser?> getByEmail(String email) async {
    final snapshot = await _db
        .collection(_collectionPath)
        .where('email', isEqualTo: email.toLowerCase())
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) {
      return null;
    }
    return AppUser.fromJson(snapshot.docs.first.data());
  }

  Future<void> upsertUser(
    AppUser user, {
    required String actorUserId,
    required String actorName,
    bool log = true,
  }) async {
    final docRef = _db.collection(_collectionPath).doc(user.id);
    final doc = await docRef.get();
    final isExisting = doc.exists;

    await docRef.set(user.toJson());

    if (log) {
      await _historyRepository.logSimple(
        entityId: user.id,
        entityType: 'user',
        title: !isExisting ? 'User created' : 'User updated',
        description:
            '${user.fullName} was ${!isExisting ? 'added' : 'updated'} as ${user.role.label}.',
        actorUserId: actorUserId,
        actorName: actorName,
        activityType: ActivityType.user,
        locationLabel: user.neighborhood,
      );
    }
  }

  Future<void> deleteUser(
    String id, {
    required String actorUserId,
    required String actorName,
  }) async {
    final existing = await getById(id);
    await _db.collection(_collectionPath).doc(id).delete();

    if (existing != null) {
      await _historyRepository.logSimple(
        entityId: id,
        entityType: 'user',
        title: 'User removed',
        description: '${existing.fullName} was removed from the local roster.',
        actorUserId: actorUserId,
        actorName: actorName,
        activityType: ActivityType.user,
        locationLabel: existing.neighborhood,
      );
    }
  }
}
