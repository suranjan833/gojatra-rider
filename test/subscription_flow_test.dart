import 'dart:convert';

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:gojatrarider/app/data/services/rider_api_service.dart';
import 'package:gojatrarider/app/modules/home/bindings/home_binding.dart';
import 'package:gojatrarider/app/modules/home/controllers/home_controller.dart';
import 'package:gojatrarider/app/modules/home/views/home_view.dart';
import 'package:gojatrarider/app/modules/subscription/controllers/subscription_controller.dart';
import 'package:gojatrarider/app/modules/subscription/views/subscription_view.dart';
import 'package:gojatrarider/app/routes/app_pages.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

MockClient createSubscriptionMockClient({
  required bool isSubscribed,
  String subscriptionStatus = 'expired',
}) {
  return MockClient((request) async {
    final path = request.url.path;

    if (path.endsWith('/app/api/vehicles/list')) {
      return http.Response(jsonEncode({'success': true, 'data': []}), 200);
    }

    if (path.endsWith('/app/api/rider/dashboard/home')) {
      return http.Response(
        jsonEncode({
          'success': true,
          'message': 'Rider dashboard loaded.',
          'data': {
            'profile': {
              'id': 7,
              'name': 'SBS',
              'account_status': 'active',
              'kyc_status': 'approved',
              'is_verified': true,
              'is_online': isSubscribed,
            },
            'stats': {
              'today_earnings': 450.0,
              'today_trips': 3,
              'rating': 4.9,
              'acceptance_rate': 98,
            },
            'has_active_subscription': isSubscribed,
            'subscription_status': isSubscribed ? 'active' : subscriptionStatus,
            'active_subscription': isSubscribed
                ? {
                    'id': 11,
                    'subscription_code': 'RSUB-TEST1234',
                    'plan_id': 1,
                    'plan_code': 'SUB-BIKE30',
                    'vehicle_type': 'bike',
                    'vehicle_name': 'Go Bike',
                    'amount_paid': 499.0,
                    'payment_mode': 'upi',
                    'txn_reference': 'CF_PAY_999',
                    'duration_days': 30,
                    'starts_at': '2026-12-14 00:00:00',
                    'expires_at': '2027-01-14 00:00:00',
                    'remaining_seconds': 2592000,
                    'remaining_days': 30,
                    'status': 'active',
                  }
                : null,
          },
        }),
        200,
      );
    }

    if (path.endsWith('/app/api/rider/dashboard/duty')) {
      if (request.method == 'GET') {
        return http.Response(
          jsonEncode({
            'success': true,
            'message': 'Duty status fetched.',
            'data': {
              'is_online': false,
              'is_verified': true,
              'kyc_status': 'approved',
              'has_active_subscription': isSubscribed,
              'subscription_status':
                  isSubscribed ? 'active' : subscriptionStatus,
            },
          }),
          200,
        );
      }

      if (!isSubscribed) {
        return http.Response(
          jsonEncode({
            'success': false,
            'message':
                'Your subscription has expired. Please recharge to go online and receive bookings.',
            'data': {
              'subscription_required': true,
              'has_active_subscription': false,
              'subscription_status': 'expired',
            },
          }),
          403,
        );
      }

      return http.Response(
        jsonEncode({
          'success': true,
          'message': 'Duty turned ON. You are now ONLINE.',
          'data': {
            'is_online': true,
            'has_active_subscription': true,
            'subscription_status': 'active',
          },
        }),
        200,
      );
    }

    if (path.endsWith('/app/api/rider/subscriptions/plans')) {
      return http.Response(
        jsonEncode({
          'success': true,
          'message': 'Subscription plans fetched successfully.',
          'data': {
            'rider_vehicle_type': 'bike',
            'active_subscription': null,
            'plans': [
              {
                'id': 1,
                'plan_code': 'SUB-BIKE7',
                'vehicle_type': 'bike',
                'vehicle_name': 'Go Bike',
                'amount': 149,
                'duration_value': 7,
                'duration_unit': 'days',
                'duration_days': 7,
                'status': 'active',
              },
              {
                'id': 2,
                'plan_code': 'SUB-BIKE30',
                'vehicle_type': 'bike',
                'vehicle_name': 'Go Bike',
                'amount': 499,
                'duration_value': 30,
                'duration_unit': 'days',
                'duration_days': 30,
                'status': 'active',
              },
            ],
          },
        }),
        200,
      );
    }

    if (path.endsWith('/app/api/rider/subscriptions/my_subscription')) {
      return http.Response(
        jsonEncode({
          'success': true,
          'message': 'Rider subscription details fetched.',
          'data': {
            'is_subscribed': isSubscribed,
            'active_subscription': isSubscribed
                ? {
                    'id': 11,
                    'subscription_code': 'RSUB-TEST1234',
                    'plan_id': 2,
                    'plan_code': 'SUB-BIKE30',
                    'vehicle_type': 'bike',
                    'vehicle_name': 'Go Bike',
                    'amount_paid': 499,
                    'payment_mode': 'upi',
                    'txn_reference': 'CF_PAY_999',
                    'duration_days': 30,
                    'starts_at': '2026-12-14 00:00:00',
                    'expires_at': '2027-01-14 00:00:00',
                    'remaining_seconds': 2592000,
                    'remaining_days': 30,
                    'status': 'active',
                  }
                : null,
            'history': [
              {
                'id': 5,
                'subscription_code': 'RSUB-OLD1',
                'plan_id': 1,
                'plan_code': 'SUB-BIKE7',
                'vehicle_type': 'bike',
                'vehicle_name': 'Go Bike',
                'amount_paid': 149,
                'payment_mode': 'upi',
                'txn_reference': 'TXN-OLD1',
                'duration_days': 7,
                'starts_at': '2026-12-01 00:00:00',
                'expires_at': '2026-12-08 00:00:00',
                'remaining_seconds': 0,
                'remaining_days': 0,
                'status': 'expired',
              },
            ],
          },
        }),
        200,
      );
    }

    return http.Response(jsonEncode({'success': false, 'message': '404'}), 404);
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() {
    RiderApiService.instance.client = http.Client();
    RiderApiService.instance.authToken = null;
    Get.reset();
  });

  testWidgets(
      'Expired subscription blocks Duty ON and navigates to SubscriptionView',
      (tester) async {
    RiderApiService.instance.client =
        createSubscriptionMockClient(isSubscribed: false);
    RiderApiService.instance.authToken = 'test_jwt_token';

    tester.view.physicalSize = const Size(720, 1600);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(360, 800),
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (context, child) {
          return GetMaterialApp(
            initialBinding: HomeBinding(),
            getPages: AppPages.routes,
            localizationsDelegates: const [
              DefaultMaterialLocalizations.delegate,
              DefaultWidgetsLocalizations.delegate,
            ],
            home: const HomeView(),
          );
        },
      ),
    );
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();

    final home = Get.find<HomeController>();
    expect(home.hasActiveSubscription.value, isFalse);
    expect(home.isOnline.value, isFalse);
    expect(find.text('Subscription Expired • Duty Locked'), findsOneWidget);

    // Trying to toggle Duty ON redirects to SubscriptionView
    await home.toggleDuty();
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();

    expect(home.isOnline.value, isFalse);
    expect(find.byType(SubscriptionView), findsOneWidget);
    expect(find.text('Captain Pass & Plans'), findsOneWidget);
    expect(find.text('Pay ₹149 via Cashfree'), findsOneWidget);

    final subController = Get.find<SubscriptionController>();
    subController.selectPlan(2);
    await tester.pumpAndSettle();
    expect(find.text('Pay ₹499 via Cashfree'), findsOneWidget);
  });

  testWidgets('Active subscription allows turning Duty ON', (tester) async {
    RiderApiService.instance.client =
        createSubscriptionMockClient(isSubscribed: true);
    RiderApiService.instance.authToken = 'test_jwt_token';

    tester.view.physicalSize = const Size(720, 1600);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(360, 800),
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (context, child) {
          return GetMaterialApp(
            initialBinding: HomeBinding(),
            getPages: AppPages.routes,
            localizationsDelegates: const [
              DefaultMaterialLocalizations.delegate,
              DefaultWidgetsLocalizations.delegate,
            ],
            home: const HomeView(),
          );
        },
      ),
    );
    await tester.pumpAndSettle();

    final home = Get.find<HomeController>();
    expect(home.hasActiveSubscription.value, isTrue);
    expect(find.text('Captain Pass Active • 30 day(s) left'), findsOneWidget);

    // Toggle off then on to verify Duty ON succeeds with active subscription
    home.isOnline.value = false;
    final toggleFuture = home.toggleDuty();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Pre-Duty Check'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await toggleFuture;
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(home.isOnline.value, isTrue);
  });
}
