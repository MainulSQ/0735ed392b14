import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

import '../../domain/entities/vital_entity.dart';
import '../../domain/repositories/vitals_repository.dart';

part 'vitals_submit_state.dart';

class VitalsSubmitCubit extends Cubit<VitalsSubmitState> {
  final VitalsRepository repository;

  VitalsSubmitCubit(this.repository) : super(VitalsSubmitInitial());

  Future<void> submit(VitalEntity vital) async {
    emit(VitalsSubmitLoading());

    try {
      await repository.submitVitals(vital);
      emit(VitalsSubmitSuccess());
    } catch (e) {
      emit(VitalsSubmitFailure('Failed to submit vitals'));
    }
  }
}
