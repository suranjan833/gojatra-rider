import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/config/app_typography.dart';
import '../../../data/config/appcolor.dart';
import '../controllers/splash_controller.dart';

class SplashView extends GetView<SplashController> {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.warmIvory,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 84.r,
                height: 84.r,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.deepForestGreen.withValues(alpha: 0.25),
                    width: 1.w,
                  ),
                ),
                child: Icon(
                  Iconsax.truck_fast,
                  size: 38.sp,
                  color: AppColors.deepForestGreen,
                ),
              ),
              SizedBox(height: 18.h),
              Text(
                'GO JATRA CAPTAIN',
                style: AppTypography.welcomeLabel.copyWith(
                  fontSize: 12.sp,
                  color: AppColors.deepForestGreen,
                  letterSpacing: 1.1,
                ),
              ),
              SizedBox(height: 28.h),
              SizedBox(
                width: 26.r,
                height: 26.r,
                child: const CircularProgressIndicator(
                  strokeWidth: 2.4,
                  color: AppColors.deepForestGreen,
                ),
              ),
              SizedBox(height: 12.h),
              Obx(
                () => Text(
                  controller.statusText.value,
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.softSlate,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
