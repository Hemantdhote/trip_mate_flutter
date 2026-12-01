import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/app_routes.dart';
import '../../controllers/home_controller.dart';
import '../../models/destination_model.dart';
import '../../theme/app_colors.dart';
import '../../utils/date_helper.dart';
import 'widgets/mood_section.dart';
import 'widgets/popular_destinations.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController searchController = TextEditingController();
  final HomeController homeController = Get.find<HomeController>();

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
        child: Obx(() {
          if (homeController.isLoading.value) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primaryAction),
            );
          }

          if (homeController.error.value.isNotEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      homeController.error.value,
                      textAlign: TextAlign.center,
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppColors.error,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: homeController.fetchDestinations,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          if (homeController.destinations.isEmpty) {
            return const Center(child: Text('No Item Available'));
          }

          List<DestinationModel> popularDestinations =
              homeController.popularDestinations;
          List<DestinationModel> recommendedDestinations =
              homeController.recommendedDestinations;
          int recommendedCount = recommendedDestinations.length > 4
              ? 4
              : recommendedDestinations.length;

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${DateHelper.getGreeting()}, ${homeController.userName.value}',
                  style: textTheme.titleLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  'Where would you like to explore?',
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 18),
                TextField(
                  controller: searchController,
                  textInputAction: TextInputAction.search,
                  style: textTheme.bodyMedium,
                  onSubmitted: (value) {
                    homeController.openExploreWithQuery(value);
                  },
                  onChanged: (value) {
                    setState(() {});
                  },
                  decoration: InputDecoration(
                    hintText: 'Search destinations',
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: AppColors.textMuted,
                    ),
                    suffixIcon: searchController.text.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              searchController.clear();
                              setState(() {});
                            },
                            icon: const Icon(Icons.close, size: 18),
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: 24),
                MoodSection(),
                const SizedBox(height: 16),
                PopularDestinations(
                  destinations: popularDestinations,
                  onSeeAll: () {
                    homeController.openMoodFilter('All');
                  },
                ),
                const SizedBox(height: 26),
                Text('Recommended for you', style: textTheme.titleMedium),
                const SizedBox(height: 12),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: recommendedCount,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    childAspectRatio: 1.05,
                  ),
                  itemBuilder: (context, index) {
                    DestinationModel place = recommendedDestinations[index];

                    return GestureDetector(
                      onTap: () {
                        Get.toNamed(
                          AppRoutes.destinationDetails,
                          arguments: place,
                        );
                      },
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Container(
                                  width: double.infinity,
                                  clipBehavior: Clip.antiAlias,
                                  decoration: BoxDecoration(
                                    color: AppColors.softSurface,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: place.imageUrl.isNotEmpty
                                      ? Image.network(
                                          place.imageUrl,
                                          fit: BoxFit.cover,
                                          errorBuilder:
                                              (context, error, stackTrace) {
                                            return const Center(
                                              child: Icon(
                                                Icons.image_not_supported,
                                              ),
                                            );
                                          },
                                        )
                                      : const Center(
                                          child: Icon(
                                            Icons.image_not_supported,
                                          ),
                                        ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                place.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}
