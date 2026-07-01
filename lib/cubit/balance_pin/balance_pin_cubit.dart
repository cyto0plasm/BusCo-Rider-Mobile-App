import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rider_app/repositories/balance_pin_repo.dart';
import 'balance_pin_state.dart';

class BalancePinCubit extends Cubit<BalancePinState> {
  BalancePinCubit(this._repo) : super(const PinChecking());

  final BalancePinRepository _repo;

Future<void> checkStatus(String profileId) async {
    emit(const PinChecking());
    try {
      final exists = await _repo.hasPin(profileId);
      if (isClosed) return;
      emit(exists ? const PinLocked() : const PinNotSet());
    } catch (e) {
      if (isClosed) return;
      emit(PinError(e.toString()));
    }
  }

  Future<void> unlock(String profileId, String pin) async {
    emit(const PinChecking());
    try {
      final ok = await _repo.verifyPin(profileId, pin);
      if (isClosed) return;
      if (ok) {
        emit(const PinUnlocked());
      } else {
        emit(const PinError('Incorrect PIN'));
      }
    } catch (e) {
      if (isClosed) return;
      emit(PinError(e.toString()));
    }
  }

  Future<void> setPin(String profileId, String pin) async {
    emit(const PinChecking());
    try {
      await _repo.setPin(profileId, pin);
      if (isClosed) return;
      emit(const PinUnlocked());
    } catch (e) {
      if (isClosed) return;
      emit(PinError(e.toString()));
    }
  }
  void relock() => emit(const PinLocked());
}