import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';
import 'package:local_auth_android/local_auth_android.dart';

/// The device's own fingerprint, face or PIN check. Replaced in tests.
abstract interface class DeviceLock {
  /// False when the device itself has no lock to ask for.
  Future<bool> get available;

  /// Returns false when the person cancels or the check fails.
  Future<bool> unlock({required String reason, required String cancel});

  /// Keeps the app's content out of the list of recent apps.
  Future<void> hideInRecents(bool hide);
}

class SystemDeviceLock implements DeviceLock {
  const SystemDeviceLock();

  static const _window = MethodChannel('household_monitor/window');

  @override
  Future<bool> get available async {
    try {
      return await LocalAuthentication().isDeviceSupported();
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<bool> unlock({required String reason, required String cancel}) async {
    try {
      return await LocalAuthentication().authenticate(
        localizedReason: reason,
        authMessages: [
          // An empty hint, or an English one would appear.
          AndroidAuthMessages(
            signInTitle: reason,
            signInHint: '',
            cancelButton: cancel,
          ),
        ],
        persistAcrossBackgrounding: true,
      );
    } on LocalAuthException catch (e) {
      debugPrint('Not unlocked: ${e.code.name}');
      return false;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<void> hideInRecents(bool hide) async {
    if (defaultTargetPlatform != TargetPlatform.android) return;
    await _window.invokeMethod<void>('hideInRecents', hide);
  }
}

final deviceLockProvider = Provider<DeviceLock>(
  (ref) => const SystemDeviceLock(),
);
