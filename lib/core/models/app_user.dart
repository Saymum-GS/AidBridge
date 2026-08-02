import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_user.freezed.dart';
part 'app_user.g.dart';

enum UserRole {
  @JsonValue('admin')
  admin,
  @JsonValue('coordinator')
  coordinator,
  @JsonValue('responder')
  responder,
  @JsonValue('citizen')
  citizen;

  String get label => switch (this) {
    UserRole.admin => 'Admin',
    UserRole.coordinator => 'Coordinator',
    UserRole.responder => 'Responder',
    UserRole.citizen => 'Citizen',
  };

  String get banglaSupportLabel => switch (this) {
    UserRole.admin => 'পরিচালনা',
    UserRole.coordinator => 'সমন্বয়',
    UserRole.responder => 'সাড়া দল',
    UserRole.citizen => 'নাগরিক',
  };
}

enum ResponderStatus {
  @JsonValue('available')
  available,
  @JsonValue('busy')
  busy,
  @JsonValue('enRoute')
  enRoute,
  @JsonValue('offline')
  offline;

  String get label => switch (this) {
    ResponderStatus.available => 'Available',
    ResponderStatus.busy => 'Busy',
    ResponderStatus.enRoute => 'En route',
    ResponderStatus.offline => 'Offline',
  };
}

@freezed
class AppUser with _$AppUser {
  const factory AppUser({
    required String id,
    required String fullName,
    required String email,
    required String passwordHash,
    required String phoneNumber,
    required UserRole role,
    @Default(ResponderStatus.offline) ResponderStatus responderStatus,
    @Default('') String neighborhood,
    @Default('') String notes,
    @Default(true) bool isActive,
    @Default(false) bool isDemoAccount,
    required DateTime createdAt,
    required DateTime lastSeenAt,
  }) = _AppUser;

  factory AppUser.fromJson(Map<String, dynamic> json) =>
      _$AppUserFromJson(json);

  // Manual mapping helpers remain available for lightweight serialization needs.
  factory AppUser.fromMap(Map<dynamic, dynamic> map) =>
      AppUser.fromJson(Map<String, dynamic>.from(map));
  Map<String, dynamic> toMap() => toJson();

  // Custom helper for initials (needed by the UI)
  const AppUser._();
  String get initials {
    final parts = fullName.trim().split(' ');
    if (parts.length == 1 && parts.first.isNotEmpty) {
      return parts.first.substring(0, 1).toUpperCase();
    }
    if (parts.length > 1) {
      return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    }
    return '?';
  }
}
