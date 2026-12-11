import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:gojatrarider/app/data/localization/app_localization.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await AppLocale.load();
  });

  tearDown(() {
    Get.reset();
  });

  test('loads all three language packs with the same keys', () {
    expect(AppLocale.data.keys, containsAll(['en', 'hi', 'bn']));
    final english = AppLocale.data['en']!;
    expect(english, isNotEmpty);
    expect(AppLocale.data['hi']!.keys.toSet(), english.keys.toSet());
    expect(AppLocale.data['bn']!.keys.toSet(), english.keys.toSet());
    expect(english.values.any((value) => value.isEmpty), isFalse);
  });

  testWidgets('switching locale translates visible text live', (tester) async {
    await tester.pumpWidget(
      GetMaterialApp(
        translations: AppTranslations(AppLocale.data),
        locale: const Locale('en'),
        fallbackLocale: const Locale('en'),
        home: Scaffold(
          body: Builder(
            builder: (context) => Column(
              children: [
                Text('Home'.tr),
                Text(
                  '@count trips'.trParams({'count': '3'}),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('3 trips'), findsOneWidget);

    AppLocale.change('hi');
    await tester.pumpAndSettle();
    expect(find.text('होम'), findsOneWidget);
    expect(find.text('3 यात्राएं'), findsOneWidget);

    AppLocale.change('bn');
    await tester.pumpAndSettle();
    expect(find.text('হোম'), findsOneWidget);
    expect(find.text('3 ট্রিপ'), findsOneWidget);
  });
}
