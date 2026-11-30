import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/app_routes.dart';
import '../../controllers/trip_controller.dart';
import '../../theme/app_colors.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/trip_card.dart';

class MyTripsScreen extends StatelessWidget {
  const MyTripsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tripController = Get.find<TripController>();
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'My trips',
                style: textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              Obx(
                () => Row(
                  children: [
                    _TripTabPill(
                      label: 'Upcoming',
                      isSelected: tripController.selectedTab.value == 0,
                      onTap: () => tripController.changeTab(0),
                    ),
                    const SizedBox(width: 10),
                    _TripTabPill(
                      label: 'Completed',
                      isSelected: tripController.selectedTab.value == 1,
                      onTap: () => tripController.changeTab(1),
                    ),
                    const Spacer(),
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: AppColors.primaryAction,
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        onPressed: () => Get.toNamed(AppRoutes.createTrip),
                        icon: const Icon(
                          Icons.add,
                          color: AppColors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: Obx(() {
                  if (tripController.isLoading.value) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primaryAction,
                      ),
                    );
                  }

                  if (tripController.error.value.isNotEmpty) {
                    return Center(
                      child: Text(
                        tripController.error.value,
                        textAlign: TextAlign.center,
                        style: textTheme.bodyMedium?.copyWith(
                          color: AppColors.error,
                        ),
                      ),
                    );
                  }

                  final list = tripController.selectedTab.value == 0
                      ? tripController.upcomingTrips
                      : tripController.completedTrips;

                  if (list.isEmpty) {
                    return const Center(
                      child: Text('No Item Available'),
                    );
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.only(bottom: 12),
                    itemCount: list.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 14),
                    itemBuilder: (context, index) {
                      final trip = list[index];
                      return TripCard(
                        trip: trip,
                        onTap: () => Get.toNamed(
                          AppRoutes.tripDetails,
                          arguments: trip,
                        ),
                      );
                    },
                  );
                }),
              ),
              const SizedBox(height: 12),
              CustomButton(
                text: '+ Create a trip',
                onPressed: () => Get.toNamed(AppRoutes.createTrip),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TripTabPill extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _TripTabPill({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryAction : AppColors.cardSurface,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: isSelected ? AppColors.primaryAction : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: textTheme.bodySmall?.copyWith(
            color: isSelected ? AppColors.white : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}
