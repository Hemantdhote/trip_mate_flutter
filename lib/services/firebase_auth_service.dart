import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../constants/app_constants.dart';
import '../models/user_model.dart';
import 'firebase_service.dart';

class FirebaseAuthService {
  bool _isGoogleInitialized = false;

  FirebaseAuth get _auth => FirebaseAuth.instance;

  User? get currentUser =>
      FirebaseService.isInitialized ? _auth.currentUser : null;

  Stream<User?> get authStateChanges => FirebaseService.isInitialized
      ? _auth.authStateChanges()
      : const Stream<User?>.empty();

  Future<void> _ensureGoogleInitialized() async {
    if (_isGoogleInitialized) return;
    await GoogleSignIn.instance.initialize(
      serverClientId: AppConstants.googleServerClientId,
    );
    _isGoogleInitialized = true;
  }

  Future<bool> isLoggedIn() async {
    if (!FirebaseService.isInitialized) return false;
    return _auth.currentUser != null;
  }

  Future<String?> getCurrentUserId() async {
    if (!FirebaseService.isInitialized) return null;
    return _auth.currentUser?.uid;
  }

  Future<UserCredential> signUp({
    required String email,
    required String password,
    String? displayName,
  }) async {
    FirebaseService.ensureInitialized();
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    if (displayName != null &&
        displayName.trim().isNotEmpty &&
        credential.user != null) {
      await credential.user!.updateDisplayName(displayName.trim());
    }
    return credential;
  }

  Future<UserCredential> login({
    required String email,
    required String password,
  }) async {
    FirebaseService.ensureInitialized();
    return await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<UserCredential?> signInWithGoogle() async {
    FirebaseService.ensureInitialized();
    await _ensureGoogleInitialized();

    final GoogleSignInAccount account =
        await GoogleSignIn.instance.authenticate();

    final GoogleSignInAuthentication auth = account.authentication;
    final OAuthCredential credential = GoogleAuthProvider.credential(
      idToken: auth.idToken,
    );

    return await _auth.signInWithCredential(credential);
  }

  Future<void> logout() async {
    if (!FirebaseService.isInitialized) return;
    try {
      if (_isGoogleInitialized) {
        await GoogleSignIn.instance.signOut();
      }
    } catch (e) {
      debugPrint('Google SignOut Error: $e');
    }
    await _auth.signOut();
  }

  UserModel toUserModel(
    User user, {
    String? fallbackName,
    String? fallbackEmail,
  }) {
    final resolvedName = (user.displayName?.trim().isNotEmpty ?? false)
        ? user.displayName!.trim()
        : (fallbackName?.trim().isNotEmpty ?? false)
            ? fallbackName!.trim()
            : 'Traveller';

    return UserModel(
      id: user.uid,
      name: resolvedName,
      email: user.email ?? fallbackEmail ?? '',
      photoUrl: user.photoURL ?? '',
    );
  }
}
