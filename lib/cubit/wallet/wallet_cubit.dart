import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rider_app/cubit/main/loader_cubit.dart';
import 'package:rider_app/repositories/wallet_repo.dart';
import 'wallet_state.dart';

class WalletCubit extends Cubit<WalletState> {
  WalletCubit(this._repo, LoaderCubit loaderCubit) : super(const WalletIdle());

  final WalletRepository _repo;

  Future<void> load() async {
    emit(const WalletLoading());
    try {
      final data = await _repo.getWallet();
      emit(WalletLoaded(data));
    } catch (e) {
      emit(WalletError(e.toString()));
    }
  }

  void refresh() => load();

  Future<void> topUp(String profileId, double amount) async {
    emit(const WalletLoading());
    try {
      await _repo.topUp(profileId, amount);
      emit(const WalletSuccess('Balance updated'));
      // reload so balance reflects the top-up
      await load();
    } catch (e) {
      emit(WalletError(e.toString()));
    }
  }
}