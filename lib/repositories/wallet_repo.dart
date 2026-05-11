import 'package:rider_app/services/wallet_service.dart';

class WalletRepository {
  const WalletRepository(this._service);
  final WalletService _service;

  Future<void> topUp(String profileId, double amount) =>
      _service.topUp(profileId, amount);

  Future<WalletData> getWallet() async {
    final res = await _service.getWallet();
    return WalletData.fromMap(res);
  }
}

class WalletData {
  final double balance;
  final String currency;
  final List<WalletTransaction> transactions;

  const WalletData({
    required this.balance,
    required this.currency,
    required this.transactions,
  });

  factory WalletData.fromMap(Map<String, dynamic> map) {
    final txList = map['transactions'] as List? ?? [];
    return WalletData(
      balance: (map['balance'] as num?)?.toDouble() ?? 0,
      currency: map['currency']?.toString() ?? 'EGP',
      transactions: txList
          .map((e) => WalletTransaction.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList(),
    );
  }
}

class WalletTransaction {
  final int historyId;
  final int tripId;
  final double fare;
  final String status;
  final DateTime boardedAt;
  final String paymentMethod;

  const WalletTransaction({
    required this.historyId,
    required this.tripId,
    required this.fare,
    required this.status,
    required this.boardedAt,
    required this.paymentMethod,
  });

 factory WalletTransaction.fromMap(Map<String, dynamic> map) {
  return WalletTransaction(
    historyId: (map['history_id'] as num?)?.toInt() ?? 0,
    tripId: (map['trip_id'] as num?)?.toInt() ?? 0,
    fare: (map['fare'] as num?)?.toDouble() ?? 0,
    status: map['status']?.toString() ?? '',
    boardedAt: map['boarded_at'] != null
        ? DateTime.parse(map['boarded_at'].toString())
        : DateTime.now(),
    paymentMethod: map['payment_method']?.toString() ?? 'wallet',
  );
}
}