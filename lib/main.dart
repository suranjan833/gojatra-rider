import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalMaterialLocalizations;
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import 'app/data/config/appcolor.dart';
import 'app/data/localization/app_localization.dart';
import 'app/data/services/rider_api_service.dart';
import 'app/data/services/session_store.dart';
import 'app/routes/app_pages.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Restore the saved Captain session so the app resumes without asking for
  // the language, mobile number or OTP again.
  await SessionStore.init();
  await AppLocale.load();
  RiderApiService.instance.authToken = SessionStore.token;

  final initialLocale = SessionStore.languageCode ?? AppLocale.fallback;
  final initialRoute = SessionStore.hasSession
      ? Routes.SPLASH
      : SessionStore.hasSelectedLanguage
      ? Routes.LOGIN
      : AppPages.INITIAL;

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.white,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  runApp(
    ScreenUtilInit(
      designSize: const Size(360, 800),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return GetMaterialApp(
          title: "Go Jatra Rider",
          debugShowCheckedModeBanner: false,
          enableLog: kDebugMode,
          initialRoute: initialRoute,
          getPages: AppPages.routes,
          translations: AppTranslations(AppLocale.data),
          locale: Locale(
            AppLocale.supported.contains(initialLocale)
                ? initialLocale
                : AppLocale.fallback,
          ),
          fallbackLocale: const Locale(AppLocale.fallback),
          supportedLocales: AppLocale.supported
              .map((code) => Locale(code))
              .toList(),
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          builder: (context, widgetChild) {
            final theme = ThemeData(
              useMaterial3: true,
              textTheme: GoogleFonts.manropeTextTheme(),
              colorScheme: ColorScheme.fromSeed(
                seedColor: AppColors.primary,
                primary: AppColors.primary,
                secondary: AppColors.champagneGold,
                surface: AppColors.surface,
              ),
              scaffoldBackgroundColor: AppColors.background,
              appBarTheme: const AppBarTheme(
                backgroundColor: Colors.white,
                elevation: 0,
                iconTheme: IconThemeData(color: AppColors.textPrimary),
                systemOverlayStyle: SystemUiOverlayStyle.dark,
              ),
            );
            return Theme(
              data: theme,
              child: widgetChild ?? const SizedBox.shrink(),
            );
          },
        );
      },
    ),
  );
}
