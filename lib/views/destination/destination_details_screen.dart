import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/app_routes.dart';
import '../../controllers/wishlist_controller.dart';
import '../../models/destination_model.dart';
import '../../theme/app_colors.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/scenic_banner.dart';

class DestinationDetailsScreen extends StatelessWidget {
  final DestinationModel place;

  const DestinationDetailsScreen({
    super.key,
    required this.place,
  });

  @override
  Widget build(BuildContext context) {
    final wishlistController = Get.find<WishlistController>();
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ScenicBanner(
                imageUrl: place.imageUrl,
                themeStyle: place.themeStyle,
                width: double.infinity,
                height: 270,
                borderRadius: 24,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _OverlayIconButton(
                        icon: Icons.chevron_left_rounded,
                        onTap: () => Get.back(),
                      ),
                      Obx(() {
                        final saved = wishlistController.isSaved(place.id);
                        return _OverlayIconButton(
                          icon: saved ? Icons.favorite : Icons.favorite_border,
                          iconColor:
                              saved ? AppColors.error : AppColors.white,
                          onTap: () =>
                              wishlistController.toggleWishlist(place.id),
                        );
                      }),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Text(
                place.name,
                style: textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.success,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          size: 14,
                          color: AppColors.white,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          place.rating.toStringAsFixed(1),
                          style: textTheme.labelSmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '${place.tagline} · ${place.savesCount} saves',
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                'About this destination',
                style: textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(
                place.description,
                style: textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Top experiences',
                style: textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: place.experiences.map((item) {
                  return Chip(
                    backgroundColor: AppColors.cardSurface,
                    side: const BorderSide(color: AppColors.border),
                    label: Text(
                      item,
                      style: textTheme.bodySmall,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 22),
              Card(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Best time to visit',
                        style: textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        place.bestTimeToVisit,
                        style: textTheme.titleSmall,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              CustomButton(
                text: 'Plan a trip',
                onPressed: () {
                  Get.toNamed(AppRoutes.createTrip, arguments: place);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OverlayIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color? iconColor;

  const _OverlayIconButton({
    required this.icon,
    required this.onTap,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: AppColors.primaryAction.withValues(alpha: 0.85),
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          color: iconColor ?? AppColors.white,
          size: 22,
        ),
      ),
    );
  }
}
