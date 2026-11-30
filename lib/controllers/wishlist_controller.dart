import 'dart:async';

import 'package:get/get.dart';

import '../models/destination_model.dart';
import '../services/destination_service.dart';
import '../services/firebase_auth_service.dart';
import '../services/firestore_service.dart';
import '../utils/snackbar_helper.dart';

class WishlistController extends GetxController {
  final DestinationService _destinationService = DestinationService();
  final FirestoreService _firestoreService = FirestoreService();
  final FirebaseAuthService _authService = FirebaseAuthService();

  final wishlistIds = <String>[].obs;
  final allDestinations = <DestinationModel>[].obs;
  final isLoading = false.obs;
  final error = ''.obs;

  StreamSubscription<List<String>>? _wishlistSubscription;

  @override
  void onInit() {
    super.onInit();
    loadWishlist();
  }

  Future<void> loadWishlist() async {
    try {
      isLoading.value = true;
      error.value = '';

      final list = await _destinationService.fetchDestinations();
      allDestinations.assignAll(list);

      final userId = await _authService.getCurrentUserId();
      if (userId == null) {
        isLoading.value = false;
        return;
      }

      await _wishlistSubscription?.cancel();
      _wishlistSubscription = _firestoreService.getWishlistIds(userId).listen(
        (ids) {
          wishlistIds.assignAll(ids);
          isLoading.value = false;
          error.value = '';
        },
        onError: (_) {
          isLoading.value = false;
          error.value = 'Unable to load wishlist.';
        },
      );
    } catch (err) {
      error.value = 'Unable to load destinations.';
      isLoading.value = false;
    }
  }

  bool isSaved(String destinationId) {
    return wishlistIds.contains(destinationId);
  }

  List<DestinationModel> get savedDestinations {
    return allDestinations
        .where((place) => wishlistIds.contains(place.id))
        .toList();
  }

  Future<bool> toggleWishlist(String destinationId) async {
    final userId = await _authService.getCurrentUserId();
    if (userId == null) {
      error.value = 'Please log in to save places.';
      AppSnackbar.showError(error.value);
      return false;
    }

    try {
      await _firestoreService.toggleWishlist(userId, destinationId);
      return true;
    } on StateError catch (e) {
      error.value = e.message;
      AppSnackbar.showError(error.value);
      return false;
    } catch (_) {
      error.value = 'Unable to update wishlist right now.';
      AppSnackbar.showError(error.value);
      return false;
    }
  }

  @override
  void onClose() {
    _wishlistSubscription?.cancel();
    super.onClose();
  }
}
