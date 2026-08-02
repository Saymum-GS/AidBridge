import 'package:freezed_annotation/freezed_annotation.dart';

part 'checklist_item.freezed.dart';
part 'checklist_item.g.dart';

@freezed
class ChecklistItem with _$ChecklistItem {
  const factory ChecklistItem({
    required String id,
    required String ownerUserId,
    required String title,
    required String detail,
    required String category,
    required bool isCompleted,
    required DateTime updatedAt,
  }) = _ChecklistItem;

  factory ChecklistItem.fromJson(Map<String, dynamic> json) =>
      _$ChecklistItemFromJson(json);

  factory ChecklistItem.fromMap(Map<dynamic, dynamic> map) =>
      ChecklistItem.fromJson(Map<String, dynamic>.from(map));

  const ChecklistItem._();

  Map<String, dynamic> toMap() => toJson();
}
