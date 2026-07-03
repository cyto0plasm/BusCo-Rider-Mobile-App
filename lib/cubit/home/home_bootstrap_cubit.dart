import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum HomeBootstrapState {
  idle,
  loading,
  done,
}
class HomeBootstrapCubit extends Cubit<HomeBootstrapState> {
  HomeBootstrapCubit({
    required this.trips,
    required this.activeTrip,
    required this.profile,
    required this.notifications, // NEW
  }) : super(HomeBootstrapState.idle);

  final Future<void> Function() trips;
  final Future<void> Function() activeTrip;
  final Future<void> Function() profile;
  final Future<void> Function() notifications; // NEW

  Future<void> load() async {
    emit(HomeBootstrapState.loading);
    await Future.wait([trips(), activeTrip(), profile()]);
    await notifications(); // NEW — load + subscribe, after profile is ready
    emit(HomeBootstrapState.done);
  }

  Future<void> refresh() async => load();
}