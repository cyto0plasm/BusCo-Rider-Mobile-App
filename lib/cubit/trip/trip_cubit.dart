import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rider_app/cubit/trip/trip_state.dart';
import 'package:rider_app/models/passenger_model.dart';
import 'package:rider_app/repositories/trip_repo.dart';

export 'trip_state.dart';

class TripCubit extends Cubit<TripState> {
  final TripRepository _repo;

  TripCubit(this._repo) : super(const TripState());

  Future<void> loadTodaysTrips(PassengerModel passenger) async {
    if (!passenger.hasLegacyLink) return;
    emit(state.copyWith(isLoading: true));
    try {
      final trips = await _repo.getTripHistory(passenger, limit: 10);
      final today = DateTime.now().toUtc();
      final todaysTrips = trips.where((t) =>
        t.boardedAt.year  == today.year &&
        t.boardedAt.month == today.month &&
        t.boardedAt.day   == today.day,
      ).toList();
      emit(state.copyWith(tripHistory: todaysTrips, isLoading: false));
    } catch (e) {
      debugPrint('❌ loadTodaysTrips error: $e');
      emit(state.copyWith(isLoading: false));
    }
  }

  Future<void> loadAllTrips(PassengerModel passenger, {int limit = 20, int offset = 0}) async {
    if (!passenger.hasLegacyLink) return;
    emit(state.copyWith(isLoading: true));
    try {
      final trips = await _repo.getTripHistory(passenger, limit: limit, offset: offset);
      emit(state.copyWith(tripHistory: trips, isLoading: false));
    } catch (e) {
      debugPrint('❌ loadAllTrips error: $e');
      emit(state.copyWith(isLoading: false));
    }
  }


//trip history pagination
  Future<void> loadMoreTrips(
  PassengerModel passenger, {
  int limit = 15,
  int offset = 0,
}) async {
  if (!passenger.hasLegacyLink) return;
  try {
    final more = await _repo.getTripHistory(
      passenger,
      limit: limit,
      offset: offset,
    );
    emit(state.copyWith(
      tripHistory: [...state.tripHistory, ...more],
    ));
  } catch (e) {
    debugPrint('❌ loadMoreTrips error: $e');
  }
}
}