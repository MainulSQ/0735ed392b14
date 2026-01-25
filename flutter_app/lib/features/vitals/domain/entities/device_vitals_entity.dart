class DeviceVitalsEntity {
  final String deviceId;
  final String timestamp;
  final int thermalValue;
  final int batteryLevel;
  final double memoryUsage;

  DeviceVitalsEntity({
    required this.deviceId,
    required this.timestamp,
    required this.thermalValue,
    required this.batteryLevel,
    required this.memoryUsage,
  });
}
