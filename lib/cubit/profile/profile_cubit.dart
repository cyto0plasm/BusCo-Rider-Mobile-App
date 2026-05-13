import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';

import 'package:rider_app/cubit/main/loader_cubit.dart';
import 'package:rider_app/cubit/profile/profile_state.dart';
import 'package:rider_app/models/bus_model.dart';
import 'package:rider_app/models/passenger_model.dart';
import 'package:rider_app/repositories/profile_repo.dart';
import 'package:rider_app/services/auth_service.dart';
import 'package:rider_app/services/card_service.dart';

class ProfileCubit extends Cubit<ProfileState> {
  final ImagePicker _picker = ImagePicker();

  final AuthService      authService;
  final ProfileRepository _repo;
  final CardService      _cardService;
  final LoaderCubit      _loader;

  ProfileCubit(
    this.authService,
    this._repo,
    this._cardService,
    this._loader,
  ) : super(
          ProfileState(
            user: const PassengerModel(
              profileId: '',
              name:      '',
              email:     '',
              phone:     '',
            ), tripHistory: [], isTripsLoading: false,
          ),
        );
void clearMessages() {
  emit(state.copyWith(
    successMessage: null,
    errorMessage: null,
  ));
}
  // ───────────────── LOAD PROFILE ─────────────────

 Future<void> loadProfile() async {
  emit(state.copyWith(isProfileLoading: true));

  try {
    final authUser = authService.currentUser;
    if (authUser == null) throw Exception('Not authenticated');

    final profile = await _repo.getProfile(authUser.profileId);

    emit(state.copyWith(
      user: profile,
      isProfileLoading: false,
      clearError: true,
    ));
  } catch (e) {
    debugPrint('❌ loadProfile error: $e');
    emit(state.copyWith(
      isProfileLoading: false,
      errorMessage: 'Failed to load profile',
    ));
  }
}
  // ───────────────── LOAD CARD ─────────────────

 Future<void> loadCard() async {
  emit(state.copyWith(isCardLoading: true));

  try {
    //  use cached auth user — not state which may not be loaded yet
    final authUser = authService.currentUser;
    if (authUser == null) throw Exception('Not authenticated');

    final card = await _cardService.fetchUserCard(authUser.profileId);

    emit(state.copyWith(
      card: card,
      isCardLoading: false,
    ));
  } catch (e) {
    debugPrint('❌ loadCard error: $e');
    emit(state.copyWith(
      isCardLoading: false,
      errorMessage: 'Failed to load card',
    ));
  }
}

  // ───────────────── UPDATE IMAGE ─────────────────

  Future<void> updateProfileImage(ImageSource source) async {
    try {
      final authUser = authService.currentUser;
      if (authUser == null) throw Exception('User not logged in');

      final picked = await _picker.pickImage(
        source: source,
        imageQuality: 90,
      );
      if (picked == null) return;

      final cropped = await ImageCropper().cropImage(
        sourcePath: picked.path,
        compressQuality: 70,
        aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'Crop Image',
            toolbarColor: Colors.black,
            toolbarWidgetColor: Colors.white,
            lockAspectRatio: true,
          ),
          IOSUiSettings(title: 'Crop Image'),
        ],
      );
      if (cropped == null) return;

      _loader.show();

      // instant UI preview
      emit(state.copyWith(localImagePath: cropped.path));

      final url = await _repo.updateAvatarFlow(authUser.profileId, cropped.path);

      PaintingBinding.instance.imageCache.clear();

      emit(state.copyWith(
        user: state.user.copyWith(avatarUrl: url),
        clearLocalImage: true,
        successMessage: 'Profile updated',
      ));
    } catch (e) {
      debugPrint('❌ updateProfileImage error: $e');
      emit(state.copyWith(errorMessage: 'Upload failed'));
    } finally {
      _loader.hide();
    }
  }

  // ───────────────── FIELD UPDATES ─────────────────

  Future<void> updateName(String name) => _saveField(
        call:    () => _repo.updateName(state.user.profileId, name),
        updated: state.user.copyWith(name: name),
      );

  Future<void> updatePhone(String phone) => _saveField(
        call:    () => _repo.updatePhone(state.user.profileId, phone),
        updated: state.user.copyWith(phone: phone),
      );

  Future<void> updateEmail(String email) async {
    _loader.show();
    try {
      await _repo.updateEmail(email);
      emit(state.copyWith(
        successMessage: 'Confirmation sent to $email. Check inbox.',
      ));
    } catch (e) {
      debugPrint('❌ updateEmail error: $e');
      emit(state.copyWith(errorMessage: 'Something went wrong'));
    } finally {
      _loader.hide();
    }
  }

  // ───────────────── SHARED SAVE ─────────────────

  Future<void> _saveField({
    required Future<void> Function() call,
    required PassengerModel updated,
  }) async {
    _loader.show();
    try {
      await call();
      emit(state.copyWith(
        user: updated,
        successMessage: 'Updated successfully',
      ));
    } catch (e) {
      debugPrint('❌ _saveField error: $e');
      emit(state.copyWith(errorMessage: 'Update failed'));
    } finally {
      _loader.hide();
    }
  }



}