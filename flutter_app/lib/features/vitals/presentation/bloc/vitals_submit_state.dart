part of 'vitals_submit_cubit.dart';

abstract class VitalsSubmitState extends Equatable {
  @override
  List<Object?> get props => [];
}
/// Initial state before any action has taken place.
class VitalsSubmitInitial extends VitalsSubmitState {}
/// State indicating that a vitals submission or sync is in progress.
class VitalsSubmitLoading extends VitalsSubmitState {}
/// State indicating that vitals submission was successful.
class VitalsSubmitSuccess extends VitalsSubmitState {}
/// State indicating that vitals submission was queued for later sync.
class VitalsSubmitQueued extends VitalsSubmitState {
  final String message;

  VitalsSubmitQueued(this.message);

  @override
  List<Object?> get props => [message];
}
/// State indicating that pending vitals were successfully synchronized.
class VitalsSyncSuccess extends VitalsSubmitState {
  final int syncedCount;

  VitalsSyncSuccess(this.syncedCount);

  @override
  List<Object?> get props => [syncedCount];
}
/// State indicating that synchronization of pending vitals failed.
class VitalsSyncFailure extends VitalsSubmitState {
  final String message;

  VitalsSyncFailure(this.message);

  @override
  List<Object?> get props => [message];
}
/// State indicating that vitals submission failed.
class VitalsSubmitFailure extends VitalsSubmitState {
  final String message;

  VitalsSubmitFailure(this.message);

  @override
  List<Object?> get props => [message];
}
