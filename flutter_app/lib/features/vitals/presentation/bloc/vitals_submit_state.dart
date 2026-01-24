part of 'vitals_submit_cubit.dart';

abstract class VitalsSubmitState extends Equatable {
  @override
  List<Object?> get props => [];
}

class VitalsSubmitInitial extends VitalsSubmitState {}

class VitalsSubmitLoading extends VitalsSubmitState {}

class VitalsSubmitSuccess extends VitalsSubmitState {}

class VitalsSubmitFailure extends VitalsSubmitState {
  final String message;

  VitalsSubmitFailure(this.message);

  @override
  List<Object?> get props => [message];
}
