import 'package:rider_app/models/trip_history_model.dart';

class TripState {
  final List<TripHistoryModel> tripHistory;
  final bool isLoading;
  final String? errorMessage;

  const TripState({
    this.tripHistory = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  TripState copyWith({
    List<TripHistoryModel>? tripHistory,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) => TripState(
    tripHistory:  tripHistory  ?? this.tripHistory,
    isLoading:    isLoading    ?? this.isLoading,
    errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
  );
}