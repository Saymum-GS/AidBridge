import 'package:freezed_annotation/freezed_annotation.dart';

part 'responder_assignment.freezed.dart';
part 'responder_assignment.g.dart';

enum AssignmentStatus {
  assigned,
  acknowledged,
  enRoute,
  onSite,
  completed,
  cancelled,
}

extension AssignmentStatusX on AssignmentStatus {
  String get label => switch (this) {
    AssignmentStatus.assigned => 'Assigned',
    AssignmentStatus.acknowledged => 'Acknowledged',
    AssignmentStatus.enRoute => 'En route',
    AssignmentStatus.onSite => 'On site',
    AssignmentStatus.completed => 'Completed',
    AssignmentStatus.cancelled => 'Cancelled',
  };
}

@freezed
class ResponderAssignment with _$ResponderAssignment {
  const factory ResponderAssignment({
    required String id,
    required String incidentId,
    required String responderUserId,
    required String coordinatorUserId,
    required AssignmentStatus status,
    required String note,
    required DateTime assignedAt,
    required DateTime updatedAt,
  }) = _ResponderAssignment;

  factory ResponderAssignment.fromJson(Map<String, dynamic> json) =>
      _$ResponderAssignmentFromJson(json);

  factory ResponderAssignment.fromMap(Map<dynamic, dynamic> map) =>
      ResponderAssignment.fromJson(Map<String, dynamic>.from(map));

  const ResponderAssignment._();

  Map<String, dynamic> toMap() => toJson();
}
