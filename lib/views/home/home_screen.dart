import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/app_routes.dart';
import '../../controllers/home_controller.dart';
import '../../models/destination_model.dart';
import '../../theme/app_colors.dart';
import '../../utils/date_helper.dart';
import '../../widgets/scenic_banner.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  final HomeController _homeController = Get.find<HomeController>();

  final List<Map<String, dynamic>> _moods = const [
    {'label': 'Beach', 'icon': Icons.beach_access_outlined},
    {'label': 'Mountain', 'icon': Icons.terrain_outlined},
    {'label': 'Adventure', 'icon': Icons.explore_outlined},
    {'label': 'City', 'icon': Icons.location_city_outlined},
  ];

  @override
  void initState() {
    super.initState();
    if (!_homeController.isLoading.value &&
        _homeController.destinations.isEmpty) {
      _homeController.fetchDestinations();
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
        child: Obx(() {
          if (_homeController.isLoading.value) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primaryAction),
            );
          }

          if (_homeController.error.value.isNotEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _homeController.error.value,
                      textAlign: TextAlign.center,
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppColors.error,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: _homeController.fetchDestinations,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          if (_homeController.destinations.isEmpty) {
            return const Center(
              child: Text('No Item Available'),
            );
          }

          final popular = _homeController.popularDestinations;
          final recommended = _homeController.recommendedDestinations;

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${DateHelper.getGreeting()}, ${_homeController.userName.value}',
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
                  controller: _searchController,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (value) {
                    _homeController.openExploreWithQuery(value);
                  },
                  style: textTheme.bodyMedium,
                  decoration: InputDecoration(
                    hintText: 'Search destinations',
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: AppColors.textMuted,
                    ),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchController.clear();
                              setState(() {});
                            },
                            icon: const Icon(Icons.close, size: 18),
                          )
                        : null,
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 24),
                Text(
                  'Explore by mood',
                  style: textTheme.titleMedium,
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: _moods.map((mood) {
                    return GestureDetector(
                      onTap: () {
                        _homeController.openMoodFilter(
                          mood['label'] as String,
                        );
                      },
                      child: Column(
                        children: [
                          Container(
                            width: 60,
                            height: 60,
                            decoration: const BoxDecoration(
                              color: AppColors.primaryAction,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              mood['icon'] as IconData,
                              color: AppColors.white,
                              size: 26,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            mood['label'] as String,
                            style: textTheme.bodySmall,
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 26),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Popular destinations',
                      style: textTheme.titleMedium,
                    ),
                    GestureDetector(
                      onTap: () => _homeController.openMoodFilter('All'),
                      child: Text(
                        'See all →',
                        style: textTheme.bodySmall?.copyWith(
                          color: AppColors.primaryAction,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (popular.isNotEmpty)
                  SizedBox(
                    height: 190,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: popular.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 14),
                      itemBuilder: (context, index) {
                        final place = popular[index];
                        return _PopularDestinationCard(
                          place: place,
                          width: popular.length == 1
                              ? MediaQuery.of(context).size.width - 40
                              : 290,
                        );
                      },
                    ),
                  ),
                const SizedBox(height: 26),
                Text(
                  'Recommended for you',
                  style: textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: recommended.length > 4 ? 4 : recommended.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    childAspectRatio: 1.05,
                  ),
                  itemBuilder: (context, index) {
                    final place = recommended[index];
                    return Card(
                      child: InkWell(
                        onTap: () => Get.toNamed(
                          AppRoutes.destinationDetails,
                          arguments: place,
                        ),
                        borderRadius: BorderRadius.circular(16),
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: ScenicBanner(
                                  imageUrl: place.imageUrl,
                                  themeStyle: place.themeStyle,
                                  width: double.infinity,
                                  borderRadius: 12,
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

class _PopularDestinationCard extends StatelessWidget {
  final DestinationModel place;
  final double width;

  const _PopularDestinationCard({
    required this.place,
    required this.width,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return GestureDetector(
      onTap: () => Get.toNamed(
        AppRoutes.destinationDetails,
        arguments: place,
      ),
      child: ScenicBanner(
        imageUrl: place.imageUrl,
        themeStyle: place.themeStyle,
        width: width,
        height: 190,
        borderRadius: 20,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.transparent,
                Colors.black.withValues(alpha: 0.4),
              ],
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                place.name,
                style: textTheme.titleLarge?.copyWith(color: AppColors.white),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(
                    Icons.location_on_outlined,
                    size: 14,
                    color: AppColors.white.withValues(alpha: 0.85),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    place.tagline,
                    style: textTheme.bodyMedium?.copyWith(
                      color: AppColors.white.withValues(alpha: 0.85),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
