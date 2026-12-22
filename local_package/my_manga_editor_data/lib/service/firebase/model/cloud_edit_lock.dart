import 'package:freezed_annotation/freezed_annotation.dart';

part 'cloud_edit_lock.freezed.dart';
part 'cloud_edit_lock.g.dart';

@freezed
abstract class CloudEditLock with _$CloudEditLock {
  const factory CloudEditLock({
    required String lockedBy, // User UID who holds the lock
    required DateTime lockedAt, // Lock acquisition time
    required DateTime expiresAt, // Lock expiration time (TTL)
    required String deviceId, // Device identifier
  }) = _CloudEditLock;

  factory CloudEditLock.fromJson(Map<String, dynamic> json) =>
      _$CloudEditLockFromJson(json);
}

extension CloudEditLockExt on CloudEditLock {
  // Helper to check if lock is still valid
  bool get isExpired => DateTime.now().isAfter(expiresAt);

  bool isOwnedBy(String userId) => lockedBy == userId && !isExpired;
}
