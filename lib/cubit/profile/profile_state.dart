import 'package:rider_app/models/card_model.dart';
import 'package:rider_app/models/user_model.dart';

class ProfileState {
  final UserModel user;
  final CardModel? card;

  final bool isProfileLoading;
  final bool isCardLoading;

  final bool isImageUploading;
  final bool isSaving;

  final String? errorMessage;
  final String? successMessage;

  final String? localImagePath;

  ProfileState({
    required this.user,
    this.card,

    this.isProfileLoading = false,
    this.isCardLoading = false,

    this.isImageUploading = false,
    this.isSaving = false,

    this.errorMessage,
    this.successMessage,

    this.localImagePath,
  });

  /// UI helper (safe + consistent)
  String? get profilePicture =>
      localImagePath ?? user.avatarUrl;

  ProfileState copyWith({
    UserModel? user,
    CardModel? card,

    bool? isProfileLoading,
    bool? isCardLoading,
    bool? isImageUploading,
    bool? isSaving,

    String? errorMessage,
    String? successMessage,
    String? localImagePath,

    bool clearError = false,
    bool clearSuccess = false,
  }) {
    return ProfileState(
      user: user ?? this.user,
      card: card ?? this.card,

      isProfileLoading: isProfileLoading ?? this.isProfileLoading,
      isCardLoading: isCardLoading ?? this.isCardLoading,

      isImageUploading: isImageUploading ?? this.isImageUploading,
      isSaving: isSaving ?? this.isSaving,

      errorMessage:
          clearError ? null : (errorMessage ?? this.errorMessage),

      successMessage:
          clearSuccess ? null : (successMessage ?? this.successMessage),

      localImagePath: localImagePath ?? this.localImagePath,
    );
  }
}