import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Device facts read once at startup. Used for app headers and to pick the
/// glass tier.
class DeviceCaps {
  const DeviceCaps({
    required this.platform,
    required this.osMajorVersion,
    required this.deviceName,
    required this.appVersion,
    required this.isLowRamDevice,
    required this.reduceTransparency,
    this.buildNumber = '',
  });

  /// `ios` or `android` (the `X-Platform` value).
  final String platform;
  final int osMajorVersion;
  final String deviceName;
  final String appVersion;

  /// The build (`+6` in pubspec's `2.3.8+6`); '' when unknown.
  final String buildNumber;
  final bool isLowRamDevice;

  /// iOS "Reduce Transparency" at launch. Live changes come from
  /// [reduceTransparencyChanges].
  final bool reduceTransparency;

  bool get isIOS => platform == 'ios';

  /// iOS 26 introduced Liquid Glass.
  bool get supportsLiquidGlass => isIOS && osMajorVersion >= 26;

  static const _channel = MethodChannel('sure_app/device_caps');
  static const _events = EventChannel('sure_app/reduce_transparency');

  /// Live iOS Reduce Transparency changes. Only iOS has this setting (and the
  /// native handler, ios/Runner/AppDelegate.swift); listening elsewhere made
  /// Flutter report a MissingPluginException on Android.
  static Stream<bool> get reduceTransparencyChanges => !kIsWeb && Platform.isIOS
      ? _events
            .receiveBroadcastStream()
            .map((e) => e == true)
            .handleError((Object _) {})
      : const Stream<bool>.empty();

  static Future<DeviceCaps> load() async {
    final info = DeviceInfoPlugin();
    final pkg = await PackageInfo.fromPlatform();
    Map<String, Object?> native = const {};
    try {
      // iOS only (AppDelegate.swift); Android reads everything below.
      if (!kIsWeb && Platform.isIOS) {
        native =
            (await _channel.invokeMapMethod<String, Object?>('read')) ??
            const {};
      }
    } on MissingPluginException {
      // Tests / unsupported platform.
    } on PlatformException catch (e) {
      debugPrint('device_caps: $e');
    }

    if (!kIsWeb && Platform.isIOS) {
      final ios = await info.iosInfo;
      return DeviceCaps(
        platform: 'ios',
        osMajorVersion: int.tryParse(ios.systemVersion.split('.').first) ?? 0,
        deviceName: ios.name,
        appVersion: pkg.version,
      buildNumber: pkg.buildNumber,
        isLowRamDevice: false,
        reduceTransparency: native['reduceTransparency'] == true,
      );
    }
    if (!kIsWeb && Platform.isAndroid) {
      final android = await info.androidInfo;
      return DeviceCaps(
        platform: 'android',
        osMajorVersion: android.version.sdkInt,
        deviceName: '${android.manufacturer} ${android.model}',
        appVersion: pkg.version,
      buildNumber: pkg.buildNumber,
        isLowRamDevice: android.isLowRamDevice,
        reduceTransparency: false,
      );
    }
    return DeviceCaps(
      platform: 'android',
      osMajorVersion: 0,
      deviceName: 'unknown',
      appVersion: pkg.version,
      buildNumber: pkg.buildNumber,
      isLowRamDevice: false,
      reduceTransparency: false,
    );
  }
}
