class VitalModel {
  final String deviceId;
  final String timestamp;
  final int thermalValue;
  final int batteryLevel;
  final double memoryUsage;

  VitalModel({
    required this.deviceId,
    required this.timestamp,
    required this.thermalValue,
    required this.batteryLevel,
    required this.memoryUsage,
  });

  Map<String, dynamic> toJson() {
    return {
      'device_id': deviceId,
      'timestamp': timestamp,
      'thermal_value': thermalValue,
      'battery_level': batteryLevel,
      'memory_usage': memoryUsage,
    };
  }

  factory VitalModel.fromJson(Map<String, dynamic> json) {
    return VitalModel(
      deviceId: json['device_id'] as String? ?? '',
      timestamp: json['timestamp'] as String? ?? '',
      thermalValue: (json['thermal_value'] as num?)?.toInt() ?? 0,
      batteryLevel: (json['battery_level'] as num?)?.toInt() ?? 0,
      memoryUsage: (json['memory_usage'] as num?)?.toDouble() ?? 0,
    );
  }
}
