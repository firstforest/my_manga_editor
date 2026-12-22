// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cloud_user.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CloudUser {
  String get uid;
  bool get isAnonymous;
  String? get displayName;
  String? get email;
  String? get photoUrl;

  /// Create a copy of CloudUser
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CloudUserCopyWith<CloudUser> get copyWith =>
      _$CloudUserCopyWithImpl<CloudUser>(this as CloudUser, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CloudUser &&
            (identical(other.uid, uid) || other.uid == uid) &&
            (identical(other.isAnonymous, isAnonymous) ||
                other.isAnonymous == isAnonymous) &&
            (identical(other.displayName, displayName) ||
                other.displayName == displayName) &&
            (identical(other.email, email) || other.email == email) &&
            (identical(other.photoUrl, photoUrl) ||
                other.photoUrl == photoUrl));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, uid, isAnonymous, displayName, email, photoUrl);

  @override
  String toString() {
    return 'CloudUser(uid: $uid, isAnonymous: $isAnonymous, displayName: $displayName, email: $email, photoUrl: $photoUrl)';
  }
}

/// @nodoc
abstract mixin class $CloudUserCopyWith<$Res> {
  factory $CloudUserCopyWith(CloudUser value, $Res Function(CloudUser) _then) =
      _$CloudUserCopyWithImpl;
  @useResult
  $Res call(
      {String uid,
      bool isAnonymous,
      String? displayName,
      String? email,
      String? photoUrl});
}

/// @nodoc
class _$CloudUserCopyWithImpl<$Res> implements $CloudUserCopyWith<$Res> {
  _$CloudUserCopyWithImpl(this._self, this._then);

  final CloudUser _self;
  final $Res Function(CloudUser) _then;

  /// Create a copy of CloudUser
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? uid = null,
    Object? isAnonymous = null,
    Object? displayName = freezed,
    Object? email = freezed,
    Object? photoUrl = freezed,
  }) {
    return _then(_self.copyWith(
      uid: null == uid
          ? _self.uid
          : uid // ignore: cast_nullable_to_non_nullable
              as String,
      isAnonymous: null == isAnonymous
          ? _self.isAnonymous
          : isAnonymous // ignore: cast_nullable_to_non_nullable
              as bool,
      displayName: freezed == displayName
          ? _self.displayName
          : displayName // ignore: cast_nullable_to_non_nullable
              as String?,
      email: freezed == email
          ? _self.email
          : email // ignore: cast_nullable_to_non_nullable
              as String?,
      photoUrl: freezed == photoUrl
          ? _self.photoUrl
          : photoUrl // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// Adds pattern-matching-related methods to [CloudUser].
extension CloudUserPatterns on CloudUser {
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
    TResult Function(_CloudUser value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _CloudUser() when $default != null:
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
    TResult Function(_CloudUser value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _CloudUser():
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
    TResult? Function(_CloudUser value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _CloudUser() when $default != null:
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
    TResult Function(String uid, bool isAnonymous, String? displayName,
            String? email, String? photoUrl)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _CloudUser() when $default != null:
        return $default(_that.uid, _that.isAnonymous, _that.displayName,
            _that.email, _that.photoUrl);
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
    TResult Function(String uid, bool isAnonymous, String? displayName,
            String? email, String? photoUrl)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _CloudUser():
        return $default(_that.uid, _that.isAnonymous, _that.displayName,
            _that.email, _that.photoUrl);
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
    TResult? Function(String uid, bool isAnonymous, String? displayName,
            String? email, String? photoUrl)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _CloudUser() when $default != null:
        return $default(_that.uid, _that.isAnonymous, _that.displayName,
            _that.email, _that.photoUrl);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _CloudUser implements CloudUser {
  const _CloudUser(
      {required this.uid,
      required this.isAnonymous,
      this.displayName,
      this.email,
      this.photoUrl});

  @override
  final String uid;
  @override
  final bool isAnonymous;
  @override
  final String? displayName;
  @override
  final String? email;
  @override
  final String? photoUrl;

  /// Create a copy of CloudUser
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$CloudUserCopyWith<_CloudUser> get copyWith =>
      __$CloudUserCopyWithImpl<_CloudUser>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _CloudUser &&
            (identical(other.uid, uid) || other.uid == uid) &&
            (identical(other.isAnonymous, isAnonymous) ||
                other.isAnonymous == isAnonymous) &&
            (identical(other.displayName, displayName) ||
                other.displayName == displayName) &&
            (identical(other.email, email) || other.email == email) &&
            (identical(other.photoUrl, photoUrl) ||
                other.photoUrl == photoUrl));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, uid, isAnonymous, displayName, email, photoUrl);

  @override
  String toString() {
    return 'CloudUser(uid: $uid, isAnonymous: $isAnonymous, displayName: $displayName, email: $email, photoUrl: $photoUrl)';
  }
}

/// @nodoc
abstract mixin class _$CloudUserCopyWith<$Res>
    implements $CloudUserCopyWith<$Res> {
  factory _$CloudUserCopyWith(
          _CloudUser value, $Res Function(_CloudUser) _then) =
      __$CloudUserCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String uid,
      bool isAnonymous,
      String? displayName,
      String? email,
      String? photoUrl});
}

/// @nodoc
class __$CloudUserCopyWithImpl<$Res> implements _$CloudUserCopyWith<$Res> {
  __$CloudUserCopyWithImpl(this._self, this._then);

  final _CloudUser _self;
  final $Res Function(_CloudUser) _then;

  /// Create a copy of CloudUser
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? uid = null,
    Object? isAnonymous = null,
    Object? displayName = freezed,
    Object? email = freezed,
    Object? photoUrl = freezed,
  }) {
    return _then(_CloudUser(
      uid: null == uid
          ? _self.uid
          : uid // ignore: cast_nullable_to_non_nullable
              as String,
      isAnonymous: null == isAnonymous
          ? _self.isAnonymous
          : isAnonymous // ignore: cast_nullable_to_non_nullable
              as bool,
      displayName: freezed == displayName
          ? _self.displayName
          : displayName // ignore: cast_nullable_to_non_nullable
              as String?,
      email: freezed == email
          ? _self.email
          : email // ignore: cast_nullable_to_non_nullable
              as String?,
      photoUrl: freezed == photoUrl
          ? _self.photoUrl
          : photoUrl // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

// dart format on
