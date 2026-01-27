import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_app/features/vitals/data/models/vital_model.dart';

void main() {
  group('VitalModel', () {
    test('toJson converts model to expected map', () {
      final model = VitalModel(
        deviceId: 'dev-1',
        timestamp: '2026-01-25T12:00:00.000Z',
        thermalValue: 2,
        batteryLevel: 80,
        memoryUsage: 42.5,
      );

      expect(model.toJson(), {
        'device_id': 'dev-1',
        'timestamp': '2026-01-25T12:00:00.000Z',
        'thermal_value': 2,
        'battery_level': 80,
        'memory_usage': 42.5,
      });
    });

    test('fromJson parses JSON into a model', () {
      final json = {
        'device_id': 'dev-2',
        'timestamp': '2026-01-25T12:05:00.000Z',
        'thermal_value': 3,
        'battery_level': 60,
        'memory_usage': 11.2,
      };

      final model = VitalModel.fromJson(json);

      expect(model.deviceId, 'dev-2');
      expect(model.timestamp, '2026-01-25T12:05:00.000Z');
      expect(model.thermalValue, 3);
      expect(model.batteryLevel, 60);
      expect(model.memoryUsage, 11.2);
    });

    test('fromJson uses defaults when fields are missing', () {
      final model = VitalModel.fromJson(const {});

      expect(model.deviceId, '');
      expect(model.timestamp, '');
      expect(model.thermalValue, 0);
      expect(model.batteryLevel, 0);
      expect(model.memoryUsage, 0);
    });

    test('handles special characters in deviceId', () {
      final model = VitalModel(
        deviceId: 'dev-#@/vital-01',
        timestamp: '2026-01-25T12:10:00.000Z',
        thermalValue: 1,
        batteryLevel: 90,
        memoryUsage: 20.0,
      );

      final json = model.toJson();
      final parsed = VitalModel.fromJson(json);

      expect(parsed.deviceId, 'dev-#@/vital-01');
    });
  });
}
