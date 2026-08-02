// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'session_data.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$SessionDataImpl _$$SessionDataImplFromJson(Map<String, dynamic> json) =>
    _$SessionDataImpl(
      userId: json['userId'] as String,
      email: json['email'] as String,
      userName: json['userName'] as String,
      role: json['role'] as String,
      loginTime: DateTime.parse(json['loginTime'] as String),
    );

Map<String, dynamic> _$$SessionDataImplToJson(_$SessionDataImpl instance) =>
    <String, dynamic>{
      'userId': instance.userId,
      'email': instance.email,
      'userName': instance.userName,
      'role': instance.role,
      'loginTime': instance.loginTime.toIso8601String(),
    };
