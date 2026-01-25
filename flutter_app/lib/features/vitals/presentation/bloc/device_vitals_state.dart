part of 'device_vitals_cubit.dart';

abstract class DeviceVitalsState extends Equatable {
  const DeviceVitalsState();

  @override
  List<Object?> get props => [];
}

class DeviceVitalsInitial extends DeviceVitalsState {
  const DeviceVitalsInitial();
}

class DeviceVitalsLoading extends DeviceVitalsState {
  const DeviceVitalsLoading();
}

class DeviceVitalsLoaded extends DeviceVitalsState {
  final DeviceVitalsEntity vitals;

  const DeviceVitalsLoaded(this.vitals);

  @override
  List<Object?> get props => [vitals];
}

class DeviceVitalsError extends DeviceVitalsState {
  final String message;

  const DeviceVitalsError(this.message);

  @override
  List<Object?> get props => [message];
}
