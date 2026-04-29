import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:rider_app/models/passenger_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileException implements Exception {
  final String message;
  const ProfileException(this.message);

  @override
  String toString() => message;
}

class ProfileService {
  final SupabaseClient _db = Supabase.instance.client;

  // Queries vw_passenger — returns profile + wallet in one call
  Future<PassengerModel> getProfile(String profileId) async {
    try {
      final data = await _db
          .from('vw_passenger')
          .select()
          .eq('profile_id', profileId)
          .maybeSingle();

      if (data == null) {
        throw ProfileException('Profile not found for id: $profileId');
      }

      return PassengerModel.fromJson(data);
    } on PostgrestException catch (e) {
      debugPrint('❌ Postgrest error: ${e.message} | code: ${e.code}');
      throw ProfileException(e.message);
    } catch (e, st) {
      debugPrint('❌ Unknown error: $e\n$st');
      rethrow;
    }
  }


  Future<String> uploadAvatar(String profileId, List<int> bytes) async {
    final filePath = '$profileId/avatar';

    await _db.storage.from('avatars').uploadBinary(
      filePath,
      Uint8List.fromList(bytes),
      fileOptions: const FileOptions(upsert: true, contentType: 'image/jpeg'),
    );

    final publicUrl = _db.storage.from('avatars').getPublicUrl(filePath);
    return '$publicUrl?t=${DateTime.now().millisecondsSinceEpoch}';
  }

  Future<List<int>> compressImage(String path) async {
    final result = await FlutterImageCompress.compressWithFile(
      path,
      format: CompressFormat.jpeg,
      quality: 80,
    );
    return result ?? [];
  }

  Future<void> updateUserAvatar(String profileId, String url) async {
    await _db.from('profiles').update({'avatar_url': url}).eq('id', profileId);
  }

  Future<void> updateName(String profileId, String name) async {
    await _db.from('profiles').update({'name': name}).eq('id', profileId);
  }

  Future<void> updatePhone(String profileId, String phone) async {
    await _db.from('profiles').update({'phone': phone}).eq('id', profileId);
  }

  Future<void> updatePushToken(String profileId, String token) async {
    await _db
        .from('profiles')
        .update({'token_mobile': token})
        .eq('id', profileId);
  }

  Future<void> updateEmail(String email) async {
    try {
      await _db.auth.updateUser(UserAttributes(email: email));
    } on AuthApiException catch (e) {
      throw ProfileException(e.message);
    } catch (_) {
      throw const ProfileException('Email update failed');
    }
  }

  /// Links an existing users row to a profile — call once on first sign-in
  Future<void> linkProfileToUser(String profileId, int legacyUserId) async {
    try {
      await _db
          .from('users')
          .update({'profile_id': profileId})
          .eq('user_id', legacyUserId);
    } on PostgrestException catch (e) {
      throw ProfileException(e.message);
    }
  }




}
