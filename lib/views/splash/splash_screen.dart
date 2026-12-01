import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../app/app_routes.dart';
import '../../constants/app_constants.dart';
import '../../services/firebase_auth_service.dart';
import '../../theme/app_colors.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final FirebaseAuthService authService = FirebaseAuthService();
  Timer? navigationTimer;

  @override
  void initState() {
    super.initState();
    navigationTimer = Timer(const Duration(seconds: 2), () {
      goToNextScreen();
    });
  }

  @override
  void dispose() {
    navigationTimer?.cancel();
    super.dispose();
  }

  Future<void> goToNextScreen() async {
    if (!mounted) return;

    bool loggedIn = await authService.isLoggedIn();
    if (!mounted) return;
    if (loggedIn) {
      Get.offAllNamed(AppRoutes.mainNav);
      return;
    }

    SharedPreferences prefs = await SharedPreferences.getInstance();
    bool seenOnboarding =
        prefs.getBool(AppConstants.seenOnboardingKey) ?? false;
    if (!mounted) return;
    if (seenOnboarding) {
      Get.offAllNamed(AppRoutes.login);
    } else {
      Get.offAllNamed(AppRoutes.onboarding);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.primaryAction, AppColors.seed],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const Spacer(),
              Container(
                width: 110,
                height: 110,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white24,
                ),
                child: const Center(
                  child: Icon(
                    Icons.auto_awesome,
                    color: AppColors.white,
                    size: 36,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                AppConstants.appName,
                style: textTheme.titleLarge?.copyWith(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: AppColors.white,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                AppConstants.appTagline,
                style: textTheme.bodyLarge?.copyWith(
                  color: Colors.white70,
                ),
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.only(bottom: 28),
                child: Text(
                  AppConstants.splashFooter,
                  style: textTheme.labelSmall?.copyWith(
                    letterSpacing: 1.4,
                    color: Colors.white70,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
