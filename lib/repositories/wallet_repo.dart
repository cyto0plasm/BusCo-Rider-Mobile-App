import 'package:rider_app/services/wallet_service.dart';

class WalletRepository {
  const WalletRepository(this._service);
  final WalletService _service;

  Future<void> topUp(String profileId, double amount) =>
      _service.topUp(profileId, amount);
}