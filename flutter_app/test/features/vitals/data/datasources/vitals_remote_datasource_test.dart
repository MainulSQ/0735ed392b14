import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_app/core/errors/app_exceptions.dart';
import 'package:flutter_app/core/network/api_client.dart';
import 'package:flutter_app/features/vitals/data/datasources/vitals_remote_datasource.dart';
import 'package:flutter_app/features/vitals/data/models/vital_model.dart';
import 'package:mockito/mockito.dart';

import '../../../../test_helpers.mocks.dart';

class FakeApiClient implements ApiClient {
  @override
  final Dio dio;

  FakeApiClient(this.dio);
}

void main() {
  group('VitalsRemoteDataSource', () {
    late MockDio mockDio;
    late VitalsRemoteDataSource dataSource;

    setUp(() {
      mockDio = MockDio();
      dataSource = VitalsRemoteDataSource(FakeApiClient(mockDio));
    });

    test('submitVitals posts to /api/vitals with correct data', () async {
      final model = VitalModel(
        deviceId: 'dev-1',
        timestamp: '2026-01-25T12:00:00.000Z',
        thermalValue: 1,
        batteryLevel: 50,
        memoryUsage: 40.5,
      );

      when(
        mockDio.post(
          '/api/vitals',
          data: anyNamed('data'),
        ),
      ).thenAnswer(
        (_) async => Response(
          data: {'ok': true},
          statusCode: 201,
          requestOptions: RequestOptions(path: '/api/vitals'),
        ),
      );

      await dataSource.submitVitals(model);

      verify(
        mockDio.post(
          '/api/vitals',
          data: model.toJson(),
        ),
      ).called(1);
    });

    test('fetchVitals sends query params and parses list response', () async {
      when(
        mockDio.get(
          '/api/vitals',
          queryParameters: anyNamed('queryParameters'),
        ),
      ).thenAnswer(
        (_) async => Response(
          data: [
            {
              'device_id': 'dev-1',
              'timestamp': '2026-01-25T12:00:00.000Z',
              'thermal_value': 2,
              'battery_level': 60,
              'memory_usage': 10.0,
            },
          ],
          statusCode: 200,
          requestOptions: RequestOptions(path: '/api/vitals'),
        ),
      );

      final models = await dataSource.fetchVitals(deviceId: 'dev-1', limit: 5);

      verify(
        mockDio.get(
          '/api/vitals',
          queryParameters: {'device_id': 'dev-1', 'limit': 5},
        ),
      ).called(1);

      expect(models.length, 1);
      expect(models.first.deviceId, 'dev-1');
      expect(models.first.thermalValue, 2);
    });

    test('fetchVitals parses items list inside a map response', () async {
      when(
        mockDio.get(
          '/api/vitals',
          queryParameters: anyNamed('queryParameters'),
        ),
      ).thenAnswer(
        (_) async => Response(
          data: {
            'ok': true,
            'items': [
              {
                'device_id': 'dev-2',
                'timestamp': '2026-01-25T12:01:00.000Z',
                'thermal_value': 1,
                'battery_level': 40,
                'memory_usage': 5.5,
              },
            ],
          },
          statusCode: 200,
          requestOptions: RequestOptions(path: '/api/vitals'),
        ),
      );

      final models = await dataSource.fetchVitals(deviceId: 'dev-2');

      expect(models.length, 1);
      expect(models.first.deviceId, 'dev-2');
    });

    test('fetchVitals throws on 400 response', () async {
      when(
        mockDio.get(
          '/api/vitals',
          queryParameters: anyNamed('queryParameters'),
        ),
      ).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/api/vitals'),
          response: Response(
            statusCode: 400,
            requestOptions: RequestOptions(path: '/api/vitals'),
          ),
          type: DioExceptionType.badResponse,
        ),
      );

      expect(
        () => dataSource.fetchVitals(deviceId: 'dev-1'),
        throwsA(isA<DioException>()),
      );
    });

    test('fetchVitals throws on 500 response', () async {
      when(
        mockDio.get(
          '/api/vitals',
          queryParameters: anyNamed('queryParameters'),
        ),
      ).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/api/vitals'),
          response: Response(
            statusCode: 500,
            requestOptions: RequestOptions(path: '/api/vitals'),
          ),
          type: DioExceptionType.badResponse,
        ),
      );

      expect(
        () => dataSource.fetchVitals(deviceId: 'dev-1'),
        throwsA(isA<DioException>()),
      );
    });

    test('fetchVitals throws on connection timeout', () async {
      when(
        mockDio.get(
          '/api/vitals',
          queryParameters: anyNamed('queryParameters'),
        ),
      ).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/api/vitals'),
          type: DioExceptionType.connectionTimeout,
        ),
      );

      expect(
        () => dataSource.fetchVitals(deviceId: 'dev-1'),
        throwsA(isA<NetworkException>()),
      );
    });
  });
}
