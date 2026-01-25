import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_app/features/vitals/data/datasources/device_vitals_platform_datasource.dart';
import 'package:flutter_app/features/vitals/data/models/device_vitals_model.dart';
import 'package:flutter_app/features/vitals/data/repositories/device_vitals_repository_impl.dart';

class FakeDeviceVitalsPlatformDataSource
    extends DeviceVitalsPlatformDataSource {
  final DeviceVitalsModel model;

  FakeDeviceVitalsPlatformDataSource(this.model)
    : super(channel: const MethodChannel('device_vitals'));

  @override
  Future<DeviceVitalsModel> getVitals() async {
    return model;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const MethodChannel channel = MethodChannel('device_vitals');
  final DeviceVitalsPlatformDataSource dataSource =
      DeviceVitalsPlatformDataSource(channel: channel);

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          if (call.method == 'getVitals') {
            return <String, dynamic>{
              'device_id': 'device-xyz',
              'thermal_value': 10,
              'battery_level': -5,
              'memory_usage': 150,
              'timestamp': '2026-01-25T10:52:04.451Z',
            };
          }
          return null;
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('DeviceVitalsPlatformDataSource clamps values', () async {
    final model = await dataSource.getVitals();

    expect(model.deviceId, 'device-xyz');
    expect(model.thermalValue, 3);
    expect(model.batteryLevel, 0);
    expect(model.memoryUsage, 100);
    expect(model.timestamp, '2026-01-25T10:52:04.451Z');
  });

  test('DeviceVitalsPlatformDataSource surfaces PlatformException', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          throw PlatformException(code: 'UNAVAILABLE', message: 'native error');
        });

    expect(dataSource.getVitals, throwsA(isA<PlatformException>()));
  });

  test('DeviceVitalsPlatformDataSource errors on missing device_id', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          return <String, dynamic>{
            'thermal_value': 1,
            'battery_level': 50,
            'memory_usage': 40,
            'timestamp': '2026-01-25T10:52:04.451Z',
          };
        });

    expect(dataSource.getVitals, throwsA(isA<PlatformException>()));
  });

  test('DeviceVitalsRepositoryImpl uses deviceId from model', () async {
    final model = DeviceVitalsModel(
      deviceId: 'device-abc',
      thermalValue: 2,
      batteryLevel: 70,
      memoryUsage: 40,
      timestamp: '2026-01-25T10:52:04.451Z',
    );
    final dataSource = FakeDeviceVitalsPlatformDataSource(model);
    final repo = DeviceVitalsRepositoryImpl(dataSource: dataSource);

    final entity = await repo.getCurrentVitals();

    expect(entity.deviceId, 'device-abc');
    expect(entity.thermalValue, 2);
    expect(entity.batteryLevel, 70);
    expect(entity.memoryUsage, 40);
  });
}
