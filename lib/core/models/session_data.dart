import 'package:freezed_annotation/freezed_annotation.dart';

part 'session_data.freezed.dart';
part 'session_data.g.dart';

@freezed
class SessionData with _$SessionData {
  const factory SessionData({
    required String userId,
    required String email,
    required String userName,
    required String role,
    required DateTime loginTime,
  }) = _SessionData;

  factory SessionData.fromJson(Map<String, dynamic> json) =>
      _$SessionDataFromJson(json);

  factory SessionData.fromMap(Map<dynamic, dynamic> map) =>
      SessionData.fromJson(Map<String, dynamic>.from(map));

  const SessionData._();

  Map<String, dynamic> toMap() => toJson();
}
