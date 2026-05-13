sealed class ScanState {
  const ScanState();
}

class ScanIdle extends ScanState {
  const ScanIdle();
}

class ScanReady extends ScanState {
  final bool torchEnabled;
  const ScanReady({this.torchEnabled = false});
}

class ScanScanning extends ScanState {
  const ScanScanning();
}

class ScanPreview extends ScanState {
  final int tripId;
  final String message;
  final double fare;
  final double balance;

  final int? cardId;
  final String? numberBus;
  final String? numberLine;

  const ScanPreview({
    required this.tripId,
    required this.message,
    required this.fare,
    required this.balance,
    this.cardId,
    this.numberBus,
    this.numberLine,
  });
}

class ScanSuccess extends ScanState {
  final String message;
  final double fare;
  final double balance;
  final int historyId;

  final int? tripId;
  final int? cardId;
  final String? numberBus;
  final String? numberLine;

  const ScanSuccess({
    required this.message,
    required this.fare,
    required this.balance,
    required this.historyId,
    this.tripId,
    this.cardId,
    this.numberBus,
    this.numberLine,
  });
}

class ScanError extends ScanState {
  final String message;
  const ScanError(this.message);
}