// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'emergency_contact.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$EmergencyContactImpl _$$EmergencyContactImplFromJson(
  Map<String, dynamic> json,
) => _$EmergencyContactImpl(
  id: json['id'] as String,
  ownerUserId: json['ownerUserId'] as String,
  name: json['name'] as String,
  relation: json['relation'] as String,
  phoneNumber: json['phoneNumber'] as String,
  notes: json['notes'] as String,
  isPrimary: json['isPrimary'] as bool,
  isSystemDefault: json['isSystemDefault'] as bool,
  createdAt: DateTime.parse(json['createdAt'] as String),
);

Map<String, dynamic> _$$EmergencyContactImplToJson(
  _$EmergencyContactImpl instance,
) => <String, dynamic>{
  'id': instance.id,
  'ownerUserId': instance.ownerUserId,
  'name': instance.name,
  'relation': instance.relation,
  'phoneNumber': instance.phoneNumber,
  'notes': instance.notes,
  'isPrimary': instance.isPrimary,
  'isSystemDefault': instance.isSystemDefault,
  'createdAt': instance.createdAt.toIso8601String(),
};
