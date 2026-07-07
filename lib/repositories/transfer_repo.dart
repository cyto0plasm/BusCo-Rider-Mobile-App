import 'package:rider_app/services/transfer_service.dart';
import 'package:rider_app/models/transfer_model.dart';

class TransferRepository {
  const TransferRepository(this._service);
  final TransferService _service;

  /// Returns the RPC result map: success, transfer_id, amount,
  /// sender_new_balance, receiver_new_balance.
  Future<Map<String, dynamic>> send({
    required String toPhone,
    required double amount,
  }) =>
      _service.sendTransfer(toPhone: toPhone, amount: amount);

  Future<List<TransferModel>> getMyTransfers() async {
    final rows = await _service.getMyTransfers();
    return rows.map(TransferModel.fromJson).toList();
  }

  Future<TransferModel> getDetail(int transferId) async {
  final res = await _service.getTransferDetail(transferId);
  return TransferModel.fromJson(res);
}
}