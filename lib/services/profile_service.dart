import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:rider_app/models/user_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileException implements Exception {
  final String message;
  const ProfileException(this.message);

  @override
  String toString() => message;
}

class ProfileService {
  final SupabaseClient _db = Supabase.instance.client;

Future<UserModel> getProfile(String userId) async {
  try {
    final data = await _db
        .from('profiles')
        .select()
        .eq('id', userId)
        .maybeSingle();

    if (data == null) {
      throw ProfileException("Profile row not found for id: $userId");
    }

    return UserModel.fromJson(data);
  } on PostgrestException catch (e) {
    debugPrint("❌ Supabase Postgrest error: ${e.message}");
    debugPrint("DETAIL: ${e.details}");
    debugPrint("CODE: ${e.code}");

    throw ProfileException(e.message);
  } catch (e, st) {
    debugPrint("❌ Unknown error: $e");
    debugPrint("$st");

    rethrow;
  }
}
  Future<String> uploadAvatar(
    String userId,
    String path,
    List<int> bytes,
  ) async {
    final ext = path.split('.').last;
    final filePath = '$userId/avatar.$ext';

    await _db.storage.from('avatars').uploadBinary(
      filePath,
      Uint8List.fromList(bytes),
      fileOptions: const FileOptions(upsert: true),
    );

    return _db.storage.from('avatars').getPublicUrl(filePath);
  }

  Future<void> updateUserAvatar(String userId, String url) async {
    await _db.from('profiles').update({
      'avatar_url': url,
    }).eq('id', userId);
  }

  Future<void> updateName(String userId, String name) async {
    await _db.from('profiles').update({
      'name': name,
    }).eq('id', userId);
  }

  Future<void> updatePhone(String userId, String phone) async {
    await _db.from('profiles').update({
      'phone': phone,
    }).eq('id', userId);
  }

  Future<void> updateEmail(String email) async {
    try {
      await _db.auth.updateUser(
        UserAttributes(email: email),
      );
    } on AuthApiException catch (e) {
      throw ProfileException(e.message);
    } catch (_) {
      throw const ProfileException("Email update failed");
    }
  }
}