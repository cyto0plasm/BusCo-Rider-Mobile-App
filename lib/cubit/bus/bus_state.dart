import 'package:rider_app/models/bus_model.dart';

sealed class BusState {
  const BusState();
}

class BusInitial extends BusState {
  const BusInitial();
}

class BusLoading extends BusState {
  const BusLoading();
}

class BusLoaded extends BusState {
  final List<BusModel> buses;
  final List<BusModel> riddenBuses;
  final BusModel? preferredBus;

  const BusLoaded({
    this.buses = const [],
    this.riddenBuses = const [],
    this.preferredBus,
  });

  BusLoaded copyWith({
    List<BusModel>? buses,
    List<BusModel>? riddenBuses,
    BusModel? preferredBus,
    bool clearPreferred = false,
  }) => BusLoaded(
    buses:        buses        ?? this.buses,
    riddenBuses:  riddenBuses  ?? this.riddenBuses,
    preferredBus: clearPreferred ? null : (preferredBus ?? this.preferredBus),
  );
}

class BusError extends BusState {
  final String message;
  const BusError(this.message);
}