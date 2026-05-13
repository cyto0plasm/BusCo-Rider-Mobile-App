import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rider_app/cubit/location/location_state.dart';
import 'package:rider_app/repositories/location_repository.dart';

class LocationCubit extends Cubit<LocationState> {
  final LocationRepository repo;

  LocationCubit(this.repo) : super(const LocationState());

  Future<void> loadLocation() async {
      if (state.loading || state.lat != null) return;

  print("STEP 1: loadLocation called");

  emit(state.copyWith(loading: true, error: null));

  try {
    print("STEP 2: Getting GPS...");
    final data = await repo.getCurrentLocation();
    print("STEP 3: GPS SUCCESS → ${data.lat}, ${data.lng}");

    print("STEP 4: Fetching nearby stops...");
    final stops = await repo.getNearbyStops(data.lat, data.lng);
    print("STEP 5: STOPS SUCCESS → count: ${stops.length}");

    emit(LocationState(
      lat: data.lat,
      lng: data.lng,
      address: data.address,
      nearbyStops: stops,
      loading: false,
    ));
  } catch (e) {
    print("❌ ERROR IN CUBIT: $e");

    emit(state.copyWith(
      loading: false,
      error: e.toString(),
    ));
  }
}
}