// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'alert_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$AlertItemImpl _$$AlertItemImplFromJson(Map<String, dynamic> json) =>
    _$AlertItemImpl(
      id: json['id'] as String,
      title: json['title'] as String,
      message: json['message'] as String,
      severity: $enumDecode(_$AlertSeverityEnumMap, json['severity']),
      audience: $enumDecode(_$AlertAudienceEnumMap, json['audience']),
      areaFocus: json['areaFocus'] as String,
      createdByUserId: json['createdByUserId'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      isActive: json['isActive'] as bool,
      isDemoData: json['isDemoData'] as bool,
    );

Map<String, dynamic> _$$AlertItemImplToJson(_$AlertItemImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'message': instance.message,
      'severity': _$AlertSeverityEnumMap[instance.severity]!,
      'audience': _$AlertAudienceEnumMap[instance.audience]!,
      'areaFocus': instance.areaFocus,
      'createdByUserId': instance.createdByUserId,
      'createdAt': instance.createdAt.toIso8601String(),
      'isActive': instance.isActive,
      'isDemoData': instance.isDemoData,
    };

const _$AlertSeverityEnumMap = {
  AlertSeverity.info: 'info',
  AlertSeverity.watch: 'watch',
  AlertSeverity.warning: 'warning',
  AlertSeverity.critical: 'critical',
};

const _$AlertAudienceEnumMap = {
  AlertAudience.all: 'all',
  AlertAudience.citizens: 'citizens',
  AlertAudience.responders: 'responders',
  AlertAudience.coordinators: 'coordinators',
};
