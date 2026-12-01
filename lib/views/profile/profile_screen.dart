import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/app_routes.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/profile_controller.dart';
import '../../models/user_model.dart';
import '../../theme/app_colors.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final ProfileController profileController = Get.find<ProfileController>();
  final AuthController authController = Get.find<AuthController>();

  @override
  void initState() {
    super.initState();
    if (!profileController.isLoading.value &&
        profileController.user.value == null) {
      profileController.loadProfile();
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Obx(() {
          if (profileController.isLoading.value &&
              profileController.user.value == null) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primaryAction),
            );
          }

          UserModel? user = profileController.user.value;
          String name = user?.name ?? 'Traveller';
          String email = user?.email ?? 'traveller@tripmate.app';
          String photoUrl = user?.photoUrl ?? '';
          String initial =
              name.trim().isNotEmpty ? name.trim()[0].toUpperCase() : 'T';

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Profile',
                  style: textTheme.titleLarge,
                ),
                const SizedBox(height: 26),
                Center(
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 42,
                        backgroundColor: AppColors.cardSurface,
                        backgroundImage:
                            photoUrl.isNotEmpty ? NetworkImage(photoUrl) : null,
                        child: photoUrl.isEmpty
                            ? Text(
                                initial,
                                style: textTheme.titleLarge?.copyWith(
                                  fontSize: 28,
                                  color: AppColors.primaryAction,
                                ),
                              )
                            : null,
                      ),
                      const SizedBox(height: 14),
                      Text(
                        name,
                        style: textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        email,
                        style: textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                buildMenuItem(
                  context: context,
                  icon: Icons.help_outline_rounded,
                  title: 'Help & support',
                  iconColor: AppColors.primaryAction,
                  onTap: () {
                    Get.defaultDialog(
                      title: 'Help & support',
                      middleText:
                          'Need help planning your trip? Reach out to us at support@tripmate.app.',
                      textConfirm: 'Close',
                      confirmTextColor: AppColors.white,
                      buttonColor: AppColors.primaryAction,
                      onConfirm: () => Get.back(),
                    );
                  },
                ),
                const SizedBox(height: 12),
                buildMenuItem(
                  context: context,
                  icon: Icons.logout_rounded,
                  title: 'Log out',
                  iconColor: AppColors.error,
                  onTap: () {
                    Get.defaultDialog(
                      title: 'Log out',
                      middleText: 'Do you want to log out of TripMate?',
                      textCancel: 'Cancel',
                      textConfirm: 'Log out',
                      confirmTextColor: AppColors.white,
                      buttonColor: AppColors.error,
                      onConfirm: () async {
                        Get.back();
                        await authController.logout();
                        Get.offAllNamed(AppRoutes.login);
                      },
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

  Widget buildMenuItem({
    required BuildContext context,
    required IconData icon,
    required String title,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    final textTheme = Theme.of(context).textTheme;

    return GestureDetector(
      onTap: onTap,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Row(
            children: [
              Icon(icon, size: 20, color: iconColor),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  title,
                  style: textTheme.titleSmall,
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
