import 'package:flutter_bloc/flutter_bloc.dart';

enum HomeBootstrapState {
  idle,
  loading,
  done,
}
class HomeBootstrapCubit extends Cubit<HomeBootstrapState> {
  HomeBootstrapCubit({
    required this.location,
    required this.trips,
    required this.activeTrip,
  }) : super(HomeBootstrapState.idle);

  final Future<void> Function() location;
  final Future<void> Function() trips;
  final Future<void> Function() activeTrip;

  Future<void> load() async {
    emit(HomeBootstrapState.loading);

    await Future.wait([
      location(),
      trips(),
      activeTrip(),
    ]);

    emit(HomeBootstrapState.done);
  }

  Future<void> refresh() async {
    await load(); // same behavior, just semantic alias
  }
}