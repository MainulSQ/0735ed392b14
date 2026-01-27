import 'package:equatable/equatable.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/device_vitals_entity.dart';
import '../../domain/usecases/get_current_vitals_use_case.dart';

part 'device_vitals_state.dart';

class DeviceVitalsCubit extends Cubit<DeviceVitalsState> {
  final GetCurrentVitalsUseCase getCurrentVitalsUseCase;

  DeviceVitalsCubit(this.getCurrentVitalsUseCase)
      : super(const DeviceVitalsInitial());
  /// Loads the current device vitals.
  Future<void> loadVitals() async {
    emit(const DeviceVitalsLoading());
    try {
      final vitals = await getCurrentVitalsUseCase();
      emit(DeviceVitalsLoaded(vitals));
    } on PlatformException catch (error) {
      final String message =
          error.message?.isNotEmpty == true ? error.message! : error.code;
      emit(DeviceVitalsError('Native platform error: $message'));
    } catch (error) {
      emit(const DeviceVitalsError('Failed to load device vitals'));
    }
  }
  // Refreshes the device vitals by reloading them.
  Future<void> refreshVitals() async {
    await loadVitals();
  }
}
