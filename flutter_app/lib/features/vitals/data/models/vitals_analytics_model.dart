class VitalsAnalyticsModel {
  final String deviceId;
  final int window;
  final int countUsed;
  final double rollingThermalValue;
  final double rollingBatteryLevel;
  final double rollingMemoryUsage;

  VitalsAnalyticsModel({
    required this.deviceId,
    required this.window,
    required this.countUsed,
    required this.rollingThermalValue,
    required this.rollingBatteryLevel,
    required this.rollingMemoryUsage,
  });

  factory VitalsAnalyticsModel.fromJson(Map<String, dynamic> json) {
    final dynamic rolling = json['rolling_avg'];
    final Map<String, dynamic> rollingMap =
        rolling is Map<String, dynamic> ? rolling : const {};

    return VitalsAnalyticsModel(
      deviceId: json['device_id'] as String? ?? '',
      window: (json['window'] as num?)?.toInt() ?? 0,
      countUsed: (json['count_used'] as num?)?.toInt() ?? 0,
      rollingThermalValue:
          (rollingMap['thermal_value'] as num?)?.toDouble() ?? 0,
      rollingBatteryLevel:
          (rollingMap['battery_level'] as num?)?.toDouble() ?? 0,
      rollingMemoryUsage:
          (rollingMap['memory_usage'] as num?)?.toDouble() ?? 0,
    );
  }
}
