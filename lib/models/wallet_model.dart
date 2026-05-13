class WalletModel {
  final int walletId;
  final double balance;
  final String currency;
  final DateTime? lastUpdated;

  const WalletModel({
    required this.walletId,
    required this.balance,
    required this.currency,
    this.lastUpdated,
  });

  factory WalletModel.fromJson(Map<String, dynamic> j) => WalletModel(
        walletId: j['wallet_id'] as int,
        balance: (j['balance'] as num).toDouble(),
        currency: j['currency'] as String,
        lastUpdated: j['last_updated'] != null
            ? DateTime.parse(j['last_updated'] as String)
            : null,
      );
}
