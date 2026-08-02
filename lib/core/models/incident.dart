import 'package:freezed_annotation/freezed_annotation.dart';

part 'incident.freezed.dart';
part 'incident.g.dart';

enum IncidentStatus {
  reported,
  verified,
  dispatched,
  inProgress,
  resolved,
  closed,
}

enum IncidentPriority { low, medium, high, critical }

enum IncidentCategory {
  flood,
  fire,
  earthquake,
  storm,
  landslide,
  medical,
  infrastructure,
  other,
}

extension IncidentStatusX on IncidentStatus {
  String get label => switch (this) {
    IncidentStatus.reported => 'Reported',
    IncidentStatus.verified => 'Verified',
    IncidentStatus.dispatched => 'Dispatched',
    IncidentStatus.inProgress => 'In progress',
    IncidentStatus.resolved => 'Resolved',
    IncidentStatus.closed => 'Closed',
  };
}

extension IncidentPriorityX on IncidentPriority {
  String get label => switch (this) {
    IncidentPriority.low => 'Low',
    IncidentPriority.medium => 'Medium',
    IncidentPriority.high => 'High',
    IncidentPriority.critical => 'Critical',
  };
}

extension IncidentCategoryX on IncidentCategory {
  String get label => switch (this) {
    IncidentCategory.flood => 'Flood',
    IncidentCategory.fire => 'Fire',
    IncidentCategory.earthquake => 'Earthquake',
    IncidentCategory.storm => 'Storm',
    IncidentCategory.landslide => 'Landslide',
    IncidentCategory.medical => 'Medical',
    IncidentCategory.infrastructure => 'Infrastructure',
    IncidentCategory.other => 'Other',
  };
}

@freezed
class Incident with _$Incident {
  const factory Incident({
    required String id,
    required String title,
    required String description,
    required String location,
    required String neighborhood,
    required IncidentCategory category,
    required IncidentStatus status,
    required IncidentPriority priority,
    required String reportedByUserId,
    required String assignedResponderId,
    required DateTime createdAt,
    required DateTime updatedAt,
    required int affectedPeople,
    required String contactPhone,
    required bool isSosLinked,
    required List<String> tags,
  }) = _Incident;

  factory Incident.fromJson(Map<String, dynamic> json) =>
      _$IncidentFromJson(json);

  factory Incident.fromMap(Map<dynamic, dynamic> map) =>
      Incident.fromJson(Map<String, dynamic>.from(map));

  const Incident._();

  Map<String, dynamic> toMap() => toJson();
}
