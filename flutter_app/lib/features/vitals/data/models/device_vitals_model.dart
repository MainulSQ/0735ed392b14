import '../../domain/entities/device_vitals_entity.dart';

class DeviceVitalsModel {
  final String deviceId;
  final int thermalValue;
  final int batteryLevel;
  final double memoryUsage;
  final String timestamp;

  DeviceVitalsModel({
    required this.deviceId,
    required this.thermalValue,
    required this.batteryLevel,
    required this.memoryUsage,
    required this.timestamp,
  });

  factory DeviceVitalsModel.fromMap(Map<String, dynamic> map) {
    final String deviceIdValue = map['device_id'] as String? ?? '';
    final int thermalRaw = (map['thermal_value'] as num?)?.toInt() ?? 0;
    final int batteryRaw = (map['battery_level'] as num?)?.toInt() ?? 0;
    final double memoryRaw = (map['memory_usage'] as num?)?.toDouble() ?? 0;
    final String timestampValue =
        map['timestamp'] as String? ?? DateTime.now().toUtc().toIso8601String();

    return DeviceVitalsModel(
      deviceId: deviceIdValue,
      thermalValue: clampInt(thermalRaw, min: 0, max: 3),
      batteryLevel: clampInt(batteryRaw, min: 0, max: 100),
      memoryUsage: clampDouble(memoryRaw, min: 0, max: 100),
      timestamp: timestampValue,
    );
  }

  DeviceVitalsEntity toEntity() {
    return DeviceVitalsEntity(
      deviceId: deviceId,
      timestamp: timestamp,
      thermalValue: thermalValue,
      batteryLevel: batteryLevel,
      memoryUsage: memoryUsage,
    );
  }

  static int clampInt(int value, {required int min, required int max}) {
    if (value < min) return min;
    if (value > max) return max;
    return value;
  }

  static double clampDouble(
    double value, {
    required double min,
    required double max,
  }) {
    if (value < min) return min;
    if (value > max) return max;
    return value;
  }
}
