import 'package:get/get.dart';

import '../data/config/app_config.dart';
import '../modules/accept_ride/bindings/accept_ride_binding.dart';
import '../modules/accept_ride/views/accept_ride_view.dart';
import '../modules/bottom_nav/bindings/bottom_nav_binding.dart';
import '../modules/bottom_nav/views/bottom_nav_view.dart';
import '../modules/earnings/bindings/earnings_binding.dart';
import '../modules/earnings/views/earnings_view.dart';
import '../modules/home/bindings/home_binding.dart';
import '../modules/home/views/home_view.dart';
import '../modules/kyc_document_upload/bindings/kyc_document_upload_binding.dart';
import '../modules/kyc_document_upload/views/kyc_document_upload_view.dart';
import '../modules/kyc_documents/bindings/kyc_documents_binding.dart';
import '../modules/kyc_documents/views/kyc_documents_view.dart';
import '../modules/kyc_submission/bindings/kyc_submission_binding.dart';
import '../modules/kyc_submission/views/kyc_submission_view.dart';
import '../modules/language_selection/bindings/language_selection_binding.dart';
import '../modules/language_selection/views/language_selection_view.dart';
import '../modules/login/bindings/login_binding.dart';
import '../modules/login/views/login_view.dart';
import '../modules/onboarding/bindings/onboarding_binding.dart';
import '../modules/onboarding/views/onboarding_view.dart';
import '../modules/notifications/bindings/notifications_binding.dart';
import '../modules/notifications/views/notifications_view.dart';
import '../modules/withdrawal/bindings/withdrawal_binding.dart';
import '../modules/withdrawal/views/withdrawal_view.dart';
import '../modules/profile/bindings/profile_binding.dart';
import '../modules/profile/views/profile_view.dart';
import '../modules/safety_centre/bindings/safety_centre_binding.dart';
import '../modules/safety_centre/views/safety_centre_view.dart';
import '../modules/splash/bindings/splash_binding.dart';
import '../modules/splash/views/splash_view.dart';
import '../modules/subscription/bindings/subscription_binding.dart';
import '../modules/subscription/views/subscription_view.dart';
import '../modules/trips/bindings/trips_binding.dart';
import '../modules/trips/views/trips_view.dart';

part 'app_routes.dart';

class AppPages {
  AppPages._();

  static const INITIAL = Routes.LANGUAGE_SELECTION;

  static final routes = [
    GetPage(
      name: _Paths.SPLASH,
      page: () => const SplashView(),
      binding: SplashBinding(),
    ),
    GetPage(
      name: _Paths.LANGUAGE_SELECTION,
      page: () => AppConfig.backGuard(child: const LanguageSelectionView()),
      binding: LanguageSelectionBinding(),
    ),
    GetPage(
      name: _Paths.LOGIN,
      page: () => AppConfig.backGuard(child: const LoginView()),
      binding: LoginBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: _Paths.KYC_SUBMISSION,
      page: () => AppConfig.backGuard(child: const KycSubmissionView()),
      binding: KycSubmissionBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: _Paths.KYC_DOCUMENT_UPLOAD,
      page: () => AppConfig.backGuard(
        child: const KycDocumentUploadView(),
      ),
      binding: KycDocumentUploadBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: _Paths.ONBOARDING,
      page: () => AppConfig.backGuard(child: const OnboardingView()),
      binding: OnboardingBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: _Paths.BOTTOM_NAV,
      page: () => AppConfig.backGuard(child: const BottomNavView()),
      binding: BottomNavBinding(),
    ),
    GetPage(
      name: _Paths.HOME,
      page: () => AppConfig.backGuard(child: const HomeView()),
      binding: HomeBinding(),
    ),
    GetPage(
      name: _Paths.ACCEPT_RIDE,
      page: () => AppConfig.backGuard(child: const AcceptRideView()),
      binding: AcceptRideBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: _Paths.EARNINGS,
      page: () => AppConfig.backGuard(child: const EarningsView()),
      binding: EarningsBinding(),
    ),
    GetPage(
      name: _Paths.TRIPS,
      page: () => AppConfig.backGuard(child: const TripsView()),
      binding: TripsBinding(),
    ),
    GetPage(
      name: _Paths.PROFILE,
      page: () => AppConfig.backGuard(child: const ProfileView()),
      binding: ProfileBinding(),
    ),
    GetPage(
      name: _Paths.KYC_DOCUMENTS,
      page: () => AppConfig.backGuard(child: const KycDocumentsView()),
      binding: KycDocumentsBinding(),
    ),
    GetPage(
      name: _Paths.SAFETY_CENTRE,
      page: () => AppConfig.backGuard(child: const SafetyCentreView()),
      binding: SafetyCentreBinding(),
    ),
    GetPage(
      name: _Paths.SUBSCRIPTION,
      page: () => const SubscriptionView(),
      binding: SubscriptionBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: _Paths.NOTIFICATIONS,
      page: () => const NotificationsView(),
      binding: NotificationsBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: _Paths.WITHDRAWAL,
      page: () => const WithdrawalView(),
      binding: WithdrawalBinding(),
      transition: Transition.rightToLeft,
    ),
  ];
}
