enum TransactionType { credit, debit }

class Transaction {
  final TransactionType type;
  final String description;
  final String time;
  final double amount;

  const Transaction({
    required this.type,
    required this.description,
    required this.time,
    required this.amount,
  });

  bool get isCredit => type == TransactionType.credit;
  double get displayAmount => isCredit ? amount : -amount;
}
