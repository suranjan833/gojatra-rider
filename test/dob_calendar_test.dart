import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:gojatrarider/app/modules/login/bindings/login_binding.dart';
import 'package:gojatrarider/app/modules/login/controllers/login_controller.dart';
import 'package:gojatrarider/app/modules/login/views/login_view.dart';
import 'package:gojatrarider/app/routes/app_pages.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Tapping DOB field opens custom calendar and selects date', (tester) async {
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
    controller.currentStep.value = AuthStep.signUpForm;
    await tester.pumpAndSettle();

    // Tap the Date of Birth field
    await tester.tap(find.text('Tap to select DD/MM/YYYY'));
    await tester.pumpAndSettle();

    // Custom calendar header and days should be visible
    expect(find.text('SELECT DATE OF BIRTH'), findsOneWidget);
    expect(find.text('August 1998'), findsOneWidget);

    // Select day 20
    await tester.tap(find.text('20').last);
    await tester.pumpAndSettle();
    expect(find.text('20 Aug 1998'), findsOneWidget);

    // Confirm date
    await tester.tap(find.text('Confirm Date'));
    await tester.pumpAndSettle();

    expect(controller.dobController.text, '20/08/1998');

    Get.reset();
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('OTP step shows 30s countdown and switches to Resend OTP button', (tester) async {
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
    controller.phoneNumber.value = '9876543210';
    controller.currentStep.value = AuthStep.otpVerify;
    controller.startResendTimer();
    await tester.pump();

    expect(find.text('Resend OTP in 00:30'), findsOneWidget);

    await tester.pump(const Duration(seconds: 30));
    await tester.pump();

    expect(find.text('Resend OTP'), findsOneWidget);

    controller.onClose();
    Get.reset();
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}
