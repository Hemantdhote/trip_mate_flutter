import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/app_routes.dart';
import '../../controllers/trip_controller.dart';
import '../../models/trip_model.dart';
import '../../theme/app_colors.dart';
import '../../utils/date_helper.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/scenic_banner.dart';

class TripDetailsScreen extends StatelessWidget {
  final TripModel trip;

  const TripDetailsScreen({
    super.key,
    required this.trip,
  });

  @override
  Widget build(BuildContext context) {
    final tripController = Get.find<TripController>();
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Obx(() {
          final currentTrip = tripController.trips.firstWhere(
            (item) => item.id == trip.id,
            orElse: () => trip,
          );

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ScenicBanner(
                  imageUrl: currentTrip.imageUrl,
                  themeStyle: currentTrip.themeStyle,
                  width: double.infinity,
                  height: 240,
                  borderRadius: 22,
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: GestureDetector(
                        onTap: () => Get.back(),
                        child: Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color:
                                AppColors.primaryAction.withValues(alpha: 0.85),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.chevron_left_rounded,
                            color: AppColors.white,
                            size: 22,
                          ),
                        ),
                      ),
                    ),
                  ),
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
                          '${currentTrip.totalDays} ${currentTrip.totalDays == 1 ? 'day' : 'days'} · ${currentTrip.travellers} ${currentTrip.travellers == 1 ? 'traveller' : 'travellers'}',
                          style: textTheme.titleMedium,
                        ),
                        if (currentTrip.budget.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            'Budget: ${currentTrip.budget}',
                            style: textTheme.bodyMedium?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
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
                  onPressed: () => Get.toNamed(
                    AppRoutes.editTrip,
                    arguments: currentTrip,
                  ),
                ),
                const SizedBox(height: 12),
                Center(
                  child: TextButton(
                    onPressed: () => _confirmDelete(
                      tripController,
                      currentTrip.id,
                    ),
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

  void _confirmDelete(
    TripController controller,
    String tripId,
  ) {
    Get.defaultDialog(
      title: 'Delete trip',
      middleText: 'Are you sure you want to delete this trip?',
      textCancel: 'Cancel',
      textConfirm: 'Delete',
      confirmTextColor: AppColors.white,
      buttonColor: AppColors.error,
      onConfirm: () async {
        Get.back();
        final deleted = await controller.deleteTrip(tripId);
        if (deleted) {
          Get.back();
        }
      },
    );
  }
}
