import 'package:rider_app/models/passenger_model.dart';
import 'package:rider_app/services/profile_service.dart';

class ProfileRepository {
  const ProfileRepository(this._service);

  final ProfileService _service;

  Future<PassengerModel> getProfile(String profileId) =>
      _service.getProfile(profileId);

  Future<String> updateAvatarFlow(String profileId, String path) async {
    final compressed = await _service.compressImage(path);
    final url = await _service.uploadAvatar(profileId, compressed);
    await _service.updateUserAvatar(profileId, url);
    return url;
  }

  Future<void> updateName(String profileId, String name) =>
      _service.updateName(profileId, name);

  Future<void> updatePhone(String profileId, String phone) =>
      _service.updatePhone(profileId, phone);

  Future<void> updateEmail(String email) =>
      _service.updateEmail(email);

  Future<void> updatePushToken(String profileId, String token) =>
      _service.updatePushToken(profileId, token);


  Future<void> linkProfileToUser(String profileId, int legacyUserId) =>
      _service.linkProfileToUser(profileId, legacyUserId);



}