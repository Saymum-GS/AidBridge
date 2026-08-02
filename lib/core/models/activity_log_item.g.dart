// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'activity_log_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ActivityLogItemImpl _$$ActivityLogItemImplFromJson(
  Map<String, dynamic> json,
) => _$ActivityLogItemImpl(
  id: json['id'] as String,
  entityId: json['entityId'] as String,
  entityType: json['entityType'] as String,
  title: json['title'] as String,
  description: json['description'] as String,
  actorUserId: json['actorUserId'] as String,
  actorName: json['actorName'] as String,
  activityType: $enumDecode(_$ActivityTypeEnumMap, json['activityType']),
  timestamp: DateTime.parse(json['timestamp'] as String),
  importance: json['importance'] as String,
  locationLabel: json['locationLabel'] as String,
);

Map<String, dynamic> _$$ActivityLogItemImplToJson(
  _$ActivityLogItemImpl instance,
) => <String, dynamic>{
  'id': instance.id,
  'entityId': instance.entityId,
  'entityType': instance.entityType,
  'title': instance.title,
  'description': instance.description,
  'actorUserId': instance.actorUserId,
  'actorName': instance.actorName,
  'activityType': _$ActivityTypeEnumMap[instance.activityType]!,
  'timestamp': instance.timestamp.toIso8601String(),
  'importance': instance.importance,
  'locationLabel': instance.locationLabel,
};

const _$ActivityTypeEnumMap = {
  ActivityType.login: 'login',
  ActivityType.logout: 'logout',
  ActivityType.incident: 'incident',
  ActivityType.shelter: 'shelter',
  ActivityType.alert: 'alert',
  ActivityType.assignment: 'assignment',
  ActivityType.sos: 'sos',
  ActivityType.contact: 'contact',
  ActivityType.checklist: 'checklist',
  ActivityType.user: 'user',
  ActivityType.system: 'system',
};
