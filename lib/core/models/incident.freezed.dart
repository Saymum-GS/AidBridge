// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'incident.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

Incident _$IncidentFromJson(Map<String, dynamic> json) {
  return _Incident.fromJson(json);
}

/// @nodoc
mixin _$Incident {
  String get id => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  String get description => throw _privateConstructorUsedError;
  String get location => throw _privateConstructorUsedError;
  String get neighborhood => throw _privateConstructorUsedError;
  IncidentCategory get category => throw _privateConstructorUsedError;
  IncidentStatus get status => throw _privateConstructorUsedError;
  IncidentPriority get priority => throw _privateConstructorUsedError;
  String get reportedByUserId => throw _privateConstructorUsedError;
  String get assignedResponderId => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;
  DateTime get updatedAt => throw _privateConstructorUsedError;
  int get affectedPeople => throw _privateConstructorUsedError;
  String get contactPhone => throw _privateConstructorUsedError;
  bool get isSosLinked => throw _privateConstructorUsedError;
  List<String> get tags => throw _privateConstructorUsedError;

  /// Serializes this Incident to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of Incident
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $IncidentCopyWith<Incident> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $IncidentCopyWith<$Res> {
  factory $IncidentCopyWith(Incident value, $Res Function(Incident) then) =
      _$IncidentCopyWithImpl<$Res, Incident>;
  @useResult
  $Res call({
    String id,
    String title,
    String description,
    String location,
    String neighborhood,
    IncidentCategory category,
    IncidentStatus status,
    IncidentPriority priority,
    String reportedByUserId,
    String assignedResponderId,
    DateTime createdAt,
    DateTime updatedAt,
    int affectedPeople,
    String contactPhone,
    bool isSosLinked,
    List<String> tags,
  });
}

/// @nodoc
class _$IncidentCopyWithImpl<$Res, $Val extends Incident>
    implements $IncidentCopyWith<$Res> {
  _$IncidentCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of Incident
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? description = null,
    Object? location = null,
    Object? neighborhood = null,
    Object? category = null,
    Object? status = null,
    Object? priority = null,
    Object? reportedByUserId = null,
    Object? assignedResponderId = null,
    Object? createdAt = null,
    Object? updatedAt = null,
    Object? affectedPeople = null,
    Object? contactPhone = null,
    Object? isSosLinked = null,
    Object? tags = null,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            title: null == title
                ? _value.title
                : title // ignore: cast_nullable_to_non_nullable
                      as String,
            description: null == description
                ? _value.description
                : description // ignore: cast_nullable_to_non_nullable
                      as String,
            location: null == location
                ? _value.location
                : location // ignore: cast_nullable_to_non_nullable
                      as String,
            neighborhood: null == neighborhood
                ? _value.neighborhood
                : neighborhood // ignore: cast_nullable_to_non_nullable
                      as String,
            category: null == category
                ? _value.category
                : category // ignore: cast_nullable_to_non_nullable
                      as IncidentCategory,
            status: null == status
                ? _value.status
                : status // ignore: cast_nullable_to_non_nullable
                      as IncidentStatus,
            priority: null == priority
                ? _value.priority
                : priority // ignore: cast_nullable_to_non_nullable
                      as IncidentPriority,
            reportedByUserId: null == reportedByUserId
                ? _value.reportedByUserId
                : reportedByUserId // ignore: cast_nullable_to_non_nullable
                      as String,
            assignedResponderId: null == assignedResponderId
                ? _value.assignedResponderId
                : assignedResponderId // ignore: cast_nullable_to_non_nullable
                      as String,
            createdAt: null == createdAt
                ? _value.createdAt
                : createdAt // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            updatedAt: null == updatedAt
                ? _value.updatedAt
                : updatedAt // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            affectedPeople: null == affectedPeople
                ? _value.affectedPeople
                : affectedPeople // ignore: cast_nullable_to_non_nullable
                      as int,
            contactPhone: null == contactPhone
                ? _value.contactPhone
                : contactPhone // ignore: cast_nullable_to_non_nullable
                      as String,
            isSosLinked: null == isSosLinked
                ? _value.isSosLinked
                : isSosLinked // ignore: cast_nullable_to_non_nullable
                      as bool,
            tags: null == tags
                ? _value.tags
                : tags // ignore: cast_nullable_to_non_nullable
                      as List<String>,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$IncidentImplCopyWith<$Res>
    implements $IncidentCopyWith<$Res> {
  factory _$$IncidentImplCopyWith(
    _$IncidentImpl value,
    $Res Function(_$IncidentImpl) then,
  ) = __$$IncidentImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String title,
    String description,
    String location,
    String neighborhood,
    IncidentCategory category,
    IncidentStatus status,
    IncidentPriority priority,
    String reportedByUserId,
    String assignedResponderId,
    DateTime createdAt,
    DateTime updatedAt,
    int affectedPeople,
    String contactPhone,
    bool isSosLinked,
    List<String> tags,
  });
}

/// @nodoc
class __$$IncidentImplCopyWithImpl<$Res>
    extends _$IncidentCopyWithImpl<$Res, _$IncidentImpl>
    implements _$$IncidentImplCopyWith<$Res> {
  __$$IncidentImplCopyWithImpl(
    _$IncidentImpl _value,
    $Res Function(_$IncidentImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of Incident
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? description = null,
    Object? location = null,
    Object? neighborhood = null,
    Object? category = null,
    Object? status = null,
    Object? priority = null,
    Object? reportedByUserId = null,
    Object? assignedResponderId = null,
    Object? createdAt = null,
    Object? updatedAt = null,
    Object? affectedPeople = null,
    Object? contactPhone = null,
    Object? isSosLinked = null,
    Object? tags = null,
  }) {
    return _then(
      _$IncidentImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        title: null == title
            ? _value.title
            : title // ignore: cast_nullable_to_non_nullable
                  as String,
        description: null == description
            ? _value.description
            : description // ignore: cast_nullable_to_non_nullable
                  as String,
        location: null == location
            ? _value.location
            : location // ignore: cast_nullable_to_non_nullable
                  as String,
        neighborhood: null == neighborhood
            ? _value.neighborhood
            : neighborhood // ignore: cast_nullable_to_non_nullable
                  as String,
        category: null == category
            ? _value.category
            : category // ignore: cast_nullable_to_non_nullable
                  as IncidentCategory,
        status: null == status
            ? _value.status
            : status // ignore: cast_nullable_to_non_nullable
                  as IncidentStatus,
        priority: null == priority
            ? _value.priority
            : priority // ignore: cast_nullable_to_non_nullable
                  as IncidentPriority,
        reportedByUserId: null == reportedByUserId
            ? _value.reportedByUserId
            : reportedByUserId // ignore: cast_nullable_to_non_nullable
                  as String,
        assignedResponderId: null == assignedResponderId
            ? _value.assignedResponderId
            : assignedResponderId // ignore: cast_nullable_to_non_nullable
                  as String,
        createdAt: null == createdAt
            ? _value.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        updatedAt: null == updatedAt
            ? _value.updatedAt
            : updatedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        affectedPeople: null == affectedPeople
            ? _value.affectedPeople
            : affectedPeople // ignore: cast_nullable_to_non_nullable
                  as int,
        contactPhone: null == contactPhone
            ? _value.contactPhone
            : contactPhone // ignore: cast_nullable_to_non_nullable
                  as String,
        isSosLinked: null == isSosLinked
            ? _value.isSosLinked
            : isSosLinked // ignore: cast_nullable_to_non_nullable
                  as bool,
        tags: null == tags
            ? _value._tags
            : tags // ignore: cast_nullable_to_non_nullable
                  as List<String>,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$IncidentImpl extends _Incident {
  const _$IncidentImpl({
    required this.id,
    required this.title,
    required this.description,
    required this.location,
    required this.neighborhood,
    required this.category,
    required this.status,
    required this.priority,
    required this.reportedByUserId,
    required this.assignedResponderId,
    required this.createdAt,
    required this.updatedAt,
    required this.affectedPeople,
    required this.contactPhone,
    required this.isSosLinked,
    required final List<String> tags,
  }) : _tags = tags,
       super._();

  factory _$IncidentImpl.fromJson(Map<String, dynamic> json) =>
      _$$IncidentImplFromJson(json);

  @override
  final String id;
  @override
  final String title;
  @override
  final String description;
  @override
  final String location;
  @override
  final String neighborhood;
  @override
  final IncidentCategory category;
  @override
  final IncidentStatus status;
  @override
  final IncidentPriority priority;
  @override
  final String reportedByUserId;
  @override
  final String assignedResponderId;
  @override
  final DateTime createdAt;
  @override
  final DateTime updatedAt;
  @override
  final int affectedPeople;
  @override
  final String contactPhone;
  @override
  final bool isSosLinked;
  final List<String> _tags;
  @override
  List<String> get tags {
    if (_tags is EqualUnmodifiableListView) return _tags;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_tags);
  }

  @override
  String toString() {
    return 'Incident(id: $id, title: $title, description: $description, location: $location, neighborhood: $neighborhood, category: $category, status: $status, priority: $priority, reportedByUserId: $reportedByUserId, assignedResponderId: $assignedResponderId, createdAt: $createdAt, updatedAt: $updatedAt, affectedPeople: $affectedPeople, contactPhone: $contactPhone, isSosLinked: $isSosLinked, tags: $tags)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$IncidentImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.location, location) ||
                other.location == location) &&
            (identical(other.neighborhood, neighborhood) ||
                other.neighborhood == neighborhood) &&
            (identical(other.category, category) ||
                other.category == category) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.priority, priority) ||
                other.priority == priority) &&
            (identical(other.reportedByUserId, reportedByUserId) ||
                other.reportedByUserId == reportedByUserId) &&
            (identical(other.assignedResponderId, assignedResponderId) ||
                other.assignedResponderId == assignedResponderId) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt) &&
            (identical(other.affectedPeople, affectedPeople) ||
                other.affectedPeople == affectedPeople) &&
            (identical(other.contactPhone, contactPhone) ||
                other.contactPhone == contactPhone) &&
            (identical(other.isSosLinked, isSosLinked) ||
                other.isSosLinked == isSosLinked) &&
            const DeepCollectionEquality().equals(other._tags, _tags));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    title,
    description,
    location,
    neighborhood,
    category,
    status,
    priority,
    reportedByUserId,
    assignedResponderId,
    createdAt,
    updatedAt,
    affectedPeople,
    contactPhone,
    isSosLinked,
    const DeepCollectionEquality().hash(_tags),
  );

  /// Create a copy of Incident
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$IncidentImplCopyWith<_$IncidentImpl> get copyWith =>
      __$$IncidentImplCopyWithImpl<_$IncidentImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$IncidentImplToJson(this);
  }
}

abstract class _Incident extends Incident {
  const factory _Incident({
    required final String id,
    required final String title,
    required final String description,
    required final String location,
    required final String neighborhood,
    required final IncidentCategory category,
    required final IncidentStatus status,
    required final IncidentPriority priority,
    required final String reportedByUserId,
    required final String assignedResponderId,
    required final DateTime createdAt,
    required final DateTime updatedAt,
    required final int affectedPeople,
    required final String contactPhone,
    required final bool isSosLinked,
    required final List<String> tags,
  }) = _$IncidentImpl;
  const _Incident._() : super._();

  factory _Incident.fromJson(Map<String, dynamic> json) =
      _$IncidentImpl.fromJson;

  @override
  String get id;
  @override
  String get title;
  @override
  String get description;
  @override
  String get location;
  @override
  String get neighborhood;
  @override
  IncidentCategory get category;
  @override
  IncidentStatus get status;
  @override
  IncidentPriority get priority;
  @override
  String get reportedByUserId;
  @override
  String get assignedResponderId;
  @override
  DateTime get createdAt;
  @override
  DateTime get updatedAt;
  @override
  int get affectedPeople;
  @override
  String get contactPhone;
  @override
  bool get isSosLinked;
  @override
  List<String> get tags;

  /// Create a copy of Incident
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$IncidentImplCopyWith<_$IncidentImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
