import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rider_app/cubit/bus/bus_state.dart';
import 'package:rider_app/repositories/bus_repo.dart';

export 'bus_state.dart';

class BusCubit extends Cubit<BusState> {
  final BusRepository _repo;

  BusCubit(this._repo) : super(const BusState());

  Future<void> loadAllBuses() async {
    emit(state.copyWith(isLoading: true));
    try {
      final buses = await _repo.getAllBuses();
      emit(state.copyWith(buses: buses, isLoading: false));
    } catch (e) {
      debugPrint('❌ loadAllBuses error: $e');
      emit(state.copyWith(isLoading: false, errorMessage: 'Failed to load buses'));
    }
  }

  Future<void> loadPreferredBus(int busId) async {
    try {
      final bus = await _repo.getBusById(busId);
      emit(state.copyWith(preferredBus: bus));
    } catch (e) {
      debugPrint('❌ loadPreferredBus error: $e');
    }
  }

  Future<void> updatePreferredBus(String profileId, int busId) async {
    try {
      await _repo.updatePreferredBus(profileId, busId);
      final bus = await _repo.getBusById(busId);
      emit(state.copyWith(preferredBus: bus));
    } catch (e) {
      debugPrint('❌ updatePreferredBus error: $e');
      emit(state.copyWith(errorMessage: 'Failed to update favourite bus'));
    }
  }
}