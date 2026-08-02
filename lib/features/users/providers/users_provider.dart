import 'package:aidbridge/core/models/app_user.dart';
import 'package:aidbridge/features/history/providers/history_provider.dart';
import 'package:aidbridge/features/users/data/users_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final usersRepositoryProvider = Provider<UsersRepository>((ref) {
  return UsersRepository(ref.watch(historyRepositoryProvider));
});

class UsersController extends StreamNotifier<List<AppUser>> {
  @override
  Stream<List<AppUser>> build() {
    return ref.watch(usersRepositoryProvider).watchAllUsers();
  }

  Future<void> saveUser(
    AppUser user, {
    required String actorUserId,
    required String actorName,
  }) async {
    await ref
        .read(usersRepositoryProvider)
        .upsertUser(user, actorUserId: actorUserId, actorName: actorName);
  }

  Future<void> deleteUser(
    String id, {
    required String actorUserId,
    required String actorName,
  }) async {
    await ref
        .read(usersRepositoryProvider)
        .deleteUser(id, actorUserId: actorUserId, actorName: actorName);
  }
}

final usersControllerProvider =
    StreamNotifierProvider<UsersController, List<AppUser>>(UsersController.new);
