import 'package:get/get.dart';

import '../models/destination_model.dart';
import '../models/trip_model.dart';
import '../views/auth/login_screen.dart';
import '../views/auth/signup_screen.dart';
import '../views/destination/destination_details_screen.dart';
import '../views/onboarding/onboarding_screen.dart';
import '../views/splash/splash_screen.dart';
import '../views/trips/create_trip_screen.dart';
import '../views/trips/edit_trip_screen.dart';
import '../views/trips/trip_details_screen.dart';
import '../widgets/main_nav_screen.dart';
import 'app_bindings.dart';
import 'app_routes.dart';

class AppPages {
  static final List<GetPage> pages = [
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashScreen(),
    ),
    GetPage(
      name: AppRoutes.onboarding,
      page: () => const OnboardingScreen(),
    ),
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginScreen(),
    ),
    GetPage(
      name: AppRoutes.signup,
      page: () => const SignupScreen(),
    ),
    GetPage(
      name: AppRoutes.mainNav,
      page: () => const MainNavScreen(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: AppRoutes.destinationDetails,
      page: () => DestinationDetailsScreen(
        place: Get.arguments as DestinationModel,
      ),
    ),
    GetPage(
      name: AppRoutes.createTrip,
      page: () => CreateTripScreen(
        destination: Get.arguments as DestinationModel?,
      ),
    ),
    GetPage(
      name: AppRoutes.editTrip,
      page: () => EditTripScreen(
        trip: Get.arguments as TripModel,
      ),
    ),
    GetPage(
      name: AppRoutes.tripDetails,
      page: () => TripDetailsScreen(
        trip: Get.arguments as TripModel,
      ),
    ),
  ];
}
