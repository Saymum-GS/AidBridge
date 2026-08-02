// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_user.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$AppUserImpl _$$AppUserImplFromJson(Map<String, dynamic> json) =>
    _$AppUserImpl(
      id: json['id'] as String,
      fullName: json['fullName'] as String,
      email: json['email'] as String,
      passwordHash: json['passwordHash'] as String,
      phoneNumber: json['phoneNumber'] as String,
      role: $enumDecode(_$UserRoleEnumMap, json['role']),
      responderStatus:
          $enumDecodeNullable(
            _$ResponderStatusEnumMap,
            json['responderStatus'],
          ) ??
          ResponderStatus.offline,
      neighborhood: json['neighborhood'] as String? ?? '',
      notes: json['notes'] as String? ?? '',
      isActive: json['isActive'] as bool? ?? true,
      isDemoAccount: json['isDemoAccount'] as bool? ?? false,
      createdAt: DateTime.parse(json['createdAt'] as String),
      lastSeenAt: DateTime.parse(json['lastSeenAt'] as String),
    );

Map<String, dynamic> _$$AppUserImplToJson(_$AppUserImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'fullName': instance.fullName,
      'email': instance.email,
      'passwordHash': instance.passwordHash,
      'phoneNumber': instance.phoneNumber,
      'role': _$UserRoleEnumMap[instance.role]!,
      'responderStatus': _$ResponderStatusEnumMap[instance.responderStatus]!,
      'neighborhood': instance.neighborhood,
      'notes': instance.notes,
      'isActive': instance.isActive,
      'isDemoAccount': instance.isDemoAccount,
      'createdAt': instance.createdAt.toIso8601String(),
      'lastSeenAt': instance.lastSeenAt.toIso8601String(),
    };

const _$UserRoleEnumMap = {
  UserRole.admin: 'admin',
  UserRole.coordinator: 'coordinator',
  UserRole.responder: 'responder',
  UserRole.citizen: 'citizen',
};

const _$ResponderStatusEnumMap = {
  ResponderStatus.available: 'available',
  ResponderStatus.busy: 'busy',
  ResponderStatus.enRoute: 'enRoute',
  ResponderStatus.offline: 'offline',
};
