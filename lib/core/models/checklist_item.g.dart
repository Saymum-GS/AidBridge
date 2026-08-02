// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'checklist_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ChecklistItemImpl _$$ChecklistItemImplFromJson(Map<String, dynamic> json) =>
    _$ChecklistItemImpl(
      id: json['id'] as String,
      ownerUserId: json['ownerUserId'] as String,
      title: json['title'] as String,
      detail: json['detail'] as String,
      category: json['category'] as String,
      isCompleted: json['isCompleted'] as bool,
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$$ChecklistItemImplToJson(_$ChecklistItemImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'ownerUserId': instance.ownerUserId,
      'title': instance.title,
      'detail': instance.detail,
      'category': instance.category,
      'isCompleted': instance.isCompleted,
      'updatedAt': instance.updatedAt.toIso8601String(),
    };
