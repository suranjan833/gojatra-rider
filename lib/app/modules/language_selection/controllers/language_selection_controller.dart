import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../data/localization/app_localization.dart';
import '../../../routes/app_pages.dart';

class LanguageOption {
  final String code;
  final String name;
  final String nativeName;
  final String subtitle;

  const LanguageOption({
    required this.code,
    required this.name,
    required this.nativeName,
    required this.subtitle,
  });
}

class LanguageSelectionController extends GetxController {
  final selectedLanguageCode = 'en'.obs;
  final statusBanner = ''.obs;

  @override
  void onInit() {
    super.onInit();
    selectedLanguageCode.value = AppLocale.currentCode;
  }

  final List<LanguageOption> languages = const [
    LanguageOption(
      code: 'en',
      name: 'English',
      nativeName: 'English',
      subtitle: 'Primary app language',
    ),
    LanguageOption(
      code: 'hi',
      name: 'Hindi',
      nativeName: 'हिन्दी',
      subtitle: 'भारत की प्रमुख भाषा',
    ),
    LanguageOption(
      code: 'bn',
      name: 'Bengali',
      nativeName: 'বাংলা',
      subtitle: 'বাংলায় অ্যাপ ব্যবহার করুন',
    ),
  ];

  void selectLanguage(LanguageOption option) {
    HapticFeedback.selectionClick();
    selectedLanguageCode.value = option.code;
    statusBanner.value = '';
    // Apply immediately so the whole app switches language live.
    AppLocale.change(option.code);
  }

  Future<void> continueToLogin() async {
    HapticFeedback.mediumImpact();
    AppLocale.change(selectedLanguageCode.value);
    Get.offAllNamed(Routes.LOGIN);
  }
}
