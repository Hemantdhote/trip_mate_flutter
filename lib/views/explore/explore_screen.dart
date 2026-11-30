import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/app_routes.dart';
import '../../controllers/explore_controller.dart';
import '../../controllers/wishlist_controller.dart';
import '../../theme/app_colors.dart';
import '../../widgets/destination_card.dart';
import 'widgets/category_filter.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final ExploreController _exploreController = Get.find<ExploreController>();
  final WishlistController _wishlistController = Get.find<WishlistController>();
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (!_exploreController.isLoading.value &&
        _exploreController.allDestinations.isEmpty) {
      _exploreController.fetchDestinations();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Explore',
                style: textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _searchController,
                onChanged: _exploreController.setSearchQuery,
                style: textTheme.bodyMedium,
                decoration: const InputDecoration(
                  hintText: 'Search places or attractions',
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: AppColors.textMuted,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Obx(
                () => CategoryFilter(
                  categories: _exploreController.categories,
                  selectedCategory: _exploreController.selectedCategory.value,
                  onSelected: _exploreController.selectCategory,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Popular near you',
                style: textTheme.titleMedium,
              ),
              const SizedBox(height: 14),
              Expanded(
                child: Obx(() {
                  if (_exploreController.isLoading.value) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primaryAction,
                      ),
                    );
                  }

                  if (_exploreController.error.value.isNotEmpty) {
                    return Center(
                      child: Text(
                        _exploreController.error.value,
                        style: textTheme.bodyMedium?.copyWith(
                          color: AppColors.error,
                        ),
                      ),
                    );
                  }

                  final places = _exploreController.filteredDestinations;
                  if (places.isEmpty) {
                    return const Center(
                      child: Text('No Item Available'),
                    );
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.only(bottom: 20),
                    itemCount: places.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final place = places[index];
                      return Obx(
                        () => DestinationCard(
                          destination: place,
                          isSaved: _wishlistController.isSaved(place.id),
                          onTap: () => Get.toNamed(
                            AppRoutes.destinationDetails,
                            arguments: place,
                          ),
                          onToggleSave: () =>
                              _wishlistController.toggleWishlist(place.id),
                        ),
                      );
                    },
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
