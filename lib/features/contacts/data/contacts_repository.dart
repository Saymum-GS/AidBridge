import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:aidbridge/core/models/activity_log_item.dart';
import 'package:aidbridge/core/models/emergency_contact.dart';
import 'package:aidbridge/features/history/data/history_repository.dart';

class ContactsRepository {
  ContactsRepository(this._historyRepository);

  final HistoryRepository _historyRepository;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  static const String _collectionPath = 'contacts';

  Future<List<EmergencyContact>> getForUser(String userId) async {
    final snapshot = await _db
        .collection(_collectionPath)
        .where('ownerUserId', isEqualTo: userId)
        .get();

    final items =
        snapshot.docs
            .map((doc) => EmergencyContact.fromJson(doc.data()))
            .toList()
          ..sort((a, b) {
            if (a.isPrimary == b.isPrimary) {
              return a.name.compareTo(b.name);
            }
            return a.isPrimary ? -1 : 1;
          });
    return items;
  }

  Stream<List<EmergencyContact>> watchForUser(String userId) {
    return _db
        .collection(_collectionPath)
        .where('ownerUserId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
          final items =
              snapshot.docs
                  .map((doc) => EmergencyContact.fromJson(doc.data()))
                  .toList()
                ..sort((a, b) {
                  if (a.isPrimary == b.isPrimary) {
                    return a.name.compareTo(b.name);
                  }
                  return a.isPrimary ? -1 : 1;
                });
          return items;
        });
  }

  Future<void> upsert(
    EmergencyContact contact, {
    required String actorUserId,
    required String actorName,
  }) async {
    await _db.collection(_collectionPath).doc(contact.id).set(contact.toJson());
    await _historyRepository.logSimple(
      entityId: contact.id,
      entityType: 'contact',
      title: 'Emergency contact saved',
      description: '${contact.name} was saved under local emergency contacts.',
      actorUserId: actorUserId,
      actorName: actorName,
      activityType: ActivityType.contact,
      locationLabel: 'Dhaka',
      importance: 'low',
    );
  }

  Future<void> delete(
    EmergencyContact contact, {
    required String actorUserId,
    required String actorName,
  }) async {
    await _db.collection(_collectionPath).doc(contact.id).delete();
    await _historyRepository.logSimple(
      entityId: contact.id,
      entityType: 'contact',
      title: 'Emergency contact removed',
      description: '${contact.name} was removed from local contacts.',
      actorUserId: actorUserId,
      actorName: actorName,
      activityType: ActivityType.contact,
      locationLabel: 'Dhaka',
      importance: 'low',
    );
  }
}
