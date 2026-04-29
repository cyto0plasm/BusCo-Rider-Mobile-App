import 'package:rider_app/models/bus_model.dart';

class BusState {
  final List<BusModel> buses;
  final BusModel? preferredBus;
  final bool isLoading;
  final String? errorMessage;

  const BusState({
    this.buses = const [],
    this.preferredBus,
    this.isLoading = false,
    this.errorMessage,
  });

  BusState copyWith({
    List<BusModel>? buses,
    BusModel? preferredBus,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) => BusState(
    buses:        buses        ?? this.buses,
    preferredBus: preferredBus ?? this.preferredBus,
    isLoading:    isLoading    ?? this.isLoading,
    errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
  );
}