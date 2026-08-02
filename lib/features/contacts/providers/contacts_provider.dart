import 'package:aidbridge/core/models/emergency_contact.dart';
import 'package:aidbridge/features/auth/providers/session_provider.dart';
import 'package:aidbridge/features/contacts/data/contacts_repository.dart';
import 'package:aidbridge/features/history/providers/history_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final contactsRepositoryProvider = Provider<ContactsRepository>((ref) {
  return ContactsRepository(ref.watch(historyRepositoryProvider));
});

class ContactsController extends StreamNotifier<List<EmergencyContact>> {
  @override
  Stream<List<EmergencyContact>> build() {
    final session = ref.watch(sessionProvider);
    if (session == null) {
      return Stream.value([]);
    }
    return ref.watch(contactsRepositoryProvider).watchForUser(session.userId);
  }

  Future<void> saveContact(
    EmergencyContact contact, {
    required String actorUserId,
    required String actorName,
  }) async {
    await ref
        .read(contactsRepositoryProvider)
        .upsert(contact, actorUserId: actorUserId, actorName: actorName);
  }

  Future<void> deleteContact(
    EmergencyContact contact, {
    required String actorUserId,
    required String actorName,
  }) async {
    await ref
        .read(contactsRepositoryProvider)
        .delete(contact, actorUserId: actorUserId, actorName: actorName);
  }
}

final contactsControllerProvider =
    StreamNotifierProvider<ContactsController, List<EmergencyContact>>(
      ContactsController.new,
    );
