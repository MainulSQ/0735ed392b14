class VitalsAnalyticsEntity {
  final String deviceId;
  final int window;
  final int countUsed;
  final double rollingThermalValue;
  final double rollingBatteryLevel;
  final double rollingMemoryUsage;

  VitalsAnalyticsEntity({
    required this.deviceId,
    required this.window,
    required this.countUsed,
    required this.rollingThermalValue,
    required this.rollingBatteryLevel,
    required this.rollingMemoryUsage,
  });
}
