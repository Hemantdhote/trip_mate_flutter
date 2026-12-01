import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/app_routes.dart';
import '../../controllers/trip_controller.dart';
import '../../models/trip_model.dart';
import '../../theme/app_colors.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/trip_card.dart';

class MyTripsScreen extends StatelessWidget {
  const MyTripsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final TripController tripController = Get.find<TripController>();
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    'My trips',
                    style: textTheme.titleLarge,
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

                  List<TripModel> list = tripController.trips;
                  if (list.isEmpty) {
                    return const Center(
                      child: Text('No Item Available'),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.only(bottom: 12),
                    itemCount: list.length,
                    itemBuilder: (context, index) {
                      TripModel trip = list[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: TripCard(
                          trip: trip,
                          onTap: () {
                            Get.toNamed(
                              AppRoutes.tripDetails,
                              arguments: trip,
                            );
                          },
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
