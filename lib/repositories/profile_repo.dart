import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileException implements Exception {
  const ProfileException(this.message);
  final String message;

  @override
  String toString() => message;
}

class ProfileRepository {
  final _db = Supabase.instance.client;

  Future<void> updateName(String userId, String name) =>
      _run(() => _db.from('profiles').update({'name': name}).eq('id', userId));

  Future<void> updateEmail(String email) =>
      _run(() => _db.auth.updateUser(UserAttributes(email: email)));

  Future<void> updatePhone(String userId, String phone) =>
      _run(() => _db.from('profiles').update({'phone': phone}).eq('id', userId));

  Future<void> updateFavoriteBus(String userId, String bus) =>
      _run(() => _db
          .from('profiles')
          .update({'favorite_bus': bus}).eq('id', userId));

  Future<String> uploadAvatar(
    String userId,
    String path,
    List<int> bytes,
  ) =>
      _run(() async {
        final ext = path.split('.').last;
        final filePath = 'avatars/$userId.$ext';

        await _db.storage.from('avatars').uploadBinary(
              filePath,
              Uint8List.fromList(bytes),
              fileOptions: const FileOptions(upsert: true),
            );

        return _db.storage.from('avatars').getPublicUrl(filePath);
      });

  // ─── Core error handler (single source of truth) ─────────────────────────

  Future<T> _run<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on AuthApiException catch (e) {
      throw ProfileException(_mapAuth(e.message));
    } on PostgrestException catch (e) {
      throw ProfileException(_mapDb(e.message));
    } on StorageException catch (e) {
      throw ProfileException(_mapStorage(e.message));
    } catch (_) {
      throw const ProfileException('Something went wrong. Try again.');
    }
  }

  String _mapAuth(String m) {
    if (m.contains('email')) return 'This email is already in use.';
    return 'Authentication error. Please sign in again.';
  }

  String _mapDb(String m) {
    if (m.contains('violates')) return 'Invalid value. Check input.';
    return 'Could not save changes.';
  }

  String _mapStorage(String m) {
    if (m.contains('size')) return 'Image too large.';
    return 'Upload failed.';
  }
}