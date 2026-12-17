import 'package:flutter/services.dart';

/// The time zone the phone is in, from `MainActivity.kt` (channel
/// `vehicle_history/timezone`), Android only.
///
/// The reminder notifications are scheduled at a wall-clock time of that
/// zone. Injected so tests replace it with a fake.
abstract interface class DeviceTimeZone {
  /// The phone's zone right now as an IANA id, such as `Europe/Rome`, or
  /// `null` when it cannot be read (not on Android). Read again before
  /// every scheduling: the user may have travelled.
  Future<String?> currentId();
}

/// [DeviceTimeZone] on the method channel implemented in `MainActivity.kt`.
class MethodChannelDeviceTimeZone implements DeviceTimeZone {
  /// Creates the wrapper. Stateless.
  const MethodChannelDeviceTimeZone();

  /// The channel; its name must match `MainActivity.kt`.
  static const MethodChannel _channel = MethodChannel(
    'vehicle_history/timezone',
  );

  @override
  Future<String?> currentId() async {
    try {
      return await _channel.invokeMethod<String>('timeZoneId');
    } on MissingPluginException {
      // Not on Android: the caller falls back to the offset Dart knows.
      return null;
    }
  }
}
