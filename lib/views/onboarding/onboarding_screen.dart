import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../app/app_routes.dart';
import '../../constants/app_constants.dart';
import '../../theme/app_colors.dart';
import '../../widgets/custom_button.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController pageController = PageController();
  int currentPage = 0;

  final List<Map<String, dynamic>> pages = const [
    {
      'title': 'Discover places\nthat feel like you',
      'subtitle':
          'Find inspiring destinations, save your favourites and plan trips with ease.',
      'icon': Icons.explore_outlined,
    },
    {
      'title': 'Explore dream\nspots in one place',
      'subtitle':
          'Discover inspiring beaches, mountain escapes and city breaks.',
      'icon': Icons.beach_access_outlined,
    },
    {
      'title': 'Plan every trip\nwithout the stress',
      'subtitle':
          'Track dates, travellers, budget and notes all in a single clean space.',
      'icon': Icons.luggage_outlined,
    },
  ];

  Future<void> finishOnboarding(String route) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.seenOnboardingKey, true);
    if (!mounted) return;
    Get.offAllNamed(route);
  }

  @override
  void dispose() {
    pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            children: [
              Expanded(
                child: PageView.builder(
                  controller: pageController,
                  itemCount: pages.length,
                  onPageChanged: (index) {
                    setState(() {
                      currentPage = index;
                    });
                  },
                  itemBuilder: (context, index) {
                    final page = pages[index];
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 5,
                          child: Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: AppColors.softSurface,
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: Icon(
                              page['icon'] as IconData,
                              size: 96,
                              color: AppColors.primaryAction,
                            ),
                          ),
                        ),
                        const SizedBox(height: 28),
                        Text(
                          page['title'] as String,
                          style: textTheme.titleLarge,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          page['subtitle'] as String,
                          style: textTheme.bodyMedium?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                    );
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(pages.length, (index) {
                  bool active = index == currentPage;
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: active ? 20 : 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: active ? AppColors.primaryAction : AppColors.border,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 28),
              CustomButton(
                text: currentPage == pages.length - 1 ? 'Get started' : 'Next',
                onPressed: () {
                  if (currentPage < pages.length - 1) {
                    pageController.nextPage(
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeOut,
                    );
                  } else {
                    finishOnboarding(AppRoutes.signup);
                  }
                },
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => finishOnboarding(AppRoutes.login),
                child: Text(
                  'I already have an account',
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.primaryAction,
                    fontWeight: FontWeight.w600,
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
