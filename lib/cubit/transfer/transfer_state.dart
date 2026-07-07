import 'package:rider_app/models/transfer_model.dart';

sealed class TransferState {
  const TransferState();
}

class TransferIdle extends TransferState {
  const TransferIdle();
}

class TransferLoading extends TransferState {
  const TransferLoading();
}

class TransferHistoryLoaded extends TransferState {
  final List<TransferModel> transfers;
  const TransferHistoryLoaded(this.transfers);
}

class TransferSending extends TransferState {
  const TransferSending();
}

class TransferSuccess extends TransferState {
  final double newBalance;
  final double amount;
  const TransferSuccess({required this.newBalance, required this.amount});
}

class TransferError extends TransferState {
  final String message;
  const TransferError(this.message);
}

class TransferDetailLoading extends TransferState {
  const TransferDetailLoading();
}

class TransferDetailLoaded extends TransferState {
  final TransferModel transfer;
  const TransferDetailLoaded(this.transfer);
}