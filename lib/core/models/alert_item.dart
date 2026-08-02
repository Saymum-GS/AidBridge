import 'package:freezed_annotation/freezed_annotation.dart';

part 'alert_item.freezed.dart';
part 'alert_item.g.dart';

enum AlertSeverity { info, watch, warning, critical }

enum AlertAudience { all, citizens, responders, coordinators }

extension AlertSeverityX on AlertSeverity {
  String get label => switch (this) {
    AlertSeverity.info => 'Info',
    AlertSeverity.watch => 'Watch',
    AlertSeverity.warning => 'Warning',
    AlertSeverity.critical => 'Critical',
  };
}

extension AlertAudienceX on AlertAudience {
  String get label => switch (this) {
    AlertAudience.all => 'All users',
    AlertAudience.citizens => 'Citizens',
    AlertAudience.responders => 'Responders',
    AlertAudience.coordinators => 'Coordinators',
  };
}

@freezed
class AlertItem with _$AlertItem {
  const factory AlertItem({
    required String id,
    required String title,
    required String message,
    required AlertSeverity severity,
    required AlertAudience audience,
    required String areaFocus,
    required String createdByUserId,
    required DateTime createdAt,
    required bool isActive,
    required bool isDemoData,
  }) = _AlertItem;

  factory AlertItem.fromJson(Map<String, dynamic> json) =>
      _$AlertItemFromJson(json);

  factory AlertItem.fromMap(Map<dynamic, dynamic> map) =>
      AlertItem.fromJson(Map<String, dynamic>.from(map));

  const AlertItem._();

  Map<String, dynamic> toMap() => toJson();
}
