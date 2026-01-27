import 'package:dio/dio.dart';
import 'package:mockito/annotations.dart';

import 'package:flutter_app/core/network/api_client.dart';
import 'package:flutter_app/features/vitals/data/datasources/pending_vitals_local_datasource.dart';
import 'package:flutter_app/features/vitals/data/datasources/vitals_remote_datasource.dart';
import 'package:flutter_app/features/vitals/data/network/network_info.dart';
import 'package:flutter_app/features/vitals/domain/repositories/vitals_repository.dart';
import 'package:flutter_app/features/vitals/domain/usecases/submit_or_queue_vital_use_case.dart';
import 'package:flutter_app/features/vitals/domain/usecases/sync_pending_vitals_use_case.dart';

@GenerateMocks([
  Dio,
  ApiClient,
  VitalsRemoteDataSource,
  NetworkInfo,
  PendingVitalsLocalDataSource,
  VitalsRepository,
  SubmitOrQueueVitalUseCase,
  SyncPendingVitalsUseCase,
])
void main() {}
