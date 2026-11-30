import 'package:get/get.dart';

import '../models/user_model.dart';
import '../services/firebase_auth_service.dart';
import '../services/firestore_service.dart';

class ProfileController extends GetxController {
  final FirestoreService _firestoreService = FirestoreService();
  final FirebaseAuthService _authService = FirebaseAuthService();

  final user = Rxn<UserModel>();
  final isLoading = false.obs;
  final error = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadProfile();
  }

  Future<void> loadProfile() async {
    try {
      isLoading.value = true;
      error.value = '';

      final userId = await _authService.getCurrentUserId();
      if (userId == null) {
        return;
      }

      final profile = await _firestoreService.getUserProfile(userId);
      if (profile != null) {
        user.value = profile;
      } else {
        final fbUser = _authService.currentUser;
        if (fbUser != null) {
          user.value = _authService.toUserModel(fbUser);
        }
      }
    } catch (err) {
      error.value = 'Unable to load profile details.';
      final fbUser = _authService.currentUser;
      if (fbUser != null) {
        user.value = _authService.toUserModel(fbUser);
      }
    } finally {
      isLoading.value = false;
    }
  }
}
