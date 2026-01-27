part of 'device_vitals_cubit.dart';

abstract class DeviceVitalsState extends Equatable {
  const DeviceVitalsState();

  @override
  List<Object?> get props => [];
}
/// Initial state before any action has taken place.
class DeviceVitalsInitial extends DeviceVitalsState {
  const DeviceVitalsInitial();
}
/// State indicating that device vitals are being loaded.
class DeviceVitalsLoading extends DeviceVitalsState {
  const DeviceVitalsLoading();
}
/// State indicating that device vitals have been successfully loaded.
class DeviceVitalsLoaded extends DeviceVitalsState {
  final DeviceVitalsEntity vitals;

  const DeviceVitalsLoaded(this.vitals);

  @override
  List<Object?> get props => [vitals];
}
/// State indicating an error occurred while loading device vitals.
class DeviceVitalsError extends DeviceVitalsState {
  final String message;

  const DeviceVitalsError(this.message);

  @override
  List<Object?> get props => [message];
}
