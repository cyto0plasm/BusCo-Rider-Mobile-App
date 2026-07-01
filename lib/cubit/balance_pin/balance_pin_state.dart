sealed class BalancePinState {
  const BalancePinState();
}

class PinChecking extends BalancePinState {
  const PinChecking();
}

class PinNotSet extends BalancePinState {
  const PinNotSet();
}

class PinLocked extends BalancePinState {
  const PinLocked();
}

class PinUnlocked extends BalancePinState {
  const PinUnlocked();
}

class PinError extends BalancePinState {
  final String message;
  const PinError(this.message);
}