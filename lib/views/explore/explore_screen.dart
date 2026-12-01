import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/app_routes.dart';
import '../../controllers/explore_controller.dart';
import '../../models/destination_model.dart';
import '../../theme/app_colors.dart';
import '../../widgets/destination_card.dart';
import 'widgets/category_filter.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final ExploreController exploreController = Get.find<ExploreController>();
  final TextEditingController searchController = TextEditingController();

  @override
  void dispose() {
    searchController.dispose();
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
                controller: searchController,
                textInputAction: TextInputAction.search,
                onChanged: exploreController.setSearchQuery,
                onSubmitted: exploreController.searchFromApi,
                style: textTheme.bodyMedium,
                decoration: InputDecoration(
                  hintText: 'Search places or attractions',
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: AppColors.textMuted,
                  ),
                  suffixIcon: IconButton(
                    onPressed: () {
                      exploreController.searchFromApi(searchController.text);
                    },
                    icon: const Icon(
                      Icons.arrow_forward_rounded,
                      color: AppColors.primaryAction,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Obx(
                () => CategoryFilter(
                  categories: exploreController.categories,
                  selectedCategory: exploreController.selectedCategory.value,
                  onSelected: exploreController.selectCategory,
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
                  if (exploreController.isLoading.value) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primaryAction,
                      ),
                    );
                  }

                  if (exploreController.error.value.isNotEmpty) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            exploreController.error.value,
                            textAlign: TextAlign.center,
                            style: textTheme.bodyMedium?.copyWith(
                              color: AppColors.error,
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextButton(
                            onPressed: exploreController.fetchDestinations,
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    );
                  }

                  List<DestinationModel> places =
                      exploreController.filteredDestinations;
                  if (places.isEmpty) {
                    return const Center(
                      child: Text('No Item Available'),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.only(bottom: 20),
                    itemCount: places.length,
                    itemBuilder: (context, index) {
                      DestinationModel place = places[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: DestinationCard(
                          destination: place,
                          onTap: () {
                            Get.toNamed(
                              AppRoutes.destinationDetails,
                              arguments: place,
                            );
                          },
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
