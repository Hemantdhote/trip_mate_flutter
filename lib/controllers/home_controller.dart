import 'package:get/get.dart';

import '../models/destination_model.dart';
import '../services/destination_service.dart';
import '../services/firebase_auth_service.dart';
import '../services/firestore_service.dart';
import 'explore_controller.dart';

class HomeController extends GetxController {
  final DestinationService _destinationService = DestinationService();
  final FirestoreService _firestoreService = FirestoreService();
  final FirebaseAuthService _authService = FirebaseAuthService();

  final currentTabIndex = 0.obs;
  final userName = 'Traveller'.obs;
  final destinations = <DestinationModel>[].obs;
  final isLoading = false.obs;
  final error = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadUserName();
    fetchDestinations();
  }

  Future<void> loadUserName() async {
    try {
      final userId = await _authService.getCurrentUserId();
      if (userId == null) return;

      final fbUser = _authService.currentUser;
      final displayName = fbUser?.displayName?.trim() ?? '';
      if (displayName.isNotEmpty) {
        userName.value = displayName.split(' ').first;
      }

      final profile = await _firestoreService.getUserProfile(userId);
      if (profile != null && profile.name.trim().isNotEmpty) {
        userName.value = profile.name.trim().split(' ').first;
      }
    } catch (_) {
      final displayName = _authService.currentUser?.displayName?.trim() ?? '';
      if (displayName.isNotEmpty) {
        userName.value = displayName.split(' ').first;
      }
    }
  }

  Future<void> fetchDestinations({bool forceRefresh = false}) async {
    try {
      isLoading.value = true;
      error.value = '';
      final list = await _destinationService.fetchDestinations(
        forceRefresh: forceRefresh,
      );
      destinations.assignAll(list);
    } catch (err) {
      error.value = 'Unable to load destinations. Please try again.';
    } finally {
      isLoading.value = false;
    }
  }

  List<DestinationModel> get popularDestinations {
    final list = destinations.where((item) => item.isPopular).toList();
    return list.isEmpty ? destinations : list;
  }

  List<DestinationModel> get recommendedDestinations {
    final list = destinations.where((item) => item.isRecommended).toList();
    return list.isEmpty ? destinations : list;
  }

  void changeTab(int index) {
    currentTabIndex.value = index;
  }

  void openMoodFilter(String category) {
    if (Get.isRegistered<ExploreController>()) {
      Get.find<ExploreController>().selectCategory(category);
    }
    currentTabIndex.value = 1;
  }

  void openExploreWithQuery(String query) {
    if (Get.isRegistered<ExploreController>()) {
      Get.find<ExploreController>().setSearchQuery(query);
    }
    currentTabIndex.value = 1;
  }
}
