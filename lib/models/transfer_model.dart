class TransferModel {
  final int transferId;
  final double amount;
  final String status;
  final DateTime createdAt;
  final String direction; // 'SENT' or 'RECEIVED'
  final String? counterpartyName;
  final String? counterpartyPhone;

  const TransferModel({
    required this.transferId,
    required this.amount,
    required this.status,
    required this.createdAt,
    required this.direction,
    this.counterpartyName,
    this.counterpartyPhone,
  });

  factory TransferModel.fromJson(Map<String, dynamic> j) => TransferModel(
        transferId: (j['transfer_id'] as num).toInt(),
        amount: (j['amount'] as num).toDouble(),
        status: j['status']?.toString() ?? 'PENDING',
        createdAt: DateTime.parse(j['created_at'].toString()),
        direction: j['direction']?.toString() ?? 'SENT',
        counterpartyName: j['counterparty_name']?.toString(),
        counterpartyPhone: j['counterparty_phone']?.toString(),
      );
}