import 'package:rider_app/models/trip_history_model.dart';

sealed class TripState {
  const TripState();
}

class TripInitial extends TripState {
  const TripInitial();
}

class TripLoading extends TripState {
  const TripLoading();
}

class TripLoaded extends TripState {
  final List<TripHistoryModel> tripHistory;
  final TripHistoryModel? selectedTrip;
  final bool hasMore;

  const TripLoaded({
    this.tripHistory = const [],
    this.selectedTrip,
    this.hasMore = true,
  });

  // ✅ MOVED HERE (clean + correct place)
  List<TripHistoryModel> get todayTrips {
    final now = DateTime.now();

    return tripHistory.where((t) {
      final d = t.boardedAt.toLocal();
      return d.year == now.year &&
          d.month == now.month &&
          d.day == now.day;
    }).toList();
  }

  TripLoaded copyWith({
    List<TripHistoryModel>? tripHistory,
    TripHistoryModel? selectedTrip,
    bool clearSelectedTrip = false,
    bool? hasMore,
  }) {
    return TripLoaded(
      tripHistory: tripHistory ?? this.tripHistory,
      selectedTrip: clearSelectedTrip
          ? null
          : (selectedTrip ?? this.selectedTrip),
      hasMore: hasMore ?? this.hasMore,
    );
  }
}

class TripError extends TripState {
  final String message;
  const TripError(this.message);
}