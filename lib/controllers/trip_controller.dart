import 'dart:async';

import 'package:get/get.dart';

import '../app/app_routes.dart';
import '../models/trip_model.dart';
import '../services/firebase_auth_service.dart';
import '../services/firestore_service.dart';
import '../utils/snackbar_helper.dart';
import 'home_controller.dart';

class TripController extends GetxController {
  final FirestoreService firestoreService = FirestoreService();
  final FirebaseAuthService authService = FirebaseAuthService();

  RxList<TripModel> trips = <TripModel>[].obs;
  RxBool isLoading = false.obs;
  RxBool isSaving = false.obs;
  RxString error = ''.obs;

  StreamSubscription<List<TripModel>>? tripSubscription;

  @override
  void onInit() {
    super.onInit();
    fetchMyTrips();
  }

  Future<void> fetchMyTrips() async {
    String? userId = await authService.getCurrentUserId();

    if (userId == null) {
      isLoading.value = false;
      error.value = 'Please login to view your trips.';
      return;
    }

    isLoading.value = true;
    error.value = '';

    await tripSubscription?.cancel();
    tripSubscription = firestoreService
        .getMyTrips(userId)
        .listen(
          (tripList) {
            trips.assignAll(tripList);
            isLoading.value = false;
            error.value = '';
          },
          onError: (_) {
            isLoading.value = false;
            error.value = 'Unable to load your trips. Please try again.';
          },
        );
  }

  Future<bool> createTrip({
    required String destination,
    required DateTime startDate,
    required DateTime endDate,
    required int travellers,
    required String budget,
    required String notes,
  }) async {
    String? userId = await authService.getCurrentUserId();
    if (userId == null) {
      error.value = 'Please log in to create a trip.';
      AppSnackbar.showError(error.value);
      return false;
    }

    try {
      isSaving.value = true;
      error.value = '';

      String cleanDestination = destination.trim();
      String cityName = cleanDestination.split(',').first.trim();

      TripModel trip = TripModel(
        id: '',
        userId: userId,
        title: '$cityName getaway',
        destination: cleanDestination,
        startDate: startDate,
        endDate: endDate,
        travellers: travellers,
        budget: budget.trim(),
        notes: notes.trim(),
        createdAt: DateTime.now(),
      );

      await firestoreService.createTrip(trip);
      return true;
    } catch (e) {
      error.value = 'Unable to create trip. Please try again.';
      AppSnackbar.showError(error.value);
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  Future<bool> updateTrip({
    required TripModel existingTrip,
    required String destination,
    required DateTime startDate,
    required DateTime endDate,
    required int travellers,
    required String budget,
    required String notes,
  }) async {
    try {
      isSaving.value = true;
      error.value = '';

      TripModel updated = TripModel(
        id: existingTrip.id,
        userId: existingTrip.userId,
        title: existingTrip.title,
        destination: destination.trim(),
        startDate: startDate,
        endDate: endDate,
        travellers: travellers,
        budget: budget.trim(),
        notes: notes.trim(),
        createdAt: existingTrip.createdAt,
      );

      await firestoreService.updateTrip(updated);
      return true;
    } catch (e) {
      error.value = 'Unable to update trip. Please try again.';
      AppSnackbar.showError(error.value);
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  Future<bool> deleteTrip(String tripId) async {
    try {
      isSaving.value = true;
      error.value = '';
      await firestoreService.deleteTrip(tripId);
      return true;
    } catch (e) {
      error.value = 'Unable to delete trip. Please try again.';
      AppSnackbar.showError(error.value);
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  void navigateToMyTrips({String? successMessage}) {
    if (Get.isRegistered<HomeController>()) {
      Get.find<HomeController>().changeTab(2);
    }

    bool foundMain = false;
    Get.until((route) {
      if (route.settings.name == AppRoutes.mainNav) {
        foundMain = true;
        return true;
      }
      return route.isFirst;
    });

    if (!foundMain) {
      Get.offAllNamed(AppRoutes.mainNav);
    }

    if (successMessage != null && successMessage.isNotEmpty) {
      AppSnackbar.showSuccess(successMessage);
    }
  }

  @override
  void onClose() {
    tripSubscription?.cancel();
    super.onClose();
  }
}
