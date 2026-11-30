import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../models/user_model.dart';
import '../services/firebase_auth_service.dart';
import '../services/firestore_service.dart';
import '../utils/snackbar_helper.dart';

class AuthController extends GetxController {
  final FirebaseAuthService _authService = FirebaseAuthService();
  final FirestoreService _firestoreService = FirestoreService();

  final isLoading = false.obs;
  final obscurePassword = true.obs;
  final error = ''.obs;

  void togglePasswordVisibility() {
    obscurePassword.value = !obscurePassword.value;
  }

  Future<void> _syncUserProfileSafely(
    UserModel userModel, {
    bool onlyIfMissing = false,
  }) async {
    try {
      if (onlyIfMissing) {
        final existing = await _firestoreService.getUserProfile(userModel.id);
        if (existing != null) return;
      }
      await _firestoreService.saveUserProfile(userModel);
    } catch (e) {
      debugPrint('Firestore profile sync warning: $e');
    }
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    try {
      isLoading.value = true;
      error.value = '';

      final credential = await _authService.login(
        email: email,
        password: password,
      );

      final fbUser = credential.user;
      if (fbUser != null) {
        await _syncUserProfileSafely(
          _authService.toUserModel(fbUser, fallbackEmail: email.trim()),
          onlyIfMissing: true,
        );
        return true;
      }

      error.value = 'Unable to log in right now. Please try again.';
      AppSnackbar.showError(error.value);
      return false;
    } on FirebaseAuthException catch (e) {
      debugPrint('FirebaseAuth login error [${e.code}]: ${e.message}');
      error.value = _friendlyAuthError(e.code, e.message);
      AppSnackbar.showError(error.value);
      return false;
    } on StateError catch (e) {
      error.value = e.message;
      AppSnackbar.showError(error.value);
      return false;
    } catch (err) {
      debugPrint('Login unexpected error: $err');
      error.value = err.toString();
      AppSnackbar.showError('Unable to log in right now. Please try again.');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> signup({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      isLoading.value = true;
      error.value = '';

      final credential = await _authService.signUp(
        email: email,
        password: password,
        displayName: name,
      );

      final fbUser = credential.user;
      if (fbUser != null) {
        final userModel = _authService.toUserModel(
          fbUser,
          fallbackName: name.trim(),
          fallbackEmail: email.trim(),
        );
        await _syncUserProfileSafely(userModel);
        AppSnackbar.showSuccess('Account created successfully.');
        return true;
      }

      error.value = 'Unable to create account. Please try again.';
      AppSnackbar.showError(error.value);
      return false;
    } on FirebaseAuthException catch (e) {
      debugPrint('FirebaseAuth signup error [${e.code}]: ${e.message}');
      error.value = _friendlyAuthError(e.code, e.message);
      AppSnackbar.showError(error.value);
      return false;
    } on StateError catch (e) {
      error.value = e.message;
      AppSnackbar.showError(error.value);
      return false;
    } catch (err) {
      debugPrint('Signup unexpected error: $err');
      error.value = err.toString();
      AppSnackbar.showError('Unable to create account. Please try again.');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> loginWithGoogle() async {
    try {
      isLoading.value = true;
      error.value = '';

      final credential = await _authService.signInWithGoogle();
      final fbUser = credential?.user;
      if (fbUser != null) {
        await _syncUserProfileSafely(
          _authService.toUserModel(fbUser),
          onlyIfMissing: true,
        );
        return true;
      }

      error.value = 'Google sign in did not complete. Please try again.';
      AppSnackbar.showError(error.value);
      return false;
    } on FirebaseAuthException catch (e) {
      debugPrint('FirebaseAuth Google error [${e.code}]: ${e.message}');
      error.value = _friendlyAuthError(e.code, e.message);
      AppSnackbar.showError(error.value);
      return false;
    } on StateError catch (e) {
      error.value = e.message;
      AppSnackbar.showError(error.value);
      return false;
    } catch (err) {
      debugPrint('Google sign-in error: $err');
      error.value = err.toString();
      AppSnackbar.showError(
        'Google sign in did not complete. Please try again.',
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    try {
      await _authService.logout();
    } catch (err) {
      error.value = err.toString();
      AppSnackbar.showError('Unable to log out right now.');
    }
  }

  String _friendlyAuthError(String code, [String? rawMessage]) {
    switch (code) {
      case 'user-not-found':
      case 'invalid-credential':
        return 'Invalid email or password.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'weak-password':
        return 'Please choose a stronger password.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'operation-not-allowed':
        return 'Email/Password sign-in is not enabled in Firebase Console.';
      case 'network-request-failed':
        return 'Network error. Please check your internet connection.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait a moment and try again.';
      default:
        return rawMessage ?? 'Something went wrong. Please try again.';
    }
  }
}
