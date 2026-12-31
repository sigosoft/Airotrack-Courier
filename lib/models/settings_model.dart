/// Response of `GET /courier/settings`.
class SettingsModel {
  final bool status;
  final SettingsData? data;

  const SettingsModel({required this.status, this.data});

  factory SettingsModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    return SettingsModel(
      // The API sends "true" as a string.
      status: json['status'].toString() == 'true',
      data: data is Map<String, dynamic> ? SettingsData.fromJson(data) : null,
    );
  }
}

class SettingsData {
  final bool maintenance;
  final String? maintenanceReason;
  final String? androidVersion;
  final bool androidUpdate;

  const SettingsData({
    this.maintenance = false,
    this.maintenanceReason,
    this.androidVersion,
    this.androidUpdate = false,
  });

  factory SettingsData.fromJson(Map<String, dynamic> json) {
    return SettingsData(
      maintenance: json['maintenance'].toString() == '1',
      maintenanceReason: json['maintenance_reason']?.toString(),
      androidVersion: json['android_version']?.toString(),
      androidUpdate: json['android_update'].toString() == '1',
    );
  }
}
