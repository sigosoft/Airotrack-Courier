import 'package:airotrack_courier/models/settings_model.dart';
import 'package:airotrack_courier/services/app_status_service.dart';
import 'package:airotrack_courier/utils/app_strings.dart';
import 'package:airotrack_courier/views/maintenance.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

AppStatus check(
  Map<String, dynamic> data, {
  String installed = '1.0.0',
  bool isAndroid = true,
}) {
  final model = SettingsModel.fromJson({'status': 'true', 'data': data});
  return resolveAppStatus(
    model.data,
    installedVersion: installed,
    isAndroid: isAndroid,
  );
}

Map<String, dynamic> settings({
  Object? maintenance = 0,
  Object? update = 0,
  Object? version = '1.0.0',
}) => {
  'maintenance': maintenance,
  'maintenance_reason': null,
  'android_version': version,
  'android_update': update,
};

void main() {
  test('current server response lets the user in', () {
    expect(check(settings()), AppStatus.ok);
    expect(check(settings(), installed: '0.1.0'), AppStatus.ok);
  });

  test('maintenance blocks every platform and wins over an update', () {
    final data = settings(maintenance: 1, update: 1, version: '2.0.0');
    expect(check(data), AppStatus.maintenance);
    expect(check(data, isAndroid: false), AppStatus.maintenance);
    expect(check(settings(maintenance: '1')), AppStatus.maintenance);
  });

  test('update is forced only on an older Android version', () {
    final data = settings(update: 1, version: '1.2.0');
    expect(check(data, installed: '1.1.9'), AppStatus.updateRequired);
    expect(check(data, installed: '1.2.0'), AppStatus.ok);
    expect(check(data, installed: '1.10.0'), AppStatus.ok);
    expect(check(data, installed: '1.0.0', isAndroid: false), AppStatus.ok);
  });

  test('short and unreadable versions are safe', () {
    expect(isOlderVersion('1.0.0', '1.1'), isTrue);
    expect(isOlderVersion('1.0.0', '1'), isFalse);
    expect(isOlderVersion('1.0.0+3', '1.0.0'), isFalse);
    expect(isOlderVersion('1.0.0', ''), isFalse);
    expect(isOlderVersion('1.0.0', null), isFalse);
    expect(isOlderVersion('1.0.0', 'latest'), isFalse);
  });

  testWidgets('maintenance shows the reason, or a default without one', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: Maintenance()));
    expect(find.text(Strings.maintenanceMsg), findsOneWidget);
    await tester.pumpWidget(
      const MaterialApp(home: Maintenance(reason: 'Back at 6 PM')),
    );
    expect(find.text('Back at 6 PM'), findsOneWidget);
  });
}
