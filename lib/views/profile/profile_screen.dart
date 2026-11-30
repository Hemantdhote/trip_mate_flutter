import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/app_routes.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/profile_controller.dart';
import '../../theme/app_colors.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final ProfileController _profileController = Get.find<ProfileController>();
  final AuthController _authController = Get.find<AuthController>();

  @override
  void initState() {
    super.initState();
    if (!_profileController.isLoading.value &&
        _profileController.user.value == null) {
      _profileController.loadProfile();
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Obx(() {
          if (_profileController.isLoading.value &&
              _profileController.user.value == null) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primaryAction),
            );
          }

          final user = _profileController.user.value;
          final name = user?.name ?? 'Traveller';
          final email = user?.email ?? 'traveller@tripmate.app';
          final initial =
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
                      _ProfileAvatar(
                        initial: initial,
                        photoUrl: user?.photoUrl ?? '',
                        radius: 42,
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
                _ProfileMenuItem(
                  icon: Icons.favorite_border,
                  title: 'Wishlist',
                  onTap: () => Get.toNamed(AppRoutes.wishlist),
                ),
                const SizedBox(height: 12),
                _ProfileMenuItem(
                  icon: Icons.help_outline_rounded,
                  title: 'Help & support',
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
                _ProfileMenuItem(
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
                        await _authController.logout();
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
}

class _ProfileAvatar extends StatelessWidget {
  final String initial;
  final String photoUrl;
  final double radius;

  const _ProfileAvatar({
    required this.initial,
    required this.photoUrl,
    required this.radius,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final ImageProvider? imageProvider =
        photoUrl.isNotEmpty ? NetworkImage(photoUrl) : null;

    return CircleAvatar(
      radius: radius,
      backgroundColor: AppColors.cardSurface,
      backgroundImage: imageProvider,
      child: imageProvider == null
          ? Text(
              initial,
              style: textTheme.titleLarge?.copyWith(
                fontSize: radius * 0.65,
                color: AppColors.primaryAction,
              ),
            )
          : null,
    );
  }
}

class _ProfileMenuItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final Color iconColor;

  const _ProfileMenuItem({
    required this.icon,
    required this.title,
    required this.onTap,
    this.iconColor = AppColors.primaryAction,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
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
