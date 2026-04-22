// import 'package:flutter/material.dart';
// import '../models/transaction_model.dart';
// import '../models/user_model.dart';

// class WalletController extends ChangeNotifier {
//   User _user;
//   bool _isTransferLoading = false;
//   bool _transferSuccess = false;
//   String? _transferError;

//   WalletController(this._user);

//   double get balance => _user.walletBalance;
//   bool get isTransferLoading => _isTransferLoading;
//   bool get transferSuccess => _transferSuccess;
//   String? get transferError => _transferError;

//   final List<Transaction> _transactions = [
//     Transaction(type: TransactionType.debit, description: 'Bus Trip · Line 22', time: 'Today, 08:15 AM', amount: 7.50),
//     Transaction(type: TransactionType.debit, description: 'Bus Trip · Line 8', time: 'Today, 12:30 PM', amount: 6.00),
//     Transaction(type: TransactionType.credit, description: 'Top Up · Fawry', time: 'Yesterday, 09:00 AM', amount: 100.00),
//     Transaction(type: TransactionType.debit, description: 'Transfer to Sarah M.', time: 'Yesterday, 02:00 PM', amount: 30.00),
//     Transaction(type: TransactionType.credit, description: 'Received from Omar K.', time: '20 Feb, 11:00 AM', amount: 50.00),
//   ];

//   List<Transaction> get transactions => List.unmodifiable(_transactions);

//   double get totalSpentToday => _transactions
//       .where((t) => !t.isCredit && t.time.contains('Today'))
//       .fold(0.0, (sum, t) => sum + t.amount);

//   int get tripsTodayCount => _transactions
//       .where((t) => !t.isCredit && t.description.contains('Bus Trip') && t.time.contains('Today'))
//       .length;

//   void topUp(double amount) {
//     // _user.walletBalance += amount;
//     _transactions.insert(
//       0,
//       Transaction(type: TransactionType.credit, description: 'Top Up', time: 'Just now', amount: amount),
//     );
//     notifyListeners();
//   }

//   Future<bool> transfer({required String recipient, required double amount, String? note}) async {
//     if (amount <= 0 || amount > _user.walletBalance) {
//       _transferError = 'Insufficient balance or invalid amount.';
//       notifyListeners();
//       return false;
//     }

//     _isTransferLoading = true;
//     _transferError = null;
//     notifyListeners();

//     await Future.delayed(const Duration(milliseconds: 900));

//     // _user.walletBalance -= amount;
//     _transactions.insert(
//       0,
//       Transaction(type: TransactionType.debit, description: 'Transfer to $recipient', time: 'Just now', amount: amount),
//     );

//     _isTransferLoading = false;
//     _transferSuccess = true;
//     notifyListeners();
//     return true;
//   }

//   void resetTransfer() {
//     _transferSuccess = false;
//     _transferError = null;
//     notifyListeners();
//   }
// }
