import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rider_app/cubit/profile/profile_cubit.dart';
import 'package:rider_app/cubit/wallet/wallet_cubit.dart';
import 'package:rider_app/repositories/transfer_repo.dart';
import 'transfer_state.dart';

class TransferCubit extends Cubit<TransferState> {
  TransferCubit(this._repo, this._walletCubit, this._profileCubit)
      : super(const TransferIdle());

  final TransferRepository _repo;
  final WalletCubit _walletCubit;
  final ProfileCubit _profileCubit;

  Future<void> loadHistory() async {
    emit(const TransferLoading());
    try {
      final transfers = await _repo.getMyTransfers();
      emit(TransferHistoryLoaded(transfers));
    } catch (e) {
      emit(TransferError(e.toString()));
    }
  }

  Future<void> send({required String toPhone, required double amount}) async {
    emit(const TransferSending());
    try {
      final res = await _repo.send(toPhone: toPhone, amount: amount);
      final newBalance = (res['sender_new_balance'] as num?)?.toDouble() ?? 0;
      emit(TransferSuccess(newBalance: newBalance, amount: amount));

      // Refresh balance + history, mirroring WalletCubit.topUp's refresh pattern
      await _walletCubit.load();
      await _profileCubit.loadProfile();
      await loadHistory();
    } catch (e) {
      emit(TransferError(e.toString()));
    }
  }

  Future<void> loadDetail(int transferId) async {
  emit(const TransferDetailLoading());
  try {
    final t = await _repo.getDetail(transferId);
    emit(TransferDetailLoaded(t));
  } catch (e) {
    emit(TransferError(e.toString()));
  }
}
}