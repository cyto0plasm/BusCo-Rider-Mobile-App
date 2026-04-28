import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:rider_app/cubit/profile/profile_state.dart';
import 'package:rider_app/models/user_model.dart';
import 'package:rider_app/services/auth_service.dart';
import 'package:rider_app/services/profile_service.dart';
import 'package:rider_app/repositories/profile_repo.dart';

class ProfileCubit extends Cubit<ProfileState> {
  final ImagePicker _picker = ImagePicker();
  final AuthService authService;
  final ProfileService _service;

  ProfileCubit(this.authService, ProfileRepository repo)
      : _service = ProfileService(repo),
        super(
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

  // ─── Avatar ───────────────────────────────────────────────────────────────

  Future<void> updateProfileImage(ImageSource source) async {
    try {
      final image =
          await _picker.pickImage(source: source, imageQuality: 70);
      if (image == null) return;

      emit(state.copyWith(
        localImagePath: image.path,
        isImageUploading: true,
      ));

      final url = await _service.uploadAvatar(
        state.user.userId,
        image.path,
        await image.readAsBytes(),
      );

      emit(state.copyWith(
        user: state.user.copyWith(avatarUrl: url),
        isImageUploading: false,
      ));
    } on ProfileException catch (e) {
      emit(state.copyWith(
        isImageUploading: false,
        errorMessage: e.message,
      ));
    } catch (_) {
      emit(state.copyWith(
        isImageUploading: false,
        errorMessage: "Upload failed.",
      ));
    }
  }

  // ─── Field Updates ────────────────────────────────────────────────────────

  Future<void> updateName(String name) => _saveField(
        call: () => _service.updateName(state.user.userId, name),
        updated: state.user.copyWith(name: name),
      );

  Future<void> updateEmail(String email) => _saveField(
        call: () => _service.updateEmail(email),
        updated: state.user.copyWith(email: email),
      );

  Future<void> updatePhone(String phone) => _saveField(
        call: () => _service.updatePhone(state.user.userId, phone),
        updated: state.user.copyWith(phone: phone),
      );

  // ─── Core Save ────────────────────────────────────────────────────────────

  Future<void> _saveField({
    required Future<void> Function() call,
    required UserModel updated,
  }) async {
    emit(state.copyWith(isSaving: true));

    try {
      await call();

      emit(state.copyWith(
        user: updated,
        isSaving: false,
      ));
    } on ProfileException catch (e) {
      emit(state.copyWith(
        isSaving: false,
        errorMessage: e.message,
      ));
    } catch (e) {
      emit(state.copyWith(
        isSaving: false,
        errorMessage: "Something went wrong.",
      ));
    }
  }
}