import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rider_app/cubit/location/location_state.dart';
import 'package:rider_app/repositories/location_repository.dart';
import 'package:rider_app/services/location_service.dart';

class LocationCubit extends Cubit<LocationState> {
  LocationCubit(this._repo) : super(const LocationState()) {
    _init();
  }

  final LocationRepository _repo;
  StreamSubscription<LocationData>? _sub;

 Future<void> _init() async {
  debugPrint('🌍 LocationCubit._init() STARTED');
  emit(state.copyWith(loading: true, clearError: true));
  try {
    debugPrint('🌍 calling getCurrentLocation...');
    final data = await _repo.getCurrentLocation();
    debugPrint('🌍 got location: ${data.lat}, ${data.lng}');

    debugPrint('🚌 calling refreshNearbyBuses directly...');
    final buses = await _repo.refreshNearbyBuses(data.lat, data.lng);
    debugPrint('🚌 refreshNearbyBuses returned ${buses.length} buses');

    emit(LocationState(
      lat: data.lat,
      lng: data.lng,
      address: null,
      nearbyBuses: buses,
      loading: false,
    ));
    debugPrint('✅ LocationCubit emitted final state (address skipped for this test)');
  } catch (e, st) {
    debugPrint('🔴 LocationCubit init -> $e');
    debugPrint('🔴 STACK: $st');
    emit(state.copyWith(loading: false, error: LocationError.timeout));
  }
  _startStream();
}
  void _startStream() {
    _sub = _repo.getLocationStream().listen(
      (data) async {
        // user moved 50m+ — re-fetch address + buses for new position
        final (address, buses) = await _repo.getLocationDetails(data.lat, data.lng);
        emit(LocationState(
          lat: data.lat,
          lng: data.lng,
          address: address,
          nearbyBuses: buses,
          loading: false,
        ));
      },
      onError: (e) => debugPrint('🔴 location stream error: $e'),
    );
  }

  // called by the 10s poll timer — refreshes buses without re-requesting GPS
  Future<void> refreshNearbyBuses() async {
    if (state.lat == null) return;
    debugPrint('🚌 POLLING nearbyBuses with lat=${state.lat}, lng=${state.lng}');
    final buses = await _repo.refreshNearbyBuses(state.lat!, state.lng!);
    debugPrint('🚌 POLL RESULT: ${buses.length} buses');
    emit(state.copyWith(nearbyBuses: buses));
  }

  // keep for pull-to-refresh
  Future<void> loadLocation({bool force = false}) async {
    if (state.loading) return;
    if (state.lat != null && !force) return;
    emit(state.copyWith(loading: true, clearError: true));
    try {
      final data = await _repo.getCurrentLocation();
      final (address, buses) = await _repo.getLocationDetails(data.lat, data.lng);
      emit(LocationState(
        lat: data.lat, lng: data.lng,
        address: address, nearbyBuses: buses, loading: false,
      ));
    } catch (e) {
      emit(state.copyWith(loading: false, error: LocationError.timeout));
    }
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}