import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:rider_app/cubit/main/loader_cubit.dart';

import 'package:rider_app/cubit/profile/profile_state.dart';
import 'package:rider_app/models/user_model.dart';
import 'package:rider_app/services/auth_service.dart';
import 'package:rider_app/services/card_service.dart';
import 'package:rider_app/services/profile_service.dart';

class ProfileCubit extends Cubit<ProfileState> {
  final ImagePicker _picker = ImagePicker();

  final AuthService authService;
  final ProfileService _service;
  final CardService _cardService;
  final LoaderCubit _loader;

  ProfileCubit(
    this.authService,
    this._service,
    this._cardService,
    this._loader,
  ) : super(
          ProfileState(
            user: authService.currentUser ??
                const UserModel(
                  userId: "",
                  name: "",
                  email: "",
                  phone: "",
                  avatarUrl: null,
                ),
          ),
        );

  // ─── LOAD PROFILE (NO GLOBAL LOADER) ─────────────────────────

  Future<void> loadProfile() async {
    emit(state.copyWith(isProfileLoading: true));

    try {
      final authUser = authService.currentUser;

      if (authUser == null) throw Exception("Not authenticated");

      final profile = await _service.getProfile(authUser.userId);

      final mergedUser = profile.copyWith(
        email: authUser.email ?? '',
      );

      emit(state.copyWith(
        user: mergedUser,
        isProfileLoading: false,
      ));
    } catch (e) {
      debugPrint("❌ loadProfile error: $e");

      emit(state.copyWith(
        isProfileLoading: false,
        errorMessage: "Failed to load profile",
      ));
    }
  }

  // ─── LOAD CARD (NO GLOBAL LOADER) ───────────────────────────

  Future<void> loadCard() async {
    emit(state.copyWith(isCardLoading: true));

    try {
      final card =
          await _cardService.fetchUserCard(state.user.userId);

      emit(state.copyWith(
        card: card,
        isCardLoading: false,
      ));
    } catch (e) {
      debugPrint("❌ loadCard error: $e");

      emit(state.copyWith(
        isCardLoading: false,
        errorMessage: "Failed to load card",
      ));
    }
  }

  // ─── UPDATE IMAGE (GLOBAL LOADER) ───────────────────────────

  Future<void> updateProfileImage(ImageSource source) async {
    try {
      final authUser = authService.currentUser;

      if (authUser == null) {
        throw Exception("User not logged in");
      }

      final image = await _picker.pickImage(
        source: source,
        imageQuality: 70,
      );

      if (image == null) return;

      // 🔥 GLOBAL LOADER ON
      _loader.show();

      emit(state.copyWith(localImagePath: image.path));

      final bytes = await image.readAsBytes();

      final url = await _service.uploadAvatar(
        authUser.userId,
        image.path,
        bytes,
      );

      await _service.updateUserAvatar(authUser.userId, url);

      emit(state.copyWith(
        user: state.user.copyWith(avatarUrl: url),
        localImagePath: null,
        successMessage: "Profile updated",
      ));
    } catch (e) {
      debugPrint("❌ updateProfileImage error: $e");

      emit(state.copyWith(
        errorMessage: "Upload failed",
      ));
    } finally {
      // 🔥 ALWAYS HIDE
      _loader.hide();
    }
  }

  // ─── FIELD UPDATES (GLOBAL LOADER) ──────────────────────────

  Future<void> updateName(String name) => _saveField(
        call: () => _service.updateName(state.user.userId, name),
        updated: state.user.copyWith(name: name),
      );

  Future<void> updatePhone(String phone) => _saveField(
        call: () => _service.updatePhone(state.user.userId, phone),
        updated: state.user.copyWith(phone: phone),
      );

  Future<void> updateEmail(String email) async {
    _loader.show();

    try {
      await _service.updateEmail(email);

      emit(state.copyWith(
        successMessage:
            'Confirmation sent to $email. Check inbox.',
      ));
    } catch (e) {
      debugPrint("❌ updateEmail error: $e");

      emit(state.copyWith(
        errorMessage: "Something went wrong",
      ));
    } finally {
      _loader.hide();
    }
  }

  // ─── SHARED SAVE ───────────────────────────────────────────

  Future<void> _saveField({
    required Future<void> Function() call,
    required UserModel updated,
  }) async {
    _loader.show();

    try {
      await call();

      emit(state.copyWith(
        user: updated,
        successMessage: "Updated successfully",
      ));
    } catch (e) {
      debugPrint("❌ _saveField error: $e");

      emit(state.copyWith(
        errorMessage: "Update failed",
      ));
    } finally {
      _loader.hide();
    }
  }
}