import 'package:rider_app/repositories/wallet_repo.dart';

sealed class WalletState {
  const WalletState();
}

class WalletIdle extends WalletState {
  const WalletIdle();
}

class WalletLoading extends WalletState {
  const WalletLoading();
}

class WalletLoaded extends WalletState {
  final WalletData data;
  const WalletLoaded(this.data);
}

class WalletSuccess extends WalletState {
  final String message;
  const WalletSuccess(this.message);
}

class WalletError extends WalletState {
  final String message;
  const WalletError(this.message);
}