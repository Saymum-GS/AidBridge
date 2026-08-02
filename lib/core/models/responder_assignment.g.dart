// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'responder_assignment.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ResponderAssignmentImpl _$$ResponderAssignmentImplFromJson(
  Map<String, dynamic> json,
) => _$ResponderAssignmentImpl(
  id: json['id'] as String,
  incidentId: json['incidentId'] as String,
  responderUserId: json['responderUserId'] as String,
  coordinatorUserId: json['coordinatorUserId'] as String,
  status: $enumDecode(_$AssignmentStatusEnumMap, json['status']),
  note: json['note'] as String,
  assignedAt: DateTime.parse(json['assignedAt'] as String),
  updatedAt: DateTime.parse(json['updatedAt'] as String),
);

Map<String, dynamic> _$$ResponderAssignmentImplToJson(
  _$ResponderAssignmentImpl instance,
) => <String, dynamic>{
  'id': instance.id,
  'incidentId': instance.incidentId,
  'responderUserId': instance.responderUserId,
  'coordinatorUserId': instance.coordinatorUserId,
  'status': _$AssignmentStatusEnumMap[instance.status]!,
  'note': instance.note,
  'assignedAt': instance.assignedAt.toIso8601String(),
  'updatedAt': instance.updatedAt.toIso8601String(),
};

const _$AssignmentStatusEnumMap = {
  AssignmentStatus.assigned: 'assigned',
  AssignmentStatus.acknowledged: 'acknowledged',
  AssignmentStatus.enRoute: 'enRoute',
  AssignmentStatus.onSite: 'onSite',
  AssignmentStatus.completed: 'completed',
  AssignmentStatus.cancelled: 'cancelled',
};
