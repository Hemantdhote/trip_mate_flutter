import 'package:get/get.dart';

import '../models/destination_model.dart';
import '../services/destination_service.dart';

class ExploreController extends GetxController {
  final DestinationService destinationService = DestinationService();

  final List<String> categories = [
    'All',
    'Beach',
    'Nature',
    'City',
    'Mountain',
    'Adventure',
  ];

  RxList<DestinationModel> allDestinations = <DestinationModel>[].obs;
  RxString selectedCategory = 'All'.obs;
  RxString searchQuery = ''.obs;
  RxBool isLoading = false.obs;
  RxString error = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchDestinations();
  }

  Future<void> fetchDestinations() async {
    try {
      isLoading.value = true;
      error.value = '';
      List<DestinationModel> list = await destinationService.fetchDestinations(
        category: selectedCategory.value,
        query: searchQuery.value,
      );
      allDestinations.assignAll(list);
    } catch (e) {
      error.value = 'Unable to load places from API. Please try again.';
    } finally {
      isLoading.value = false;
    }
  }

  void selectCategory(String category) {
    selectedCategory.value = category;
    fetchDestinations();
  }

  void setSearchQuery(String query) {
    searchQuery.value = query;
  }

  void searchFromApi(String query) {
    searchQuery.value = query;
    fetchDestinations();
  }

  List<DestinationModel> get filteredDestinations {
    String query = searchQuery.value.trim().toLowerCase();
    if (query.isEmpty) {
      return allDestinations;
    }

    return allDestinations.where((item) {
      return item.name.toLowerCase().contains(query) ||
          item.country.toLowerCase().contains(query) ||
          item.category.toLowerCase().contains(query);
    }).toList();
  }
}
