import 'package:get/get.dart';

import '../models/destination_model.dart';
import '../services/destination_service.dart';
import '../services/firebase_auth_service.dart';
import '../services/firestore_service.dart';
import 'explore_controller.dart';

class HomeController extends GetxController {
  final DestinationService destinationService = DestinationService();
  final FirestoreService firestoreService = FirestoreService();
  final FirebaseAuthService authService = FirebaseAuthService();

  RxInt currentTabIndex = 0.obs;
  RxString userName = 'Traveller'.obs;
  RxList<DestinationModel> destinations = <DestinationModel>[].obs;
  RxBool isLoading = false.obs;
  RxString error = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadUserName();
    fetchDestinations();
  }

  Future<void> loadUserName() async {
    try {
      String? userId = await authService.getCurrentUserId();
      if (userId == null) return;

      String displayName = authService.currentUser?.displayName ?? '';
      if (displayName.trim().isNotEmpty) {
        userName.value = displayName.trim().split(' ').first;
      }

      final profile = await firestoreService.getUserProfile(userId);
      if (profile != null && profile.name.trim().isNotEmpty) {
        userName.value = profile.name.trim().split(' ').first;
      }
    } catch (_) {}
  }

  Future<void> fetchDestinations() async {
    try {
      isLoading.value = true;
      error.value = '';
      List<DestinationModel> list = await destinationService.fetchDestinations();
      destinations.assignAll(list);
    } catch (e) {
      error.value = 'Unable to load destinations. Please try again.';
    } finally {
      isLoading.value = false;
    }
  }

  List<DestinationModel> get popularDestinations {
    List<DestinationModel> list =
        destinations.where((item) => item.isPopular).toList();
    if (list.isEmpty) {
      return destinations;
    }
    return list;
  }

  List<DestinationModel> get recommendedDestinations {
    List<DestinationModel> list =
        destinations.where((item) => item.isRecommended).toList();
    if (list.isEmpty) {
      return destinations;
    }
    return list;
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
      Get.find<ExploreController>().searchFromApi(query);
    }
    currentTabIndex.value = 1;
  }
}
