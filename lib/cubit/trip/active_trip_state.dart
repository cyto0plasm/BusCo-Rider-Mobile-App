import 'package:equatable/equatable.dart';
import 'package:rider_app/models/active_trip_model.dart';

sealed class ActiveTripState extends Equatable {
  const ActiveTripState();

  @override
  List<Object?> get props => [];
}

final class ActiveTripInitial extends ActiveTripState {
  const ActiveTripInitial();
}

final class ActiveTripLoading extends ActiveTripState {
  const ActiveTripLoading();
}

final class NoActiveTrip extends ActiveTripState {
  final String? message;

  const NoActiveTrip({this.message});

  @override
  List<Object?> get props => [message];
}

final class ActiveTripLoaded extends ActiveTripState {
  final ActiveTripModel trip;

  const ActiveTripLoaded(this.trip);

  @override
  List<Object?> get props => [trip];
}

final class TripAlighted extends ActiveTripState {
  final String message;

  const TripAlighted(this.message);

  @override
  List<Object?> get props => [message];
}

final class ActiveTripError extends ActiveTripState {
  final String message;

  const ActiveTripError(this.message);

  @override
  List<Object?> get props => [message];
}