import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rider_app/cubit/trip/active_trip_state.dart';
import 'package:rider_app/models/active_trip_model.dart';
import 'package:rider_app/repositories/trip_repo.dart';

class ActiveTripCubit extends Cubit<ActiveTripState> {
  ActiveTripCubit(this._repo)
      : super(const ActiveTripInitial()) {
  }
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
  required double distanceKm,
  double? exitLat,
  double? exitLng,
}) async {
  emit(const ActiveTripLoading());

  try {
    final res = await _repo.alightPassenger(
      historyId: historyId,
      distanceKm: distanceKm,
      exitLat: exitLat,
      exitLng: exitLng,
    );

    debugPrint(
      'ALIGHT RESPONSE => ${res.success} ${res.message}',
    );

    if (!res.success) {
      emit(
        ActiveTripError(
          res.message ?? 'Failed to alight',
        ),
      );
      return;
    }

await _repo.clearCachedActiveTrip(); 

    emit(
      TripAlighted(
        res.message ?? 'Trip ended successfully',
      ),
    );

    emit(const NoActiveTrip());
  } catch (e) {
    emit(ActiveTripError(e.toString()));
  }
}

  void clearTrip() {
    emit(const NoActiveTrip());
  }
}