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
  }) : super(HomeBootstrapState.idle);

  final Future<void> Function() trips;
  final Future<void> Function() activeTrip;
  final Future<void> Function() profile;

  Future<void> load() async {
    emit(HomeBootstrapState.loading);
    await Future.wait([trips(), activeTrip(), profile()]);
    emit(HomeBootstrapState.done);
  }

  Future<void> refresh() async => load();
}