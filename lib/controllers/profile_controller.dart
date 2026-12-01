import 'package:get/get.dart';

import '../models/user_model.dart';
import '../services/firebase_auth_service.dart';
import '../services/firestore_service.dart';

class ProfileController extends GetxController {
  final FirestoreService firestoreService = FirestoreService();
  final FirebaseAuthService authService = FirebaseAuthService();

  Rx<UserModel?> user = Rx<UserModel?>(null);
  RxBool isLoading = false.obs;
  RxString error = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadProfile();
  }

  Future<void> loadProfile() async {
    try {
      isLoading.value = true;
      error.value = '';

      String? userId = await authService.getCurrentUserId();
      if (userId == null) {
        return;
      }

      UserModel? profile = await firestoreService.getUserProfile(userId);
      if (profile != null) {
        user.value = profile;
      } else if (authService.currentUser != null) {
        user.value = authService.toUserModel(authService.currentUser!);
      }
    } catch (e) {
      error.value = 'Unable to load profile details.';
      if (authService.currentUser != null) {
        user.value = authService.toUserModel(authService.currentUser!);
      }
    } finally {
      isLoading.value = false;
    }
  }
}
