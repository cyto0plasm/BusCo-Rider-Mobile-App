import 'package:rider_app/models/trip_history_model.dart';

class TripState {
  final List<TripHistoryModel> tripHistory;
  final TripHistoryModel? selectedTrip;
  final bool isLoading;
  final bool hasMore;

  const TripState({
    this.tripHistory = const [],
    this.selectedTrip,
    this.isLoading = false,
    this.hasMore = true,
  });

  TripState copyWith({
    List<TripHistoryModel>? tripHistory,
    TripHistoryModel? selectedTrip,
    bool? isLoading,
    bool? hasMore,
  }) {
    return TripState(
      tripHistory: tripHistory ?? this.tripHistory,
      selectedTrip: selectedTrip ?? this.selectedTrip,
      isLoading: isLoading ?? this.isLoading,
      hasMore: hasMore ?? this.hasMore,
    );
  }
}