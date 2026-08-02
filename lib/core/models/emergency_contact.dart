import 'package:freezed_annotation/freezed_annotation.dart';

part 'emergency_contact.freezed.dart';
part 'emergency_contact.g.dart';

@freezed
class EmergencyContact with _$EmergencyContact {
  const factory EmergencyContact({
    required String id,
    required String ownerUserId,
    required String name,
    required String relation,
    required String phoneNumber,
    required String notes,
    required bool isPrimary,
    required bool isSystemDefault,
    required DateTime createdAt,
  }) = _EmergencyContact;

  factory EmergencyContact.fromJson(Map<String, dynamic> json) =>
      _$EmergencyContactFromJson(json);

  factory EmergencyContact.fromMap(Map<dynamic, dynamic> map) =>
      EmergencyContact.fromJson(Map<String, dynamic>.from(map));

  const EmergencyContact._();

  Map<String, dynamic> toMap() => toJson();
}
