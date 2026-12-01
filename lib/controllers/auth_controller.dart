import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

import '../models/user_model.dart';
import '../services/firebase_auth_service.dart';
import '../services/firestore_service.dart';
import '../utils/snackbar_helper.dart';

class AuthController extends GetxController {
  final FirebaseAuthService authService = FirebaseAuthService();
  final FirestoreService firestoreService = FirestoreService();

  RxBool isLoading = false.obs;
  RxBool obscurePassword = true.obs;
  RxString error = ''.obs;

  void togglePasswordVisibility() {
    obscurePassword.value = !obscurePassword.value;
  }

  Future<void> saveUserProfile(
    User user, {
    String? name,
    String? email,
  }) async {
    try {
      UserModel userModel = UserModel(
        id: user.uid,
        name: name ?? user.displayName ?? 'Traveller',
        email: email ?? user.email ?? '',
        photoUrl: user.photoURL ?? '',
        createdAt: DateTime.now(),
      );
      await firestoreService.saveUserProfile(userModel);
    } catch (_) {}
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    try {
      isLoading.value = true;
      error.value = '';

      UserCredential result = await authService.login(
        email: email,
        password: password,
      );

      if (result.user != null) {
        await saveUserProfile(result.user!, email: email.trim());
        return true;
      }

      error.value = 'Unable to log in. Please try again.';
      AppSnackbar.showError(error.value);
      return false;
    } on FirebaseAuthException catch (e) {
      error.value = e.message ?? 'Login failed.';
      AppSnackbar.showError(error.value);
      return false;
    } catch (e) {
      error.value = 'Something went wrong. Please try again.';
      AppSnackbar.showError(error.value);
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

      UserCredential result = await authService.signUp(
        email: email,
        password: password,
        displayName: name,
      );

      if (result.user != null) {
        await saveUserProfile(
          result.user!,
          name: name.trim(),
          email: email.trim(),
        );
        AppSnackbar.showSuccess('Account created successfully.');
        return true;
      }

      error.value = 'Unable to create account. Please try again.';
      AppSnackbar.showError(error.value);
      return false;
    } on FirebaseAuthException catch (e) {
      error.value = e.message ?? 'Signup failed.';
      AppSnackbar.showError(error.value);
      return false;
    } catch (e) {
      error.value = 'Something went wrong. Please try again.';
      AppSnackbar.showError(error.value);
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> loginWithGoogle() async {
    try {
      isLoading.value = true;
      error.value = '';

      UserCredential? result = await authService.signInWithGoogle();

      if (result != null && result.user != null) {
        await saveUserProfile(result.user!);
        return true;
      }

      error.value = 'Google sign in was cancelled.';
      AppSnackbar.showError(error.value);
      return false;
    } on FirebaseAuthException catch (e) {
      error.value = e.message ?? 'Google login failed.';
      AppSnackbar.showError(error.value);
      return false;
    } catch (e) {
      error.value = 'Google sign in failed. Please try again.';
      AppSnackbar.showError(error.value);
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    try {
      await authService.logout();
    } catch (e) {
      error.value = 'Unable to log out right now.';
      AppSnackbar.showError(error.value);
    }
  }
}
