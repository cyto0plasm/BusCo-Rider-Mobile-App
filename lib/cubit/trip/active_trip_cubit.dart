import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rider_app/cubit/trip/active_trip_state.dart';
import 'package:rider_app/models/active_trip_model.dart';
import 'package:rider_app/repositories/trip_repo.dart';
import 'package:geolocator/geolocator.dart';


class ActiveTripCubit extends Cubit<ActiveTripState> {
  ActiveTripCubit(this._repo)
      : super(const ActiveTripInitial());
bool _loading = false;

  final TripRepository _repo;

  Future<void> loadActiveTrip() async {
  if (_loading) return;
  _loading = true;

  debugPrint('🟡 LOAD ACTIVE TRIP START');

  emit(const ActiveTripLoading());

  try {
    final cached = await _repo.getCachedActiveTrip();

    debugPrint('📦 CACHED TRIP => $cached');

    if (cached != null) {
      debugPrint('🟢 EMIT CACHED ACTIVE TRIP');
      emit(ActiveTripLoaded(cached));
    }

    debugPrint('🌐 FETCHING ACTIVE TRIP FROM DB');

    final fresh = await _repo.getActiveTrip();

    debugPrint('🧾 DB ACTIVE TRIP RESULT => $fresh');

    if (fresh == null) {
      debugPrint('🔴 NO ACTIVE TRIP FOUND IN DB');
      await _repo.clearCachedActiveTrip();
      emit(const NoActiveTrip());
      return;
    }

    debugPrint('🟢 ACTIVE TRIP FOUND => CACHING + EMITTING');

    await _repo.cacheActiveTrip(fresh);
    emit(ActiveTripLoaded(fresh));
  } catch (e) {
    debugPrint('❌ ACTIVE TRIP ERROR => $e');
    emit(ActiveTripError(e.toString()));
  } finally {
    _loading = false;
    debugPrint('🏁 LOAD ACTIVE TRIP END');
  }
}
Future<void> alight({
  required int historyId,
  double? exitLat,
  double? exitLng,
}) async {
  emit(const ActiveTripLoading());

  try {
    double? lat = exitLat;
    double? lng = exitLng;

    // try to get GPS if not provided
    if (lat == null || lng == null) {
      try {
        final permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.whileInUse ||
            permission == LocationPermission.always) {
          final pos = await Geolocator.getCurrentPosition(
            desiredAccuracy: LocationAccuracy.high,
            timeLimit: const Duration(seconds: 5),
          );
          lat = pos.latitude;
          lng = pos.longitude;
        }
      } catch (_) {
        // GPS failed, proceed without coords
      }
    }

    final res = await _repo.alightPassenger(
      historyId: historyId,
      exitLat: lat,
      exitLng: lng,
    );

    if (!res.success) {
      emit(ActiveTripError(res.message ?? 'Failed to alight'));
      return;
    }

    await _repo.clearCachedActiveTrip();
    emit(TripAlighted(res.message ?? 'Trip ended successfully'));
    emit(const NoActiveTrip());
  } catch (e) {
    emit(ActiveTripError(e.toString()));
  }
}
  void clearTrip() {
    emit(const NoActiveTrip());
  }
}