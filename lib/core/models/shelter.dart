import 'package:freezed_annotation/freezed_annotation.dart';

part 'shelter.freezed.dart';
part 'shelter.g.dart';

enum ShelterStatus { open, full, closed, maintenance }

extension ShelterStatusX on ShelterStatus {
  String get label => switch (this) {
    ShelterStatus.open => 'Open',
    ShelterStatus.full => 'Full',
    ShelterStatus.closed => 'Closed',
    ShelterStatus.maintenance => 'Maintenance',
  };
}

@freezed
class Shelter with _$Shelter {
  const factory Shelter({
    required String id,
    required String name,
    required String address,
    required String neighborhood,
    required String contactPerson,
    required String phoneNumber,
    required int capacity,
    required int occupancy,
    required ShelterStatus status,
    required String notes,
    required bool isDemoData,
    required DateTime updatedAt,
  }) = _Shelter;

  factory Shelter.fromJson(Map<String, dynamic> json) =>
      _$ShelterFromJson(json);

  factory Shelter.fromMap(Map<dynamic, dynamic> map) =>
      Shelter.fromJson(Map<String, dynamic>.from(map));

  const Shelter._();

  int get availableSlots => capacity - occupancy;

  Map<String, dynamic> toMap() => toJson();
}
