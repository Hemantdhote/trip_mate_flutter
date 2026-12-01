import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/app_routes.dart';
import '../../controllers/trip_controller.dart';
import '../../models/trip_model.dart';
import '../../theme/app_colors.dart';
import '../../utils/date_helper.dart';
import '../../widgets/custom_button.dart';

class TripDetailsScreen extends StatelessWidget {
  final TripModel trip;

  const TripDetailsScreen({
    super.key,
    required this.trip,
  });

  @override
  Widget build(BuildContext context) {
    final TripController tripController = Get.find<TripController>();
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Obx(() {
          TripModel currentTrip = trip;
          for (var item in tripController.trips) {
            if (item.id == trip.id) {
              currentTrip = item;
              break;
            }
          }

          String dayText = currentTrip.totalDays == 1
              ? '1 day'
              : '${currentTrip.totalDays} days';
          String travellerText = currentTrip.travellers == 1
              ? '1 traveller'
              : '${currentTrip.travellers} travellers';

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    Container(
                      width: double.infinity,
                      height: 240,
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        color: AppColors.softSurface,
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: currentTrip.imageUrl.isNotEmpty
                          ? Image.network(
                              currentTrip.imageUrl,
                              width: double.infinity,
                              height: 240,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return const Center(
                                  child: Icon(
                                    Icons.luggage_rounded,
                                    size: 64,
                                    color: AppColors.primaryAction,
                                  ),
                                );
                              },
                            )
                          : const Center(
                              child: Icon(
                                Icons.luggage_rounded,
                                size: 64,
                                color: AppColors.primaryAction,
                              ),
                            ),
                    ),
                    Positioned(
                      top: 14,
                      left: 14,
                      child: IconButton(
                        onPressed: () => Get.back(),
                        icon: const Icon(
                          Icons.chevron_left_rounded,
                          color: AppColors.white,
                        ),
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.primaryAction,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                Text(
                  currentTrip.title,
                  style: textTheme.titleLarge,
                ),
                const SizedBox(height: 6),
                Text(
                  DateHelper.formatDateRange(
                    currentTrip.startDate,
                    currentTrip.endDate,
                  ),
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 20),
                Card(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.success,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'TRIP OVERVIEW',
                            style: textTheme.labelSmall,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          '$dayText · $travellerText',
                          style: textTheme.titleMedium,
                        ),
                        if (currentTrip.budget.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              'Budget: ${currentTrip.budget}',
                              style: textTheme.bodyMedium?.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Trip notes',
                  style: textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  currentTrip.notes.isEmpty
                      ? 'No notes added for this trip yet.'
                      : currentTrip.notes,
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 36),
                CustomButton(
                  text: 'Edit trip',
                  onPressed: () {
                    Get.toNamed(
                      AppRoutes.editTrip,
                      arguments: currentTrip,
                    );
                  },
                ),
                const SizedBox(height: 12),
                Center(
                  child: TextButton(
                    onPressed: () {
                      confirmDelete(tripController, currentTrip.id);
                    },
                    child: Text(
                      'Delete trip',
                      style: textTheme.bodyLarge?.copyWith(
                        color: AppColors.error,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  void confirmDelete(TripController controller, String tripId) {
    Get.defaultDialog(
      title: 'Delete trip',
      middleText: 'Are you sure you want to delete this trip?',
      textCancel: 'Cancel',
      textConfirm: 'Delete',
      confirmTextColor: AppColors.white,
      buttonColor: AppColors.error,
      onConfirm: () async {
        Get.back();
        bool deleted = await controller.deleteTrip(tripId);
        if (deleted) {
          controller.navigateToMyTrips(
            successMessage: 'Trip removed from your list.',
          );
        }
      },
    );
  }
}
