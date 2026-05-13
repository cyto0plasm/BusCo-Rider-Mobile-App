import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rider_app/models/trip_history_model.dart';
import 'package:rider_app/repositories/trip_repo.dart';
import 'trip_state.dart';

class TripCubit extends Cubit<TripState> {
  TripCubit(this._repo) : super(const TripInitial());

  final TripRepository _repo;

  TripLoaded get _loaded => state as TripLoaded;
  bool get _isLoading => state is TripLoading;

  Future<void> loadAllTrips({int limit = 20, int offset = 0}) async {
  debugPrint("🔥 loadAllTrips CALLED");

  emit(const TripLoading());

  try {
    final trips = await _repo.getTripHistory(
      limit: limit,
      offset: offset,
    );

    debugPrint("🔥 trips loaded: ${trips.length}");

    emit(TripLoaded(
      tripHistory: trips,
      hasMore: trips.length == limit,
    ));
  } catch (e) {
    debugPrint("🔥 ERROR: $e");
    emit(TripError(e.toString()));
  }
}

  Future<void> loadMoreTrips({
    int limit = 15,
  }) async {
    if (_isLoading) return;
    if (state is! TripLoaded) return;
    if (!_loaded.hasMore) return;

    final current = _loaded;
    emit(const TripLoading());

    try {
      final more = await _repo.getTripHistory(
        limit: limit,
        offset: current.tripHistory.length,
      );

      emit(current.copyWith(
        tripHistory: [...current.tripHistory, ...more],
        hasMore: more.length == limit,
      ));
    } catch (e) {
      debugPrint('loadMoreTrips error: $e');
      emit(TripError(e.toString()));
    }
  }

  Future<void> getTripById(int tripId) async {
    if (state is! TripLoaded) return;

    final current = _loaded;
    emit(const TripLoading());

    try {
      final trip = await _repo.getTripById(tripId);

      if (trip == null) {
        emit(const TripError('Trip not found'));
        return;
      }

      emit(current.copyWith(selectedTrip: trip));
    } catch (e) {
      debugPrint('getTripById error: $e');
      emit(TripError(e.toString()));
    }
  }

  List<TripHistoryModel> get todayTrips {
    if (state is! TripLoaded) return [];

    final now = DateTime.now();

    return _loaded.tripHistory.where((t) {
      final d = t.boardedAt.toLocal();
      return d.year == now.year &&
          d.month == now.month &&
          d.day == now.day;
    }).toList();
  }
}