import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_app/features/vitals/data/datasources/pending_vitals_local_datasource.dart';
import 'package:flutter_app/features/vitals/data/models/vital_model.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('enqueue persists and readAll returns FIFO order', () async {
    final Directory tempDir =
        await Directory.systemTemp.createTemp('pending_vitals_test');
    final dataSource = PendingVitalsLocalDataSource(
      directoryProvider: () async => tempDir,
    );

    final first = VitalModel(
      deviceId: 'dev-a',
      timestamp: '2026-01-25T10:00:00.000Z',
      thermalValue: 1,
      batteryLevel: 50,
      memoryUsage: 40,
    );
    final second = VitalModel(
      deviceId: 'dev-b',
      timestamp: '2026-01-25T10:01:00.000Z',
      thermalValue: 2,
      batteryLevel: 60,
      memoryUsage: 50,
    );

    await dataSource.enqueue(first);
    await dataSource.enqueue(second);

    final items = await dataSource.readAll();

    expect(items.length, 2);
    expect(items[0].vital.deviceId, 'dev-a');
    expect(items[1].vital.deviceId, 'dev-b');
  });
}
