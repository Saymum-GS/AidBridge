import 'package:aidbridge/core/models/app_user.dart';
import 'package:aidbridge/core/models/responder_assignment.dart';
import 'package:aidbridge/features/history/providers/history_provider.dart';
import 'package:aidbridge/features/incidents/providers/incidents_provider.dart';
import 'package:aidbridge/features/responders/data/responders_repository.dart';
import 'package:aidbridge/features/users/providers/users_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final respondersRepositoryProvider = Provider<RespondersRepository>((ref) {
  return RespondersRepository(
    ref.watch(usersRepositoryProvider),
    ref.watch(incidentsRepositoryProvider),
    ref.watch(historyRepositoryProvider),
  );
});

class RespondersController extends StreamNotifier<List<AppUser>> {
  @override
  Stream<List<AppUser>> build() {
    return ref.watch(respondersRepositoryProvider).watchResponders();
  }

  Future<void> updateStatus(
    String responderId, {
    required ResponderStatus status,
    required String actorUserId,
    required String actorName,
  }) async {
    await ref
        .read(respondersRepositoryProvider)
        .updateResponderStatus(
          responderId,
          status: status,
          actorUserId: actorUserId,
          actorName: actorName,
        );
  }

  Future<void> assignIncident({
    required ResponderAssignment assignment,
    required String actorName,
  }) async {
    await ref
        .read(respondersRepositoryProvider)
        .assignIncident(assignment: assignment, actorName: actorName);
  }

  Future<void> updateAssignmentStatus(
    ResponderAssignment assignment, {
    required String actorUserId,
    required String actorName,
  }) async {
    await ref
        .read(respondersRepositoryProvider)
        .updateAssignmentStatus(
          assignment,
          actorUserId: actorUserId,
          actorName: actorName,
        );
  }
}

final respondersControllerProvider =
    StreamNotifierProvider<RespondersController, List<AppUser>>(
      RespondersController.new,
    );

final assignmentsProvider = StreamProvider<List<ResponderAssignment>>((ref) {
  return ref.watch(respondersRepositoryProvider).watchAssignments();
});

final responderAssignmentsProvider =
    StreamProvider.family<List<ResponderAssignment>, String>((
      ref,
      responderId,
    ) {
      return ref
          .watch(respondersRepositoryProvider)
          .watchAssignments(responderId: responderId);
    });
