// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'incident.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$IncidentImpl _$$IncidentImplFromJson(Map<String, dynamic> json) =>
    _$IncidentImpl(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      location: json['location'] as String,
      neighborhood: json['neighborhood'] as String,
      category: $enumDecode(_$IncidentCategoryEnumMap, json['category']),
      status: $enumDecode(_$IncidentStatusEnumMap, json['status']),
      priority: $enumDecode(_$IncidentPriorityEnumMap, json['priority']),
      reportedByUserId: json['reportedByUserId'] as String,
      assignedResponderId: json['assignedResponderId'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      affectedPeople: (json['affectedPeople'] as num).toInt(),
      contactPhone: json['contactPhone'] as String,
      isSosLinked: json['isSosLinked'] as bool,
      tags: (json['tags'] as List<dynamic>).map((e) => e as String).toList(),
    );

Map<String, dynamic> _$$IncidentImplToJson(_$IncidentImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'description': instance.description,
      'location': instance.location,
      'neighborhood': instance.neighborhood,
      'category': _$IncidentCategoryEnumMap[instance.category]!,
      'status': _$IncidentStatusEnumMap[instance.status]!,
      'priority': _$IncidentPriorityEnumMap[instance.priority]!,
      'reportedByUserId': instance.reportedByUserId,
      'assignedResponderId': instance.assignedResponderId,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
      'affectedPeople': instance.affectedPeople,
      'contactPhone': instance.contactPhone,
      'isSosLinked': instance.isSosLinked,
      'tags': instance.tags,
    };

const _$IncidentCategoryEnumMap = {
  IncidentCategory.flood: 'flood',
  IncidentCategory.fire: 'fire',
  IncidentCategory.earthquake: 'earthquake',
  IncidentCategory.storm: 'storm',
  IncidentCategory.landslide: 'landslide',
  IncidentCategory.medical: 'medical',
  IncidentCategory.infrastructure: 'infrastructure',
  IncidentCategory.other: 'other',
};

const _$IncidentStatusEnumMap = {
  IncidentStatus.reported: 'reported',
  IncidentStatus.verified: 'verified',
  IncidentStatus.dispatched: 'dispatched',
  IncidentStatus.inProgress: 'inProgress',
  IncidentStatus.resolved: 'resolved',
  IncidentStatus.closed: 'closed',
};

const _$IncidentPriorityEnumMap = {
  IncidentPriority.low: 'low',
  IncidentPriority.medium: 'medium',
  IncidentPriority.high: 'high',
  IncidentPriority.critical: 'critical',
};
