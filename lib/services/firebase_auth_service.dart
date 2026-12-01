import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../constants/app_constants.dart';
import '../models/user_model.dart';
import 'firebase_service.dart';

class FirebaseAuthService {
  bool isGoogleInitialized = false;

  FirebaseAuth get auth => FirebaseAuth.instance;

  User? get currentUser {
    if (!FirebaseService.isInitialized) {
      return null;
    }
    return auth.currentUser;
  }

  Stream<User?> get authStateChanges {
    if (!FirebaseService.isInitialized) {
      return const Stream.empty();
    }
    return auth.authStateChanges();
  }

  Future<void> ensureGoogleInitialized() async {
    if (isGoogleInitialized) return;
    await GoogleSignIn.instance.initialize(
      serverClientId: AppConstants.googleServerClientId,
    );
    isGoogleInitialized = true;
  }

  Future<bool> isLoggedIn() async {
    if (!FirebaseService.isInitialized) {
      return false;
    }
    return auth.currentUser != null;
  }

  Future<String?> getCurrentUserId() async {
    if (!FirebaseService.isInitialized) {
      return null;
    }
    return auth.currentUser?.uid;
  }

  Future<UserCredential> signUp({
    required String email,
    required String password,
    String? displayName,
  }) async {
    FirebaseService.ensureInitialized();

    UserCredential credential = await auth.createUserWithEmailAndPassword(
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

    return await auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<UserCredential?> signInWithGoogle() async {
    FirebaseService.ensureInitialized();
    await ensureGoogleInitialized();

    GoogleSignInAccount account = await GoogleSignIn.instance.authenticate();
    GoogleSignInAuthentication googleAuth = account.authentication;

    OAuthCredential credential = GoogleAuthProvider.credential(
      idToken: googleAuth.idToken,
    );

    return await auth.signInWithCredential(credential);
  }

  Future<void> logout() async {
    if (!FirebaseService.isInitialized) return;
    try {
      if (isGoogleInitialized) {
        await GoogleSignIn.instance.signOut();
      }
    } catch (e) {
      debugPrint('Google SignOut Error: $e');
    }
    await auth.signOut();
  }

  UserModel toUserModel(
    User user, {
    String? fallbackName,
    String? fallbackEmail,
  }) {
    String name = user.displayName ?? '';
    if (name.trim().isEmpty && fallbackName != null) {
      name = fallbackName.trim();
    }
    if (name.isEmpty) {
      name = 'Traveller';
    }

    return UserModel(
      id: user.uid,
      name: name,
      email: user.email ?? fallbackEmail ?? '',
      photoUrl: user.photoURL ?? '',
    );
  }
}
