import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/network/api_client.dart';
import 'features/vitals/data/datasources/device_vitals_platform_datasource.dart';
import 'features/vitals/domain/repositories/vitals_repository.dart';
import 'features/vitals/data/repositories/device_vitals_repository_impl.dart';
import 'features/vitals/data/datasources/vitals_remote_datasource.dart';
import 'features/vitals/data/network/network_info_impl.dart';
import 'features/vitals/data/repositories/vitals_repository_impl.dart';
import 'features/vitals/domain/usecases/get_current_vitals_use_case.dart';
import 'features/vitals/presentation/shell/home_shell.dart';
import 'features/vitals/presentation/bloc/device_vitals_cubit.dart';
import 'features/vitals/presentation/bloc/vitals_submit_cubit.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final apiClient = ApiClient();
  final remote = VitalsRemoteDataSource(apiClient);
  final networkInfo = NetworkInfoImpl();
  // Provide as interface type for Clean Architecture
  final VitalsRepository repo = VitalsRepositoryImpl(remote, networkInfo);
  final deviceVitalsDataSource = DeviceVitalsPlatformDataSource();
  final deviceVitalsRepository =
      DeviceVitalsRepositoryImpl(dataSource: deviceVitalsDataSource);
  final getCurrentVitalsUseCase = GetCurrentVitalsUseCase(
    deviceVitalsRepository,
  );
  runApp(
    MyApp(
      repo: repo,
      getCurrentVitalsUseCase: getCurrentVitalsUseCase,
    ),
  );
}

class MyApp extends StatelessWidget {
  final VitalsRepository repo;
  final GetCurrentVitalsUseCase getCurrentVitalsUseCase;

  const MyApp({
    super.key,
    required this.repo,
    required this.getCurrentVitalsUseCase,
  });

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<VitalsRepository>.value(
      value: repo,
      child: MultiBlocProvider(
        providers: [
          // Keep this so Dashboard can call "Log Status" later without rewiring.
          BlocProvider(create: (_) => VitalsSubmitCubit(repo)),
          BlocProvider(
            create: (_) => DeviceVitalsCubit(getCurrentVitalsUseCase),
          ),
        ],
        child: const MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Device Vital Monitor',
          home: HomeShell(),
        ),
      ),
    );
  }
}
