part of 'vitals_submit_cubit.dart';

abstract class VitalsSubmitState extends Equatable {
  @override
  List<Object?> get props => [];
}

class VitalsSubmitInitial extends VitalsSubmitState {}

class VitalsSubmitLoading extends VitalsSubmitState {}

class VitalsSubmitSuccess extends VitalsSubmitState {}

class VitalsSubmitQueued extends VitalsSubmitState {
  final String message;

  VitalsSubmitQueued(this.message);

  @override
  List<Object?> get props => [message];
}

class VitalsSyncSuccess extends VitalsSubmitState {
  final int syncedCount;

  VitalsSyncSuccess(this.syncedCount);

  @override
  List<Object?> get props => [syncedCount];
}

class VitalsSyncFailure extends VitalsSubmitState {
  final String message;

  VitalsSyncFailure(this.message);

  @override
  List<Object?> get props => [message];
}

class VitalsSubmitFailure extends VitalsSubmitState {
  final String message;

  VitalsSubmitFailure(this.message);

  @override
  List<Object?> get props => [message];
}
