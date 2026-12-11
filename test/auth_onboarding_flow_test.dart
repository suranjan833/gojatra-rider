import 'dart:convert';

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:gojatrarider/app/data/services/rider_api_service.dart';
import 'package:gojatrarider/app/modules/kyc_document_upload/controllers/kyc_document_upload_controller.dart';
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
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  MockClient createMockApiClient({
    String nextStep = 'signup',
    String kycStatus = 'incomplete',
    String? rejectionReason,
    bool hasSelfie = false,
    Map<String, dynamic>? requiredDocs,
  }) {
    return MockClient((request) async {
      final path = request.url.path;
      if (path.endsWith('/vehicles/list')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'message': 'Vehicle categories fetched successfully.',
            'data': [
              {'id': 1, 'name': 'Go Bike', 'slug': 'bike', 'description': 'Quick 2-wheeler rides', 'is_coming_soon': false},
              {'id': 2, 'name': 'Go Auto', 'slug': 'auto', 'description': 'Auto rickshaw rides', 'is_coming_soon': false},
              {'id': 3, 'name': 'Go Cab', 'slug': 'cab', 'description': 'AC car rides', 'is_coming_soon': false},
              {'id': 4, 'name': 'Go Parcel', 'slug': 'parcel', 'description': 'Doorstep delivery', 'is_coming_soon': false},
              {'id': 5, 'name': 'Go XL', 'slug': 'xl', 'description': 'SUV rides', 'is_coming_soon': true},
            ],
          }),
          200,
        );
      }
      if (path.endsWith('/check_rider')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'message': 'OTP Sent',
            'data': {
              'is_registered': nextStep != 'signup',
              'phone': '9876543210',
              'otp': '4829',
            },
          }),
          200,
        );
      }
      if (path.endsWith('/verify_otp')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'message': 'OTP verified successfully.',
            'data': {
              'token': 'test_jwt_token',
              'progress': {
                'next_step': nextStep,
                'kyc_status': kycStatus,
                'completion_percent': 33,
                'has_selfie': hasSelfie,
                'rejection_reason': rejectionReason,
                'required_docs': requiredDocs ?? {},
              },
            },
          }),
          200,
        );
      }
      if (path.endsWith('/register_profile')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'message': 'Profile saved.',
            'data': {
              'progress': {'next_step': 'kyc_submission', 'completion_percent': 17},
            },
          }),
          200,
        );
      }
      if (path.endsWith('/kyc/upload')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'message': 'Uploaded',
            'data': {
              'progress': {'next_step': 'kyc_submission', 'completion_percent': 67},
            },
          }),
          200,
        );
      }
      if (path.endsWith('/kyc/submit')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'message': 'KYC submitted.',
            'data': {
              'progress': {'next_step': 'pending_approval', 'kyc_status': 'pending_approval'},
            },
          }),
          200,
        );
      }
      if (path.endsWith('/kyc/status')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'message': 'Progress fetched',
            'data': {
              'next_step': nextStep,
              'kyc_status': kycStatus,
              'rejection_reason': rejectionReason,
              'has_selfie': hasSelfie,
              'required_docs': requiredDocs ?? {},
            },
          }),
          200,
        );
      }
      return http.Response('{"success":false,"message":"Not found"}', 404);
    });
  }

  group('Driver Language, Login/SignUp, KYC Selfie & Onboarding Flow', () {
    tearDown(() {
      RiderApiService.instance.clearSession();
      RiderApiService.instance.client = http.Client();
      Get.reset();
    });

    test('LanguageSelectionController applies the chosen language', () {
      final controller = LanguageSelectionController();
      expect(controller.selectedLanguageCode.value, 'en');
      expect(controller.statusBanner.value, '');

      controller.selectLanguage(controller.languages[1]);
      expect(controller.selectedLanguageCode.value, 'hi');

      controller.selectLanguage(controller.languages[2]);
      expect(controller.selectedLanguageCode.value, 'bn');

      controller.selectLanguage(controller.languages[0]);
      expect(controller.selectedLanguageCode.value, 'en');
    });

    testWidgets('LoginView checks phone via API, verifies OTP, and enforces mandatory Sign Up fields', (tester) async {
      RiderApiService.instance.client = createMockApiClient(nextStep: 'signup');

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

      // 1. Submit phone -> moves to OTP step
      controller.phoneTextController.text = '9876543210';
      await controller.submitPhoneNumber();
      await tester.pumpAndSettle();
      expect(controller.currentStep.value, AuthStep.otpVerify);
      expect(find.text('Enter 4-digit OTP'), findsOneWidget);

      // 2. Verify OTP -> moves to mandatory Sign Up form
      controller.otpTextController.text = '4829';
      await controller.verifyOtpAndLogin();
      await tester.pumpAndSettle();
      expect(controller.currentStep.value, AuthStep.signUpForm);
      expect(find.text('Date of Birth *'), findsOneWidget);
      expect(find.text('Emergency Contact Number *'), findsOneWidget);
      expect(find.text('Go XL'), findsOneWidget);
      expect(find.text('Coming Soon'), findsOneWidget);

      // 3. Attempting submit without DOB / Emergency fails validation (stays on signup)
      controller.fullNameController.text = 'SBS';
      await controller.submitSignUp();
      await tester.pumpAndSettle();
      expect(controller.currentStep.value, AuthStep.signUpForm);

      Get.delete<LoginController>(force: true);
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    testWidgets('KycSubmissionView resumes mid-KYC progress and shows Admin rejection banner', (tester) async {
      RiderApiService.instance.client = createMockApiClient(
        nextStep: 'rejected',
        kycStatus: 'rejected',
        rejectionReason: 'Driving Licence photo is blurry',
        hasSelfie: true,
        requiredDocs: {
          'dl': {'uploaded': true, 'status': 'rejected', 'rejection_reason': 'Photo is blurry'},
          'rc': {'uploaded': true, 'status': 'approved', 'rejection_reason': null},
          'id_proof': {'uploaded': true, 'status': 'approved', 'rejection_reason': null},
          'insurance': {'uploaded': false, 'status': 'missing', 'rejection_reason': null},
        },
      );
      RiderApiService.instance.authToken = 'test_jwt_token';
      RiderApiService.instance.latestProgress = {
        'kyc_status': 'rejected',
        'rejection_reason': 'Driving Licence photo is blurry',
        'has_selfie': true,
        'required_docs': {
          'dl': {'uploaded': true, 'status': 'rejected', 'rejection_reason': 'Photo is blurry'},
          'rc': {'uploaded': true, 'status': 'approved', 'rejection_reason': null},
          'id_proof': {'uploaded': true, 'status': 'approved', 'rejection_reason': null},
          'insurance': {'uploaded': false, 'status': 'missing', 'rejection_reason': null},
        },
      };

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
      controller.imagePickerOverride = (_) async => 'mock_kyc_doc.jpg';
      expect(controller.isSelfieCaptured.value, isTrue);
      expect(find.text('Application Rejected — Action Needed'), findsOneWidget);
      expect(find.text('Driving Licence photo is blurry'), findsOneWidget);
      expect(find.text('Re-upload'), findsOneWidget);
      expect(controller.canSubmitKyc, isFalse);

      // Re-upload rejected DL + missing Insurance -> enables submit
      await controller.uploadDocument('dl');
      await controller.uploadDocument('insurance');
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
      expect(controller.canSubmitKyc, isTrue);

      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    testWidgets('Driving Licence opens the two-sided upload page and requires front & back', (tester) async {
      RiderApiService.instance.client = createMockApiClient();
      RiderApiService.instance.authToken = 'test_jwt_token';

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

      final submission = Get.find<KycSubmissionController>();
      final dl = submission.requiredDocs.firstWhere((d) => d.id == 'dl');
      expect(dl.isUploaded.value, isFalse);

      // Tapping the DL card opens a full page, not a dialog/bottom sheet.
      await tester.tap(find.text('Driving Licence *'));
      await tester.pumpAndSettle();
      expect(find.text('Upload Driving Licence'), findsOneWidget);
      expect(find.text('Front Side *'), findsOneWidget);
      expect(find.text('Back Side *'), findsOneWidget);

      final upload = Get.find<KycDocumentUploadController>();
      upload.imagePickerOverride = (_) async => 'mock_dl_front.jpg';

      // Front only is not submittable, and submit must not pop or upload.
      upload.setSideImage('front', 'mock_dl_front.jpg');
      await tester.pumpAndSettle();
      expect(upload.canSubmit, isFalse);
      await upload.submitBothSides();
      await tester.pumpAndSettle();
      expect(find.text('Upload Driving Licence'), findsOneWidget);

      upload.setSideImage('back', 'mock_dl_back.jpg');
      await tester.pumpAndSettle();
      expect(upload.canSubmit, isTrue);
      await upload.submitBothSides();
      await tester.pumpAndSettle();

      // Back on the KYC list, DL is marked uploaded with both previews kept.
      expect(find.text('KYC & Selfie Verification'), findsOneWidget);
      expect(dl.isUploaded.value, isTrue);
      expect(dl.frontPath.value, 'mock_dl_front.jpg');
      expect(dl.backPath.value, 'mock_dl_back.jpg');
      expect(submission.canSubmitKyc, isFalse);

      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    testWidgets('OnboardingView shows a single KYC status page and hides dashboard until approved', (tester) async {
      RiderApiService.instance.client = createMockApiClient(
        nextStep: 'pending_approval',
        kycStatus: 'pending_approval',
      );
      RiderApiService.instance.authToken = 'test_jwt_token';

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
      expect(controller.kycStatus.value, 'pending_approval');
      expect(controller.isApproved, isFalse);
      expect(find.text('Verification pending'), findsOneWidget);
      expect(find.text('PENDING APPROVAL'), findsOneWidget);
      expect(find.text('Go to Captain Dashboard'), findsNothing);
      expect(find.text('Check Status'), findsWidgets);

      // Even calling the dashboard action directly must not navigate while pending.
      controller.goToDashboard();
      await tester.pumpAndSettle();
      expect(find.text('Go to Captain Dashboard'), findsNothing);

      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    testWidgets('OnboardingView shows dashboard action once admin approves', (tester) async {
      RiderApiService.instance.client = createMockApiClient(
        nextStep: 'dashboard',
        kycStatus: 'approved',
      );
      RiderApiService.instance.authToken = 'test_jwt_token';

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

      expect(find.text('APPROVED'), findsOneWidget);
      expect(find.text('Go to Captain Dashboard'), findsOneWidget);

      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
  });
}
