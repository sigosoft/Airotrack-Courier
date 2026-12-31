import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../models/settings_model.dart';
import '../views/forceUpdate.dart';
import '../views/maintenance.dart';
import 'api_service.dart';

enum AppStatus { ok, maintenance, updateRequired }

/// Decides whether the app may be used. Maintenance wins over an update, and an
/// update is forced only when the installed version is older than the server's.
AppStatus resolveAppStatus(
  SettingsData? settings, {
  required String installedVersion,
  required bool isAndroid,
}) {
  if (settings == null) return AppStatus.ok;
  if (settings.maintenance) return AppStatus.maintenance;
  if (isAndroid &&
      settings.androidUpdate &&
      isOlderVersion(installedVersion, settings.androidVersion)) {
    return AppStatus.updateRequired;
  }
  return AppStatus.ok;
}

/// True when [installed] is lower than [required]. A version that cannot be
/// read never forces an update.
bool isOlderVersion(String? installed, String? required) {
  final a = _versionParts(installed);
  final b = _versionParts(required);
  if (a == null || b == null) return false;
  for (var i = 0; i < a.length || i < b.length; i++) {
    final x = i < a.length ? a[i] : 0;
    final y = i < b.length ? b[i] : 0;
    if (x != y) return x < y;
  }
  return false;
}

List<int>? _versionParts(String? version) {
  final parts = <int>[];
  for (final part
      in (version ?? '').trim().split(RegExp(r'[+-]')).first.split('.')) {
    final number = int.tryParse(part);
    if (number == null) return null;
    parts.add(number);
  }
  return parts;
}

class AppStatusService {
  /// Opens the maintenance or update screen when needed and returns true if it
  /// did. If the check itself fails, the user is let in.
  static Future<bool> blockIfNeeded() async {
    try {
      final settings = await ApiService().getSettings().timeout(
        const Duration(seconds: 8),
      );
      final packageInfo = await PackageInfo.fromPlatform();
      final status = resolveAppStatus(
        settings?.data,
        installedVersion: packageInfo.version,
        isAndroid: Platform.isAndroid,
      );
      switch (status) {
        case AppStatus.maintenance:
          Get.offAll(
            () => Maintenance(reason: settings?.data?.maintenanceReason),
          );
          return true;
        case AppStatus.updateRequired:
          Get.offAll(() => const ForceUpdate());
          return true;
        case AppStatus.ok:
          return false;
      }
    } catch (e) {
      debugPrint("Settings check failed: $e");
      return false;
    }
  }
}
