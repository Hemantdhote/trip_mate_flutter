
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../controllers/home_controller.dart';
import '../../../theme/app_colors.dart';

class MoodSection extends StatelessWidget {
  MoodSection({super.key});

  final HomeController homeController = Get.find<HomeController>();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Explore by mood',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            buildMood('Beach', Icons.beach_access_outlined),
            buildMood('Mountain', Icons.terrain_outlined),
            buildMood('Adventure', Icons.explore_outlined),
            buildMood('City', Icons.location_city_outlined),
          ],
        ),
      ],
    );
  }

  Widget buildMood(String title, IconData icon) {
    return GestureDetector(
      onTap: () {
        homeController.openMoodFilter(title);
      },
      child: Column(
        children: [
          Container(
            height: 60,
            width: 60,
            decoration: const BoxDecoration(
              color: AppColors.primaryAction,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: AppColors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(title),
        ],
      ),
    );
  }
}
