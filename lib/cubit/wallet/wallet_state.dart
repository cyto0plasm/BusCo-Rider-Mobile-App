class WalletState {
  final bool isLoading;
  final String? errorMessage;
  final String? successMessage;

  const WalletState({
    this.isLoading = false,
    this.errorMessage,
    this.successMessage,
  });

  WalletState copyWith({
    bool? isLoading,
    String? errorMessage,
    String? successMessage,
    bool clearError = false,
    bool clearSuccess = false,
  }) => WalletState(
    isLoading:      isLoading      ?? this.isLoading,
    errorMessage:   clearError  ? null : (errorMessage  ?? this.errorMessage),
    successMessage: clearSuccess ? null : (successMessage ?? this.successMessage),
  );
}