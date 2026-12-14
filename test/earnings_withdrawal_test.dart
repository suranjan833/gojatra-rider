import 'dart:convert';

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:gojatrarider/app/data/services/rider_api_service.dart';
import 'package:gojatrarider/app/modules/earnings/bindings/earnings_binding.dart';
import 'package:gojatrarider/app/modules/earnings/controllers/earnings_controller.dart';
import 'package:gojatrarider/app/modules/earnings/views/earnings_view.dart';
import 'package:gojatrarider/app/modules/withdrawal/controllers/withdrawal_controller.dart';
import 'package:gojatrarider/app/modules/withdrawal/views/withdrawal_view.dart';
import 'package:gojatrarider/app/routes/app_pages.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() {
    RiderApiService.instance.client = http.Client();
    RiderApiService.instance.authToken = null;
    Get.reset();
  });

  testWidgets(
      'Earnings supports week parameter, compact UI, and opens WithdrawalView for Bank/UPI & withdraw',
      (tester) async {
    bool hasBank = false;
    bool hasUpi = false;
    double balance = 1250.0;
    final recordedQueries = <String>[];

    RiderApiService.instance.client = MockClient((request) async {
      final path = request.url.path;

      if (path.endsWith('/app/api/rider/earnings/summary')) {
        recordedQueries.add(request.url.query);
        final period = request.url.queryParameters['period'] ?? 'today';
        final weekOffset =
            int.tryParse(request.url.queryParameters['week_offset'] ?? '0') ??
                0;
        final gross = period == 'week'
            ? (weekOffset == 1 ? 3420.0 : 1850.0)
            : period == 'month'
                ? 8900.0
                : 620.0;

        return http.Response(
          jsonEncode({
            'success': true,
            'message': 'Earnings summary fetched successfully.',
            'data': {
              'period': period,
              'week_offset': weekOffset,
              'date_range': {
                'label': period == 'week'
                    ? (weekOffset == 1 ? '07 Dec - 13 Dec' : '14 Dec - 20 Dec')
                    : 'Today (15 Dec)',
              },
              'stats': {
                'gross_earnings': gross,
                'completed_trips': period == 'week' ? 14 : 4,
                'online_hours': 5.5,
                'cash_collected': 200.0,
                'digital_earnings': gross - 200.0,
                'incentives': 75.0,
                'platform_fee': 0.0,
                'net_balance': balance,
                'withdrawable_balance': balance,
              },
              'payout_account': {
                'has_bank': hasBank,
                'has_upi': hasUpi,
                'account_number_masked': hasBank ? 'SBI • XXXX4321' : 'Not Linked',
                'upi_id': hasUpi ? 'sbs@okicici' : '',
                'payout_status': 'Ready for Settlement',
              },
              'incentives': [
                {
                  'id': 'quest_5_rides',
                  'title': 'Starter Hustle (5 Rides)',
                  'description': 'Complete 5 rides in this period.',
                  'completed_rides': 4,
                  'target_rides': 5,
                  'bonus_amount': 75,
                },
              ],
            },
          }),
          200,
        );
      }

      if (path.endsWith('/app/api/rider/earnings/payout_methods')) {
        if (request.method == 'POST') {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          if (body.containsKey('account_number')) hasBank = true;
          if (body.containsKey('upi_id')) hasUpi = true;
          return http.Response(
            jsonEncode({'success': true, 'message': 'Saved', 'data': {}}),
            200,
          );
        }
        return http.Response(
          jsonEncode({
            'success': true,
            'message': 'Fetched',
            'data': {
              'withdrawable_balance': balance,
              'payout_account': {
                'has_bank': hasBank,
                'has_upi': hasUpi,
                'account_holder_name': hasBank ? 'SBS Captain' : '',
                'bank_name': hasBank ? 'SBI' : '',
                'account_number_masked': hasBank ? 'SBI • XXXX4321' : 'Not Linked',
                'ifsc_code': hasBank ? 'SBIN0001234' : '',
                'upi_id': hasUpi ? 'sbs@okicici' : '',
                'preferred_mode': hasUpi ? 'upi' : 'bank',
              },
              'withdrawals': [],
            },
          }),
          200,
        );
      }

      if (path.endsWith('/app/api/rider/earnings/withdraw')) {
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        final amt = (body['amount'] as num).toDouble();
        balance -= amt;
        return http.Response(
          jsonEncode({
            'success': true,
            'message': 'Withdrawal submitted',
            'data': {'withdrawable_balance': balance},
          }),
          201,
        );
      }

      return http.Response(jsonEncode({'success': false}), 404);
    });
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
            initialBinding: EarningsBinding(),
            getPages: AppPages.routes,
            localizationsDelegates: const [
              DefaultMaterialLocalizations.delegate,
              DefaultWidgetsLocalizations.delegate,
            ],
            home: const EarningsView(),
          );
        },
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('₹620.00'), findsOneWidget);
    expect(find.text('1 Available'), findsOneWidget);

    // Switch to This Week -> shows week selector and passes week_offset
    await tester.tap(find.text('This Week'));
    await tester.pumpAndSettle();
    expect(find.text('₹1850.00'), findsOneWidget);
    expect(find.text('Last Week'), findsOneWidget);

    await tester.tap(find.text('Last Week'));
    await tester.pumpAndSettle();
    expect(find.text('₹3420.00'), findsOneWidget);
    expect(recordedQueries, contains('period=week&week_offset=1'));

    // Open dedicated Withdrawal page
    final earningsController = Get.find<EarningsController>();
    earningsController.openWithdrawalPage();
    await tester.pumpAndSettle();
    expect(find.byType(WithdrawalView), findsOneWidget);
    expect(find.text('₹1250.00'), findsOneWidget);

    // Save UPI ID and submit withdrawal
    final wdr = Get.find<WithdrawalController>();
    wdr.openFormTab('upi');
    await tester.pumpAndSettle();
    wdr.upiController.text = 'sbs@okicici';
    await wdr.saveUpiId();
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();

    wdr.setQuickAmount(500);
    await wdr.submitWithdrawal();
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();

    expect(wdr.withdrawableBalance.value, 750.0);
  });
}
