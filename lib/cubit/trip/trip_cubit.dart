import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rider_app/models/passenger_model.dart';
import 'package:rider_app/models/trip_history_model.dart';
import 'package:rider_app/repositories/trip_repo.dart';
import 'trip_state.dart';

class TripCubit extends Cubit<TripState> {
  final TripRepository _repo;
final TripHistoryModel? selectedTrip;
final bool isLoadingTrip;
final String? error;

  TripCubit(this._repo, {this.selectedTrip, required this.isLoadingTrip, this.error}) : super(const TripState());

  Future<void> loadAllTrips(
    PassengerModel passenger, {
    int limit = 20,
    int offset = 0,
  }) async {
    if (!passenger.hasLegacyLink) return;

    emit(state.copyWith(isLoading: true));

    try {
      final trips = await _repo.getTripHistory(
        passenger,
        limit: limit,
        offset: offset,
      );

      emit(state.copyWith(
        tripHistory: trips,
        isLoading: false,
        hasMore: trips.length == limit,
      ));
    } catch (e) {
      debugPrint('loadAllTrips error: $e');
      emit(state.copyWith(isLoading: false));
    }
  }

  Future<void> loadMoreTrips(
    PassengerModel passenger, {
    int limit = 15,
  }) async {
    if (!passenger.hasLegacyLink) return;
    if (!state.hasMore || state.isLoading) return;

    emit(state.copyWith(isLoading: true));

    try {
      final more = await _repo.getTripHistory(
        passenger,
        limit: limit,
        offset: state.tripHistory.length,
      );

      emit(state.copyWith(
        tripHistory: [...state.tripHistory, ...more],
        isLoading: false,
        hasMore: more.length == limit,
      ));
    } catch (e) {
      debugPrint('loadMoreTrips error: $e');
      emit(state.copyWith(isLoading: false));
    }
  }

  List<TripHistoryModel> get todayTrips {
  final now = DateTime.now();

  return state.tripHistory.where((t) {
    final d = t.boardedAt.toLocal();
    return d.year == now.year &&
        d.month == now.month &&
        d.day == now.day;
  }).toList();
}

Future<void> getTripById(int tripId) async {
  emit(state.copyWith(isLoading: true));

  try {
    final trip = await _repo.getTripById(tripId);

    emit(state.copyWith(
      selectedTrip: trip,
      isLoading: false,
    ));
  } catch (e) {
    emit(state.copyWith(
      isLoading: false,
    ));
  }
}
}