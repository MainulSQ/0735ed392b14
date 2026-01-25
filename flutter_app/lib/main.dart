import 'package:flutter/material.dart';
import 'package:flutter_app/features/vitals/data/network/network_info_impl.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/network/api_client.dart';
import 'features/vitals/data/datasources/vitals_remote_datasource.dart';
import 'features/vitals/data/repositories/vitals_repository_impl.dart';
import 'features/vitals/presentation/bloc/vitals_submit_cubit.dart';
import 'features/vitals/presentation/pages/vitals_submit_page.dart';

void main() {
  final apiClient = ApiClient();
  final remote = VitalsRemoteDataSource(apiClient);
  final networkInfo = NetworkInfoImpl();
  final repo = VitalsRepositoryImpl(remote, networkInfo);

  runApp(MyApp(repo: repo));
}

class MyApp extends StatelessWidget {
  final VitalsRepositoryImpl repo;

  const MyApp({super.key, required this.repo});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Optimizely Assignment',
      home: BlocProvider(
        create: (_) => VitalsSubmitCubit(repo),
        child: const VitalsSubmitPage(),
      ),
    );
  }
}
