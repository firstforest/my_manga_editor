// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cloud_manga.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CloudManga {
  String get id;
  String get userId;
  String get name;
  String get startPageDirection;
  DateTime get createdAt;
  DateTime get updatedAt;
  String? get ideaMemoDeltaId;
  @JsonKey(name: 'editLock')
  CloudEditLock? get editLock;
  String? get status;
  List<String>? get tags;

  /// Create a copy of CloudManga
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CloudMangaCopyWith<CloudManga> get copyWith =>
      _$CloudMangaCopyWithImpl<CloudManga>(this as CloudManga, _$identity);

  /// Serializes this CloudManga to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CloudManga &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.userId, userId) || other.userId == userId) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.startPageDirection, startPageDirection) ||
                other.startPageDirection == startPageDirection) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt) &&
            (identical(other.ideaMemoDeltaId, ideaMemoDeltaId) ||
                other.ideaMemoDeltaId == ideaMemoDeltaId) &&
            (identical(other.editLock, editLock) ||
                other.editLock == editLock) &&
            (identical(other.status, status) || other.status == status) &&
            const DeepCollectionEquality().equals(other.tags, tags));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      userId,
      name,
      startPageDirection,
      createdAt,
      updatedAt,
      ideaMemoDeltaId,
      editLock,
      status,
      const DeepCollectionEquality().hash(tags));

  @override
  String toString() {
    return 'CloudManga(id: $id, userId: $userId, name: $name, startPageDirection: $startPageDirection, createdAt: $createdAt, updatedAt: $updatedAt, ideaMemoDeltaId: $ideaMemoDeltaId, editLock: $editLock, status: $status, tags: $tags)';
  }
}

/// @nodoc
abstract mixin class $CloudMangaCopyWith<$Res> {
  factory $CloudMangaCopyWith(
          CloudManga value, $Res Function(CloudManga) _then) =
      _$CloudMangaCopyWithImpl;
  @useResult
  $Res call(
      {String id,
      String userId,
      String name,
      String startPageDirection,
      DateTime createdAt,
      DateTime updatedAt,
      String? ideaMemoDeltaId,
      @JsonKey(name: 'editLock') CloudEditLock? editLock,
      String? status,
      List<String>? tags});

  $CloudEditLockCopyWith<$Res>? get editLock;
}

/// @nodoc
class _$CloudMangaCopyWithImpl<$Res> implements $CloudMangaCopyWith<$Res> {
  _$CloudMangaCopyWithImpl(this._self, this._then);

  final CloudManga _self;
  final $Res Function(CloudManga) _then;

  /// Create a copy of CloudManga
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? userId = null,
    Object? name = null,
    Object? startPageDirection = null,
    Object? createdAt = null,
    Object? updatedAt = null,
    Object? ideaMemoDeltaId = freezed,
    Object? editLock = freezed,
    Object? status = freezed,
    Object? tags = freezed,
  }) {
    return _then(_self.copyWith(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      userId: null == userId
          ? _self.userId
          : userId // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      startPageDirection: null == startPageDirection
          ? _self.startPageDirection
          : startPageDirection // ignore: cast_nullable_to_non_nullable
              as String,
      createdAt: null == createdAt
          ? _self.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      updatedAt: null == updatedAt
          ? _self.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      ideaMemoDeltaId: freezed == ideaMemoDeltaId
          ? _self.ideaMemoDeltaId
          : ideaMemoDeltaId // ignore: cast_nullable_to_non_nullable
              as String?,
      editLock: freezed == editLock
          ? _self.editLock
          : editLock // ignore: cast_nullable_to_non_nullable
              as CloudEditLock?,
      status: freezed == status
          ? _self.status
          : status // ignore: cast_nullable_to_non_nullable
              as String?,
      tags: freezed == tags
          ? _self.tags
          : tags // ignore: cast_nullable_to_non_nullable
              as List<String>?,
    ));
  }

  /// Create a copy of CloudManga
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $CloudEditLockCopyWith<$Res>? get editLock {
    if (_self.editLock == null) {
      return null;
    }

    return $CloudEditLockCopyWith<$Res>(_self.editLock!, (value) {
      return _then(_self.copyWith(editLock: value));
    });
  }
}

/// Adds pattern-matching-related methods to [CloudManga].
extension CloudMangaPatterns on CloudManga {
  /// A variant of `map` that fallback to returning `orElse`.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case _:
  ///     return orElse();
  /// }
  /// ```

  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>(
    TResult Function(_CloudManga value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _CloudManga() when $default != null:
        return $default(_that);
      case _:
        return orElse();
    }
  }

  /// A `switch`-like method, using callbacks.
  ///
  /// Callbacks receives the raw object, upcasted.
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case final Subclass2 value:
  ///     return ...;
  /// }
  /// ```

  @optionalTypeArgs
  TResult map<TResult extends Object?>(
    TResult Function(_CloudManga value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _CloudManga():
        return $default(_that);
      case _:
        throw StateError('Unexpected subclass');
    }
  }

  /// A variant of `map` that fallback to returning `null`.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case _:
  ///     return null;
  /// }
  /// ```

  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>(
    TResult? Function(_CloudManga value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _CloudManga() when $default != null:
        return $default(_that);
      case _:
        return null;
    }
  }

  /// A variant of `when` that fallback to an `orElse` callback.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case _:
  ///     return orElse();
  /// }
  /// ```

  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>(
    TResult Function(
            String id,
            String userId,
            String name,
            String startPageDirection,
            DateTime createdAt,
            DateTime updatedAt,
            String? ideaMemoDeltaId,
            @JsonKey(name: 'editLock') CloudEditLock? editLock,
            String? status,
            List<String>? tags)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _CloudManga() when $default != null:
        return $default(
            _that.id,
            _that.userId,
            _that.name,
            _that.startPageDirection,
            _that.createdAt,
            _that.updatedAt,
            _that.ideaMemoDeltaId,
            _that.editLock,
            _that.status,
            _that.tags);
      case _:
        return orElse();
    }
  }

  /// A `switch`-like method, using callbacks.
  ///
  /// As opposed to `map`, this offers destructuring.
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case Subclass2(:final field2):
  ///     return ...;
  /// }
  /// ```

  @optionalTypeArgs
  TResult when<TResult extends Object?>(
    TResult Function(
            String id,
            String userId,
            String name,
            String startPageDirection,
            DateTime createdAt,
            DateTime updatedAt,
            String? ideaMemoDeltaId,
            @JsonKey(name: 'editLock') CloudEditLock? editLock,
            String? status,
            List<String>? tags)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _CloudManga():
        return $default(
            _that.id,
            _that.userId,
            _that.name,
            _that.startPageDirection,
            _that.createdAt,
            _that.updatedAt,
            _that.ideaMemoDeltaId,
            _that.editLock,
            _that.status,
            _that.tags);
      case _:
        throw StateError('Unexpected subclass');
    }
  }

  /// A variant of `when` that fallback to returning `null`
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case _:
  ///     return null;
  /// }
  /// ```

  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>(
    TResult? Function(
            String id,
            String userId,
            String name,
            String startPageDirection,
            DateTime createdAt,
            DateTime updatedAt,
            String? ideaMemoDeltaId,
            @JsonKey(name: 'editLock') CloudEditLock? editLock,
            String? status,
            List<String>? tags)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _CloudManga() when $default != null:
        return $default(
            _that.id,
            _that.userId,
            _that.name,
            _that.startPageDirection,
            _that.createdAt,
            _that.updatedAt,
            _that.ideaMemoDeltaId,
            _that.editLock,
            _that.status,
            _that.tags);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _CloudManga implements CloudManga {
  const _CloudManga(
      {required this.id,
      required this.userId,
      required this.name,
      required this.startPageDirection,
      required this.createdAt,
      required this.updatedAt,
      this.ideaMemoDeltaId,
      @JsonKey(name: 'editLock') this.editLock,
      this.status,
      final List<String>? tags})
      : _tags = tags;
  factory _CloudManga.fromJson(Map<String, dynamic> json) =>
      _$CloudMangaFromJson(json);

  @override
  final String id;
  @override
  final String userId;
  @override
  final String name;
  @override
  final String startPageDirection;
  @override
  final DateTime createdAt;
  @override
  final DateTime updatedAt;
  @override
  final String? ideaMemoDeltaId;
  @override
  @JsonKey(name: 'editLock')
  final CloudEditLock? editLock;
  @override
  final String? status;
  final List<String>? _tags;
  @override
  List<String>? get tags {
    final value = _tags;
    if (value == null) return null;
    if (_tags is EqualUnmodifiableListView) return _tags;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  /// Create a copy of CloudManga
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$CloudMangaCopyWith<_CloudManga> get copyWith =>
      __$CloudMangaCopyWithImpl<_CloudManga>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$CloudMangaToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _CloudManga &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.userId, userId) || other.userId == userId) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.startPageDirection, startPageDirection) ||
                other.startPageDirection == startPageDirection) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt) &&
            (identical(other.ideaMemoDeltaId, ideaMemoDeltaId) ||
                other.ideaMemoDeltaId == ideaMemoDeltaId) &&
            (identical(other.editLock, editLock) ||
                other.editLock == editLock) &&
            (identical(other.status, status) || other.status == status) &&
            const DeepCollectionEquality().equals(other._tags, _tags));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      userId,
      name,
      startPageDirection,
      createdAt,
      updatedAt,
      ideaMemoDeltaId,
      editLock,
      status,
      const DeepCollectionEquality().hash(_tags));

  @override
  String toString() {
    return 'CloudManga(id: $id, userId: $userId, name: $name, startPageDirection: $startPageDirection, createdAt: $createdAt, updatedAt: $updatedAt, ideaMemoDeltaId: $ideaMemoDeltaId, editLock: $editLock, status: $status, tags: $tags)';
  }
}

/// @nodoc
abstract mixin class _$CloudMangaCopyWith<$Res>
    implements $CloudMangaCopyWith<$Res> {
  factory _$CloudMangaCopyWith(
          _CloudManga value, $Res Function(_CloudManga) _then) =
      __$CloudMangaCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String id,
      String userId,
      String name,
      String startPageDirection,
      DateTime createdAt,
      DateTime updatedAt,
      String? ideaMemoDeltaId,
      @JsonKey(name: 'editLock') CloudEditLock? editLock,
      String? status,
      List<String>? tags});

  @override
  $CloudEditLockCopyWith<$Res>? get editLock;
}

/// @nodoc
class __$CloudMangaCopyWithImpl<$Res> implements _$CloudMangaCopyWith<$Res> {
  __$CloudMangaCopyWithImpl(this._self, this._then);

  final _CloudManga _self;
  final $Res Function(_CloudManga) _then;

  /// Create a copy of CloudManga
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? userId = null,
    Object? name = null,
    Object? startPageDirection = null,
    Object? createdAt = null,
    Object? updatedAt = null,
    Object? ideaMemoDeltaId = freezed,
    Object? editLock = freezed,
    Object? status = freezed,
    Object? tags = freezed,
  }) {
    return _then(_CloudManga(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      userId: null == userId
          ? _self.userId
          : userId // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      startPageDirection: null == startPageDirection
          ? _self.startPageDirection
          : startPageDirection // ignore: cast_nullable_to_non_nullable
              as String,
      createdAt: null == createdAt
          ? _self.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      updatedAt: null == updatedAt
          ? _self.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      ideaMemoDeltaId: freezed == ideaMemoDeltaId
          ? _self.ideaMemoDeltaId
          : ideaMemoDeltaId // ignore: cast_nullable_to_non_nullable
              as String?,
      editLock: freezed == editLock
          ? _self.editLock
          : editLock // ignore: cast_nullable_to_non_nullable
              as CloudEditLock?,
      status: freezed == status
          ? _self.status
          : status // ignore: cast_nullable_to_non_nullable
              as String?,
      tags: freezed == tags
          ? _self._tags
          : tags // ignore: cast_nullable_to_non_nullable
              as List<String>?,
    ));
  }

  /// Create a copy of CloudManga
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $CloudEditLockCopyWith<$Res>? get editLock {
    if (_self.editLock == null) {
      return null;
    }

    return $CloudEditLockCopyWith<$Res>(_self.editLock!, (value) {
      return _then(_self.copyWith(editLock: value));
    });
  }
}

// dart format on
