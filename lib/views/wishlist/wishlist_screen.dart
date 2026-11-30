import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/app_routes.dart';
import '../../controllers/wishlist_controller.dart';
import '../../theme/app_colors.dart';
import '../../widgets/destination_card.dart';

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final wishlistController = Get.find<WishlistController>();
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Get.back(),
          icon: const Icon(Icons.chevron_left_rounded, size: 28),
        ),
        title: const Text('Wishlist'),
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Your saved places, all in one spot.',
              style: textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 18),
            Expanded(
              child: Obx(() {
                if (wishlistController.isLoading.value) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.primaryAction,
                    ),
                  );
                }

                if (wishlistController.error.value.isNotEmpty) {
                  return Center(
                    child: Text(
                      wishlistController.error.value,
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppColors.error,
                      ),
                    ),
                  );
                }

                final savedPlaces = wishlistController.savedDestinations;
                if (savedPlaces.isEmpty) {
                  return const Center(
                    child: Text('No Item Available'),
                  );
                }

                return ListView.separated(
                  itemCount: savedPlaces.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 14),
                  itemBuilder: (context, index) {
                    final place = savedPlaces[index];
                    return DestinationCard(
                      destination: place,
                      isSaved: true,
                      showRating: false,
                      onTap: () => Get.toNamed(
                        AppRoutes.destinationDetails,
                        arguments: place,
                      ),
                      onToggleSave: () =>
                          wishlistController.toggleWishlist(place.id),
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
