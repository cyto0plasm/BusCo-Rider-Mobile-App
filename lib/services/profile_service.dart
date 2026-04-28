import 'dart:typed_data';
import 'package:rider_app/repositories/profile_repo.dart';

class ProfileService {
  const ProfileService(this._repo);
  final ProfileRepository _repo;

  Future<void> updateName(String userId, String name) {
    return _repo.updateName(userId, name);
  }

  Future<void> updateEmail(String email) {
    return _repo.updateEmail(email);
  }

  Future<void> updatePhone(String userId, String phone) {
    return _repo.updatePhone(userId, phone);
  }

  Future<void> updateFavoriteBus(String userId, String bus) {
    return _repo.updateFavoriteBus(userId, bus);
  }

  Future<String> uploadAvatar(
    String userId,
    String path,
    List<int> bytes,
  ) {
    return _repo.uploadAvatar(userId, path, bytes);
  }
}