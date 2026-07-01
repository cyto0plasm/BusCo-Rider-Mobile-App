import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rider_app/cubit/bus/bus_state.dart';
import 'package:rider_app/repositories/bus_repo.dart';

export 'bus_state.dart';

class BusCubit extends Cubit<BusState> {
  final BusRepository _repo;

  BusCubit(this._repo) : super(const BusInitial());

  Future<void> init() async {
    emit(const BusLoading());
    try {
      final preferred = await _repo.getPreferredBus();
      emit(BusLoaded(preferredBus: preferred));
    } catch (e) {
      debugPrint('❌ init error: $e');
      emit(const BusLoaded());
    }
  }

  Future<void> loadAllBuses() async {
    final current = state is BusLoaded ? state as BusLoaded : const BusLoaded();
    try {
      final buses = await _repo.getAllBuses();
      emit(current.copyWith(buses: buses));
    } catch (e) {
      debugPrint('❌ loadAllBuses error: $e');
      emit(const BusError('Failed to load buses'));
    }
  }

  Future<void> loadRiddenBuses() async {
    final current = state is BusLoaded ? state as BusLoaded : const BusLoaded();
    try {
      final ridden = await _repo.getRiddenBuses();
      emit(current.copyWith(riddenBuses: ridden));
    } catch (e) {
      debugPrint('❌ loadRiddenBuses error: $e');
    }
  }

  Future<void> setPreferredBus(int busId) async {
    final current = state is BusLoaded ? state as BusLoaded : const BusLoaded();
    try {
      await _repo.setPreferredBus(busId);
      final bus = await _repo.getBusById(busId);
      emit(current.copyWith(preferredBus: bus));
    } catch (e) {
      debugPrint('❌ setPreferredBus error: $e');
      emit(BusError(e.toString()));
    }
  }
}