import 'package:freezed_annotation/freezed_annotation.dart';

part 'activity_log_item.freezed.dart';
part 'activity_log_item.g.dart';

enum ActivityType {
  login,
  logout,
  incident,
  shelter,
  alert,
  assignment,
  sos,
  contact,
  checklist,
  user,
  system,
}

extension ActivityTypeX on ActivityType {
  String get label => switch (this) {
    ActivityType.login => 'Login',
    ActivityType.logout => 'Logout',
    ActivityType.incident => 'Incident',
    ActivityType.shelter => 'Shelter',
    ActivityType.alert => 'Alert',
    ActivityType.assignment => 'Assignment',
    ActivityType.sos => 'SOS',
    ActivityType.contact => 'Contact',
    ActivityType.checklist => 'Checklist',
    ActivityType.user => 'User',
    ActivityType.system => 'System',
  };
}

@freezed
class ActivityLogItem with _$ActivityLogItem {
  const factory ActivityLogItem({
    required String id,
    required String entityId,
    required String entityType,
    required String title,
    required String description,
    required String actorUserId,
    required String actorName,
    required ActivityType activityType,
    required DateTime timestamp,
    required String importance,
    required String locationLabel,
  }) = _ActivityLogItem;

  factory ActivityLogItem.fromJson(Map<String, dynamic> json) =>
      _$ActivityLogItemFromJson(json);

  factory ActivityLogItem.fromMap(Map<dynamic, dynamic> map) =>
      ActivityLogItem.fromJson(Map<String, dynamic>.from(map));

  const ActivityLogItem._();

  Map<String, dynamic> toMap() => toJson();
}
