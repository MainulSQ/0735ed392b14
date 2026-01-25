// lib/features/vitals/presentation/history/vitals_history_state.dart
import 'package:equatable/equatable.dart';

import '../../domain/entities/vital_entity.dart';
import '../../domain/entities/vitals_analytics_entity.dart';

abstract class VitalsHistoryState extends Equatable {
  const VitalsHistoryState();

  @override
  List<Object?> get props => [];
}

class VitalsHistoryInitial extends VitalsHistoryState {
  const VitalsHistoryInitial();
}

class VitalsHistoryLoading extends VitalsHistoryState {
  const VitalsHistoryLoading();
}

class VitalsHistoryEmpty extends VitalsHistoryState {
  final VitalsAnalyticsEntity? analytics;
  const VitalsHistoryEmpty({this.analytics});

  @override
  List<Object?> get props => [analytics];
}

class VitalsHistoryLoaded extends VitalsHistoryState {
  final List<VitalEntity> items;
  final VitalsAnalyticsEntity? analytics;
  const VitalsHistoryLoaded(this.items, {this.analytics});

  @override
  List<Object?> get props => [items, analytics];
}

class VitalsHistoryError extends VitalsHistoryState {
  final String message;
  const VitalsHistoryError(this.message);

  @override
  List<Object?> get props => [message];
}
