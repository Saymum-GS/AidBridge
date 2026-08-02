import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:aidbridge/core/models/activity_log_item.dart';
import 'package:aidbridge/core/models/app_user.dart';
import 'package:aidbridge/core/models/incident.dart';
import 'package:aidbridge/core/models/responder_assignment.dart';
import 'package:aidbridge/features/history/data/history_repository.dart';
import 'package:aidbridge/features/incidents/data/incidents_repository.dart';
import 'package:aidbridge/features/users/data/users_repository.dart';

class RespondersRepository {
  RespondersRepository(
    this._usersRepository,
    this._incidentsRepository,
    this._historyRepository,
  );

  final UsersRepository _usersRepository;
  final IncidentsRepository _incidentsRepository;
  final HistoryRepository _historyRepository;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  static const String _collectionPath = 'assignments';

  Future<List<AppUser>> getResponders() async =>
      _usersRepository.getResponders();

  Stream<List<AppUser>> watchResponders() =>
      _usersRepository.watchAllUsers().map(
        (users) => users
            .where(
              (user) =>
                  user.role == UserRole.responder ||
                  user.role == UserRole.coordinator,
            )
            .toList(),
      );

  Future<List<ResponderAssignment>> getAssignments({
    String? responderId,
    String? incidentId,
  }) async {
    Query query = _db.collection(_collectionPath);
    if (responderId != null) {
      query = query.where('responderUserId', isEqualTo: responderId);
    }
    if (incidentId != null) {
      query = query.where('incidentId', isEqualTo: incidentId);
    }
    final snapshot = await query.orderBy('updatedAt', descending: true).get();
    return snapshot.docs
        .map(
          (doc) =>
              ResponderAssignment.fromJson(doc.data() as Map<String, dynamic>),
        )
        .toList();
  }

  Stream<List<ResponderAssignment>> watchAssignments({
    String? responderId,
    String? incidentId,
  }) {
    Query query = _db.collection(_collectionPath);
    if (responderId != null) {
      query = query.where('responderUserId', isEqualTo: responderId);
    }
    if (incidentId != null) {
      query = query.where('incidentId', isEqualTo: incidentId);
    }
    return query
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (doc) => ResponderAssignment.fromJson(
                  doc.data() as Map<String, dynamic>,
                ),
              )
              .toList(),
        );
  }

  Future<void> assignIncident({
    required ResponderAssignment assignment,
    required String actorName,
  }) async {
    await _db
        .collection(_collectionPath)
        .doc(assignment.id)
        .set(assignment.toJson());

    final incident = await _incidentsRepository.getById(assignment.incidentId);
    if (incident != null) {
      await _incidentsRepository.upsert(
        incident.copyWith(
          assignedResponderId: assignment.responderUserId,
          status: incident.status == IncidentStatus.reported
              ? IncidentStatus.dispatched
              : incident.status,
          updatedAt: DateTime.now(),
        ),
        actorUserId: assignment.coordinatorUserId,
        actorName: actorName,
      );
    }
    final responder = await _usersRepository.getById(
      assignment.responderUserId,
    );
    if (responder != null) {
      await updateResponderStatus(
        responder.id,
        status: ResponderStatus.enRoute,
        actorUserId: assignment.coordinatorUserId,
        actorName: actorName,
      );
    }
    await _historyRepository.logSimple(
      entityId: assignment.id,
      entityType: 'assignment',
      title: 'Responder assigned',
      description:
          'A responder was linked to incident ${assignment.incidentId}.',
      actorUserId: assignment.coordinatorUserId,
      actorName: actorName,
      activityType: ActivityType.assignment,
      locationLabel: responder?.neighborhood ?? 'Dhaka',
      importance: assignment.status.name,
    );
  }

  Future<void> updateResponderStatus(
    String responderId, {
    required ResponderStatus status,
    required String actorUserId,
    required String actorName,
  }) async {
    final responder = await _usersRepository.getById(responderId);
    if (responder == null) {
      return;
    }
    await _usersRepository.upsertUser(
      responder.copyWith(responderStatus: status, lastSeenAt: DateTime.now()),
      actorUserId: actorUserId,
      actorName: actorName,
      log: false,
    );
    await _historyRepository.logSimple(
      entityId: responder.id,
      entityType: 'responder',
      title: 'Responder status updated',
      description:
          '${responder.fullName} is now ${status.label.toLowerCase()}.',
      actorUserId: actorUserId,
      actorName: actorName,
      activityType: ActivityType.assignment,
      locationLabel: responder.neighborhood,
      importance: 'low',
    );
  }

  Future<void> updateAssignmentStatus(
    ResponderAssignment assignment, {
    required String actorUserId,
    required String actorName,
  }) async {
    await _db
        .collection(_collectionPath)
        .doc(assignment.id)
        .set(assignment.toJson());
    await _historyRepository.logSimple(
      entityId: assignment.id,
      entityType: 'assignment',
      title: 'Assignment progress updated',
      description:
          'Assignment moved to ${assignment.status.label.toLowerCase()}.',
      actorUserId: actorUserId,
      actorName: actorName,
      activityType: ActivityType.assignment,
      locationLabel: 'Dhaka',
      importance: 'medium',
    );
  }
}
