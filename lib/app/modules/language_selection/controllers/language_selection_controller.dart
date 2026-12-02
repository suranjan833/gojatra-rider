import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../data/config/app_config.dart';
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

    if (option.code != 'en') {
      statusBanner.value = 'English is now primary language';
      AppConfig.showInfo(
        title: 'Language Notice',
        message: 'English is now primary language',
      );
    } else {
      statusBanner.value = '';
    }
  }

  Future<void> continueToLogin() async {
    HapticFeedback.mediumImpact();
    if (selectedLanguageCode.value != 'en') {
      AppConfig.showInfo(
        title: 'Language Notice',
        message: 'English is now primary language',
      );
      await Future.delayed(const Duration(milliseconds: 250));
    }
    Get.offAllNamed(Routes.LOGIN);
  }
}
