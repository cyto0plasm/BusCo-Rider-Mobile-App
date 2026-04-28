import 'package:rider_app/services/profile_service.dart';

class ProfileRepository {
  const ProfileRepository(this._service);

  final ProfileService _service;

  Future<void> updateAvatarFlow(
    String userId,
    String path,
    List<int> bytes,
  ) async {
    final url = await _service.uploadAvatar(userId, path, bytes);
    await _service.updateUserAvatar(userId, url);
  }

  Future<void> updateName(String userId, String name) =>
      _service.updateName(userId, name);

  Future<void> updatePhone(String userId, String phone) =>
      _service.updatePhone(userId, phone);
}