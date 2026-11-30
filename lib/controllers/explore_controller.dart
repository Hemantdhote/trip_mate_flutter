import 'package:get/get.dart';

import '../models/destination_model.dart';
import '../services/destination_service.dart';

class ExploreController extends GetxController {
  final DestinationService _destinationService = DestinationService();

  final List<String> categories = [
    'All',
    'Beach',
    'Nature',
    'City',
    'Mountain',
    'Adventure',
  ];

  final allDestinations = <DestinationModel>[].obs;
  final selectedCategory = 'All'.obs;
  final searchQuery = ''.obs;
  final isLoading = false.obs;
  final error = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchDestinations();
  }

  Future<void> fetchDestinations({bool forceRefresh = false}) async {
    try {
      isLoading.value = true;
      error.value = '';
      final list = await _destinationService.fetchDestinations(
        forceRefresh: forceRefresh,
      );
      allDestinations.assignAll(list);
    } catch (err) {
      error.value = 'Unable to load places. Please try again.';
    } finally {
      isLoading.value = false;
    }
  }

  void selectCategory(String category) {
    selectedCategory.value = category;
  }

  void setSearchQuery(String query) {
    searchQuery.value = query;
  }

  List<DestinationModel> get filteredDestinations {
    final query = searchQuery.value.trim().toLowerCase();
    final category = selectedCategory.value;

    return allDestinations.where((item) {
      final matchesCategory = category == 'All' ||
          item.category.toLowerCase() == category.toLowerCase();

      final matchesQuery = query.isEmpty ||
          item.name.toLowerCase().contains(query) ||
          item.country.toLowerCase().contains(query) ||
          item.category.toLowerCase().contains(query);

      return matchesCategory && matchesQuery;
    }).toList();
  }
}
