// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cloud_edit_lock.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CloudEditLock _$CloudEditLockFromJson(Map<String, dynamic> json) =>
    _CloudEditLock(
      lockedBy: json['lockedBy'] as String,
      lockedAt: DateTime.parse(json['lockedAt'] as String),
      expiresAt: DateTime.parse(json['expiresAt'] as String),
      deviceId: json['deviceId'] as String,
    );

Map<String, dynamic> _$CloudEditLockToJson(_CloudEditLock instance) =>
    <String, dynamic>{
      'lockedBy': instance.lockedBy,
      'lockedAt': instance.lockedAt.toIso8601String(),
      'expiresAt': instance.expiresAt.toIso8601String(),
      'deviceId': instance.deviceId,
    };
