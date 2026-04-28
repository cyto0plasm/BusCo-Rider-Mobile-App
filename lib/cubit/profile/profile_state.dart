import 'package:rider_app/models/user_model.dart';

class ProfileState {
  final UserModel user;
  
  // Operational States
  final bool isImageUploading;
  final bool isSaving; // Used for the "Save" button in modal sheets
  final String? errorMessage;
  
  // Local paths for immediate UI feedback before server sync
  final String? localImagePath;

  ProfileState({
    required this.user,
    this.isImageUploading = false,
    this.isSaving = false,
    this.errorMessage,
    this.localImagePath,
  });

  // Helper getter for the profile display
  String get profilePicture => localImagePath ?? user.avatarUrl ?? "";

  ProfileState copyWith({
    UserModel? user,
    bool? isImageUploading,
    bool? isSaving,
    String? errorMessage,
    String? localImagePath,
  }) {
    return ProfileState(
      user: user ?? this.user,
      isImageUploading: isImageUploading ?? this.isImageUploading,
      isSaving: isSaving ?? this.isSaving,
      errorMessage: errorMessage, // We usually want to clear error messages
      localImagePath: localImagePath ?? this.localImagePath,
    );
  }
}