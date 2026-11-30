import 'dart:async';

import 'package:get/get.dart';

import '../models/trip_model.dart';
import '../services/firebase_auth_service.dart';
import '../services/firestore_service.dart';
import '../utils/snackbar_helper.dart';

class TripController extends GetxController {
  final FirestoreService _firestoreService = FirestoreService();
  final FirebaseAuthService _authService = FirebaseAuthService();

  final trips = <TripModel>[].obs;
  final selectedTab = 0.obs;
  final isLoading = false.obs;
  final isSaving = false.obs;
  final error = ''.obs;

  StreamSubscription<List<TripModel>>? _subscription;

  @override
  void onInit() {
    super.onInit();
    fetchMyTrips();
  }

  Future<void> fetchMyTrips() async {
    final userId = await _authService.getCurrentUserId();

    if (userId == null) {
      isLoading.value = false;
      error.value = 'Please login to view your trips.';
      return;
    }

    isLoading.value = true;
    error.value = '';

    await _subscription?.cancel();
    _subscription = _firestoreService.getMyTrips(userId).listen(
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

  List<TripModel> get upcomingTrips {
    return trips.where((trip) => !trip.isCompleted).toList();
  }

  List<TripModel> get completedTrips {
    return trips.where((trip) => trip.isCompleted).toList();
  }

  void changeTab(int index) {
    selectedTab.value = index;
  }

  Future<bool> createTrip({
    required String destination,
    required DateTime startDate,
    required DateTime endDate,
    required int travellers,
    required String budget,
    required String notes,
    String? customTitle,
    String themeStyle = 'ocean',
  }) async {
    final userId = await _authService.getCurrentUserId();
    if (userId == null) {
      error.value = 'Please log in to create a trip.';
      AppSnackbar.showError(error.value);
      return false;
    }

    try {
      isSaving.value = true;
      error.value = '';

      final cleanDestination = destination.trim();
      final cityName = cleanDestination.split(',').first.trim();
      final title = (customTitle != null && customTitle.trim().isNotEmpty)
          ? customTitle.trim()
          : '$cityName getaway';

      final trip = TripModel(
        id: '',
        userId: userId,
        title: title,
        destination: cleanDestination,
        startDate: startDate,
        endDate: endDate,
        travellers: travellers,
        budget: budget.trim(),
        notes: notes.trim(),
        themeStyle: themeStyle,
        createdAt: DateTime.now(),
      );

      await _firestoreService.createTrip(trip);
      AppSnackbar.showSuccess('Your new trip has been added.');
      return true;
    } on StateError catch (e) {
      error.value = e.message;
      AppSnackbar.showError(error.value);
      return false;
    } catch (err) {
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

      final updated = existingTrip.copyWith(
        destination: destination.trim(),
        startDate: startDate,
        endDate: endDate,
        travellers: travellers,
        budget: budget.trim(),
        notes: notes.trim(),
      );

      await _firestoreService.updateTrip(updated);
      AppSnackbar.showSuccess('Trip details updated.');
      return true;
    } on StateError catch (e) {
      error.value = e.message;
      AppSnackbar.showError(error.value);
      return false;
    } catch (err) {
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
      await _firestoreService.deleteTrip(tripId);
      AppSnackbar.showSuccess('Trip removed from your list.');
      return true;
    } on StateError catch (e) {
      error.value = e.message;
      AppSnackbar.showError(error.value);
      return false;
    } catch (err) {
      error.value = 'Unable to delete trip. Please try again.';
      AppSnackbar.showError(error.value);
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  @override
  void onClose() {
    _subscription?.cancel();
    super.onClose();
  }
}
