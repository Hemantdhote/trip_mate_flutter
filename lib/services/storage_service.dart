import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';

import 'firebase_service.dart';

class StorageService {
  FirebaseStorage get _storage => FirebaseStorage.instance;

  Future<String> uploadFile({
    required File file,
    required String storagePath,
  }) async {
    FirebaseService.ensureInitialized();
    final ref = _storage.ref().child(storagePath);
    final task = await ref.putFile(file);
    return task.ref.getDownloadURL();
  }

  Future<String> uploadProfileImage({
    required String userId,
    required File file,
  }) {
    return uploadFile(
      file: file,
      storagePath: 'users/$userId/profile.jpg',
    );
  }

  Future<String> uploadTripImage({
    required String userId,
    required String tripId,
    required File file,
  }) {
    return uploadFile(
      file: file,
      storagePath: 'users/$userId/trips/$tripId.jpg',
    );
  }

  Future<void> deleteByUrl(String downloadUrl) async {
    if (downloadUrl.isEmpty) return;
    FirebaseService.ensureInitialized();
    await _storage.refFromURL(downloadUrl).delete();
  }
}
