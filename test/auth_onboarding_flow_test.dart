import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:gojatrarider/app/modules/kyc_submission/bindings/kyc_submission_binding.dart';
import 'package:gojatrarider/app/modules/kyc_submission/controllers/kyc_submission_controller.dart';
import 'package:gojatrarider/app/modules/kyc_submission/views/kyc_submission_view.dart';
import 'package:gojatrarider/app/modules/language_selection/controllers/language_selection_controller.dart';
import 'package:gojatrarider/app/modules/login/bindings/login_binding.dart';
import 'package:gojatrarider/app/modules/login/controllers/login_controller.dart';
import 'package:gojatrarider/app/modules/login/views/login_view.dart';
import 'package:gojatrarider/app/modules/onboarding/bindings/onboarding_binding.dart';
import 'package:gojatrarider/app/modules/onboarding/controllers/onboarding_controller.dart';
import 'package:gojatrarider/app/modules/onboarding/views/onboarding_view.dart';
import 'package:gojatrarider/app/routes/app_pages.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Driver Language, Login/SignUp, KYC Selfie & Onboarding Flow', () {
    tearDown(() {
      Get.reset();
    });

    test('LanguageSelectionController shows primary language notice for Hindi/Bengali', () {
      final controller = LanguageSelectionController();
      expect(controller.selectedLanguageCode.value, 'en');
      expect(controller.statusBanner.value, '');

      // Select Hindi
      controller.selectLanguage(controller.languages[1]);
      expect(controller.selectedLanguageCode.value, 'hi');
      expect(controller.statusBanner.value, 'English is now primary language');

      // Select Bengali
      controller.selectLanguage(controller.languages[2]);
      expect(controller.selectedLanguageCode.value, 'bn');
      expect(controller.statusBanner.value, 'English is now primary language');

      // Select English back
      controller.selectLanguage(controller.languages[0]);
      expect(controller.selectedLanguageCode.value, 'en');
      expect(controller.statusBanner.value, '');
    });

    testWidgets('LoginView routes 8334001120 to OTP verify and other numbers to Sign Up', (tester) async {
      tester.view.physicalSize = const Size(720, 1600);
      tester.view.devicePixelRatio = 2.0;

      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(360, 800),
          minTextAdapt: true,
          splitScreenMode: true,
          builder: (context, child) {
            return GetMaterialApp(
              initialBinding: LoginBinding(),
              getPages: AppPages.routes,
              localizationsDelegates: const [
                DefaultMaterialLocalizations.delegate,
                DefaultWidgetsLocalizations.delegate,
              ],
              home: const LoginView(),
            );
          },
        ),
      );
      await tester.pumpAndSettle();

      final controller = Get.find<LoginController>();
      expect(controller.currentStep.value, AuthStep.phoneEntry);

      // 1. Test 8334001120 -> OTP Verify
      controller.phoneTextController.text = '8334001120';
      controller.submitPhoneNumber();
      await tester.pumpAndSettle();
      expect(controller.currentStep.value, AuthStep.otpVerify);
      expect(find.text('Enter 4-digit OTP'), findsOneWidget);

      // 2. Go back & test another number -> Sign Up Screen
      controller.goBackToPhoneEntry();
      await tester.pumpAndSettle();
      controller.phoneTextController.text = '9876543210';
      controller.submitPhoneNumber();
      await tester.pumpAndSettle();
      expect(controller.currentStep.value, AuthStep.signUpForm);
      expect(find.text('Registering +91 9876543210'), findsOneWidget);
      expect(find.text('Continue to KYC & Selfie'), findsOneWidget);

      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    testWidgets('KycSubmissionView requires selfie and documents before enabling submit', (tester) async {
      tester.view.physicalSize = const Size(720, 1600);
      tester.view.devicePixelRatio = 2.0;

      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(360, 800),
          minTextAdapt: true,
          splitScreenMode: true,
          builder: (context, child) {
            return GetMaterialApp(
              initialBinding: KycSubmissionBinding(),
              getPages: AppPages.routes,
              localizationsDelegates: const [
                DefaultMaterialLocalizations.delegate,
                DefaultWidgetsLocalizations.delegate,
              ],
              home: const KycSubmissionView(),
            );
          },
        ),
      );
      await tester.pumpAndSettle();

      final controller = Get.find<KycSubmissionController>();
      expect(controller.isSelfieCaptured.value, isFalse);
      expect(controller.canSubmitKyc, isFalse);

      // Capture Selfie
      controller.captureSelfie();
      await tester.pumpAndSettle();
      expect(controller.isSelfieCaptured.value, isTrue);
      expect(find.text('Captured'), findsOneWidget);
      expect(controller.canSubmitKyc, isFalse); // docs still pending

      // Upload all 4 required docs
      for (final doc in controller.requiredDocs) {
        controller.uploadDocument(doc.id);
      }
      await tester.pumpAndSettle();
      expect(controller.canSubmitKyc, isTrue);

      // Verify Others section renders & supports adding/removing images
      expect(find.text('Others'), findsOneWidget);
      expect(find.text('Add Image'), findsOneWidget);

      controller.addSimulatedOtherImage('Commercial Permit');
      await tester.pumpAndSettle();
      expect(controller.otherImages.length, 1);
      expect(find.text('1 added'), findsOneWidget);
      expect(find.text('Commercial Permit'), findsOneWidget);

      controller.removeOtherImage(controller.otherImages.first.id);
      await tester.pumpAndSettle();
      expect(controller.otherImages.isEmpty, isTrue);

      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    testWidgets('OnboardingView renders 3 slides and CTA button', (tester) async {
      tester.view.physicalSize = const Size(720, 1600);
      tester.view.devicePixelRatio = 2.0;

      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(360, 800),
          minTextAdapt: true,
          splitScreenMode: true,
          builder: (context, child) {
            return GetMaterialApp(
              initialBinding: OnboardingBinding(),
              getPages: AppPages.routes,
              localizationsDelegates: const [
                DefaultMaterialLocalizations.delegate,
                DefaultWidgetsLocalizations.delegate,
              ],
              home: const OnboardingView(),
            );
          },
        ),
      );
      await tester.pumpAndSettle();

      final controller = Get.find<OnboardingController>();
      expect(controller.slides.length, 3);
      expect(find.text('Welcome to\nGO JATRA Captain'), findsOneWidget);
      expect(find.text('Next'), findsOneWidget);

      // Advance to slide 2 and 3
      controller.nextOrFinish();
      await tester.pumpAndSettle();
      expect(controller.currentPage.value, 1);

      controller.nextOrFinish();
      await tester.pumpAndSettle();
      expect(controller.currentPage.value, 2);
      expect(find.text('Go to Captain Dashboard'), findsOneWidget);

      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
  });
}
