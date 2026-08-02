// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shelter.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ShelterImpl _$$ShelterImplFromJson(Map<String, dynamic> json) =>
    _$ShelterImpl(
      id: json['id'] as String,
      name: json['name'] as String,
      address: json['address'] as String,
      neighborhood: json['neighborhood'] as String,
      contactPerson: json['contactPerson'] as String,
      phoneNumber: json['phoneNumber'] as String,
      capacity: (json['capacity'] as num).toInt(),
      occupancy: (json['occupancy'] as num).toInt(),
      status: $enumDecode(_$ShelterStatusEnumMap, json['status']),
      notes: json['notes'] as String,
      isDemoData: json['isDemoData'] as bool,
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$$ShelterImplToJson(_$ShelterImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'address': instance.address,
      'neighborhood': instance.neighborhood,
      'contactPerson': instance.contactPerson,
      'phoneNumber': instance.phoneNumber,
      'capacity': instance.capacity,
      'occupancy': instance.occupancy,
      'status': _$ShelterStatusEnumMap[instance.status]!,
      'notes': instance.notes,
      'isDemoData': instance.isDemoData,
      'updatedAt': instance.updatedAt.toIso8601String(),
    };

const _$ShelterStatusEnumMap = {
  ShelterStatus.open: 'open',
  ShelterStatus.full: 'full',
  ShelterStatus.closed: 'closed',
  ShelterStatus.maintenance: 'maintenance',
};
