import 'package:rider_app/services/balance_pin_service.dart';

class BalancePinRepository {
  const BalancePinRepository(this._service);
  final BalancePinService _service;

  Future<bool> hasPin(String profileId) => _service.hasPin(profileId);

  Future<void> setPin(String profileId, String pin) =>
      _service.setPin(profileId, pin);

  Future<bool> verifyPin(String profileId, String pin) =>
      _service.verifyPin(profileId, pin);
}