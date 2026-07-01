import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rider_app/cubit/main/loader_cubit.dart';
import 'package:rider_app/cubit/profile/profile_cubit.dart';
import 'package:rider_app/repositories/wallet_repo.dart';
import 'wallet_state.dart';

class WalletCubit extends Cubit<WalletState> {
  WalletCubit(this._repo, LoaderCubit loaderCubit, this._profileCubit)
      : super(const WalletIdle());

  final WalletRepository _repo;
  final ProfileCubit _profileCubit;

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
      await load(); // refresh WalletCubit's own state
      await _profileCubit.loadProfile(); // refresh the balance BalanceCard reads
      emit(const WalletSuccess('Balance updated'));
    } catch (e) {
      emit(WalletError(e.toString()));
    }
  }
}