import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rider_app/cubit/main/loader_cubit.dart';
import 'package:rider_app/cubit/wallet/wallet_state.dart';
import 'package:rider_app/repositories/wallet_repo.dart';

export 'wallet_state.dart';

class WalletCubit extends Cubit<WalletState> {
  final WalletRepository _repo;
  final LoaderCubit _loader;

  WalletCubit(this._repo, this._loader) : super(const WalletState());

  Future<void> topUp(String profileId, double amount) async {
    _loader.show();
    try {
      await _repo.topUp(profileId, amount);
      emit(state.copyWith(successMessage: 'Balance updated'));
    } catch (e) {
      debugPrint('❌ topUp error: $e');
      emit(state.copyWith(errorMessage: 'Top-up failed'));
    } finally {
      _loader.hide();
    }
  }
}