import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../app/app_routes.dart';
import '../../constants/app_constants.dart';
import '../../theme/app_colors.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/scenic_banner.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<Map<String, String>> _pages = const [
    {
      'title': 'Discover places\nthat feel like you',
      'subtitle':
          'Find inspiring destinations, save your favourites and plan trips with ease.',
      'style': 'ocean',
    },
    {
      'title': 'Save your dream\nspots in one place',
      'subtitle':
          'Keep a personal wishlist of beaches, mountain escapes and city breaks.',
      'style': 'mountain',
    },
    {
      'title': 'Plan every trip\nwithout the stress',
      'subtitle':
          'Track dates, travellers, budget and notes all in a single clean space.',
      'style': 'ocean',
    },
  ];

  Future<void> _finishOnboarding(String route) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.seenOnboardingKey, true);
    if (!mounted) return;
    Get.offAllNamed(route);
  }

  @override
  void dispose() {
    _pageController.dispose();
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
                  controller: _pageController,
                  itemCount: _pages.length,
                  onPageChanged: (index) {
                    setState(() {
                      _currentPage = index;
                    });
                  },
                  itemBuilder: (context, index) {
                    final page = _pages[index];
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 5,
                          child: ScenicBanner(
                            themeStyle: page['style']!,
                            width: double.infinity,
                            borderRadius: 24,
                          ),
                        ),
                        const SizedBox(height: 28),
                        Text(
                          page['title']!,
                          style: textTheme.titleLarge,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          page['subtitle']!,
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
                children: List.generate(_pages.length, (index) {
                  final active = index == _currentPage;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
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
                text: _currentPage == _pages.length - 1 ? 'Get started' : 'Next',
                onPressed: () {
                  if (_currentPage < _pages.length - 1) {
                    _pageController.nextPage(
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeOut,
                    );
                  } else {
                    _finishOnboarding(AppRoutes.signup);
                  }
                },
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => _finishOnboarding(AppRoutes.login),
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
