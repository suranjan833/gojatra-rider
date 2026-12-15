import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:material_ui/material_ui.dart';

import 'package:gojatrarider/app/data/config/app_typography.dart';
import 'package:gojatrarider/app/data/config/appcolor.dart';
import '../../controllers/bottom_nav_controller.dart';

class CustomBottomBarWidget extends GetView<BottomNavController> {
  const CustomBottomBarWidget({super.key});

  static const Color _activeMintBg = Color(0xFFE8F3EC);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 10.h),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 6.h),
          decoration: BoxDecoration(
            color: AppColors.softWhite,
            borderRadius: BorderRadius.circular(999.r),
            border: Border.all(
              color: AppColors.champagneGold,
              width: 1.w,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 20.r,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Obx(() {
            final current = controller.currentIndex.value;
            return Row(
              children: [
                Expanded(
                  child: _buildNavItem(
                    index: 0,
                    isSelected: current == 0,
                    icon: Iconsax.home_2,
                    activeIcon: Iconsax.home,
                    label: 'Home'.tr,
                  ),
                ),
                Expanded(
                  child: _buildNavItem(
                    index: 1,
                    isSelected: current == 1,
                    icon: Iconsax.wallet_2,
                    activeIcon: Iconsax.wallet_3,
                    label: 'Earnings'.tr,
                  ),
                ),
                Expanded(
                  child: _buildNavItem(
                    index: 2,
                    isSelected: current == 2,
                    icon: Iconsax.routing,
                    activeIcon: Iconsax.routing_2,
                    label: 'Trips'.tr,
                  ),
                ),
                Expanded(
                  child: _buildNavItem(
                    index: 3,
                    isSelected: current == 3,
                    icon: Iconsax.user,
                    activeIcon: Iconsax.user_edit,
                    label: 'Profile'.tr,
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    required bool isSelected,
    required IconData icon,
    required IconData activeIcon,
    required String label,
  }) {
    return InkWell(
      onTap: () {
        HapticFeedback.selectionClick();
        controller.changeTab(index);
      },
      borderRadius: BorderRadius.circular(999.r),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: isSelected ? _activeMintBg : Colors.transparent,
          borderRadius: BorderRadius.circular(999.r),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isSelected ? activeIcon : icon,
              size: 22.sp,
              color: isSelected ? AppColors.deepForestGreen : AppColors.softSlate,
            ),
            SizedBox(height: 3.h),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.cardDetails.copyWith(
                  fontSize: 14.sp,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  color:
                      isSelected ? AppColors.deepForestGreen : AppColors.softSlate,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
