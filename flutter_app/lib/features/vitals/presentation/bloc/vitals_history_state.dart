// lib/features/vitals/presentation/history/vitals_history_state.dart
import 'package:equatable/equatable.dart';

import '../../domain/entities/vital_entity.dart';
import '../../domain/entities/vitals_analytics_entity.dart';

abstract class VitalsHistoryState extends Equatable {
  const VitalsHistoryState();

  @override
  List<Object?> get props => [];
}
/// Initial state before any action has taken place.
class VitalsHistoryInitial extends VitalsHistoryState {
  const VitalsHistoryInitial();
}
/// State indicating that vitals history is being loaded.
class VitalsHistoryLoading extends VitalsHistoryState {
  const VitalsHistoryLoading();
}
/// State indicating that the vitals history is empty.
class VitalsHistoryEmpty extends VitalsHistoryState {
  final VitalsAnalyticsEntity? analytics;
  const VitalsHistoryEmpty({this.analytics});

  @override
  List<Object?> get props => [analytics];
}
/// State indicating that vitals history has been successfully loaded.
class VitalsHistoryLoaded extends VitalsHistoryState {
  final List<VitalEntity> items;
  final VitalsAnalyticsEntity? analytics;
  const VitalsHistoryLoaded(this.items, {this.analytics});

  @override
  List<Object?> get props => [items, analytics];
}
/// State indicating an error occurred while loading vitals history.
class VitalsHistoryError extends VitalsHistoryState {
  final String message;
  const VitalsHistoryError(this.message);

  @override
  List<Object?> get props => [message];
}
