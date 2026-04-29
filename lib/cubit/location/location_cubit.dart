import 'package:flutter_bloc/flutter_bloc.dart';
import '../../repositories/location_repository.dart';
import 'location_state.dart';

class LocationCubit extends Cubit<LocationState> {
  final LocationRepository repo;

  LocationCubit(this.repo)
      : super(const LocationState());

  Future<void> loadLocation() async {
    emit(state.copyWith(loading: true, error: null));

    try {
      final data = await repo.getCurrentLocation();

      emit(LocationState(
        lat: data.lat,
        lng: data.lng,
        address: data.address,
        loading: false,
      ));
    } catch (e) {
      emit(state.copyWith(
        loading: false,
        error: e.toString(),
      ));
    }
  }
}