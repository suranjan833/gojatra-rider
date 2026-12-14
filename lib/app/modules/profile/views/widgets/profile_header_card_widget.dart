import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:material_ui/material_ui.dart';

import 'package:gojatrarider/app/data/config/app_typography.dart';
import 'package:gojatrarider/app/data/config/appcolor.dart';
import 'package:gojatrarider/app/data/models/captain_profile_model.dart';
import '../../controllers/profile_controller.dart';

class ProfileHeaderCardWidget extends GetView<ProfileController> {
  const ProfileHeaderCardWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final profile = controller.captainProfile.value;
      final regNo = profile.vehicle.registrationNumber.trim();
      final color = profile.vehicle.color.trim();
      final vehicleSubtitle = [
        if (regNo.isNotEmpty && regNo != '-') regNo,
        if (color.isNotEmpty && color != '-') color,
      ].join(' • ');

      return Container(
        width: double.infinity,
        padding: EdgeInsets.all(14.r),
        decoration: BoxDecoration(
          gradient: AppColors.forestCharcoalGradient,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(
            color: AppColors.champagneGold.withValues(alpha: 0.3),
            width: 1.w,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.deepForestGreen.withValues(alpha: 0.16),
              blurRadius: 14.r,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 48.r,
                  height: 48.r,
                  decoration: BoxDecoration(
                    color: AppColors.champagneGold.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.champagneGold.withValues(alpha: 0.5),
                      width: 1.2.w,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      profile.name.isNotEmpty
                          ? profile.name[0].toUpperCase()
                          : 'C',
                      style: TextStyle(
                        fontSize: 19.sp,
                        color: AppColors.champagneGold,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        profile.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.headingLarge.copyWith(
                          fontSize: 15.5.sp,
                          color: Colors.white,
                        ),
                      ),
                      if (profile.phone.isNotEmpty) ...[
                        SizedBox(height: 1.h),
                        Text(
                          profile.phone,
                          style: TextStyle(
                            fontSize: 11.sp,
                            color: AppColors.stone,
                          ),
                        ),
                      ],
                      SizedBox(height: 5.h),
                      Row(
                        children: [
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 6.w,
                              vertical: 2.h,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.champagneGold.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(5.r),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.star_rounded,
                                  size: 12.sp,
                                  color: AppColors.champagneGold,
                                ),
                                SizedBox(width: 2.w),
                                Text(
                                  '${profile.rating}',
                                  style: TextStyle(
                                    fontSize: 10.sp,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.champagneGold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(width: 6.w),
                          Flexible(
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 7.w,
                                vertical: 2.h,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(5.r),
                              ),
                              child: Text(
                                profile.tier,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 10.sp,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 11.h),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 11.w, vertical: 8.h),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Row(
                children: [
                  Icon(
                    Iconsax.car,
                    size: 16.sp,
                    color: AppColors.champagneGold,
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      vehicleSubtitle.isNotEmpty
                          ? vehicleSubtitle
                          : profile.vehicle.modelName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5.sp,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 8.w,
                      vertical: 3.h,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.champagneGold,
                      borderRadius: BorderRadius.circular(6.r),
                    ),
                    child: Text(
                      profile.vehicle.serviceType.label,
                      style: TextStyle(
                        fontSize: 10.sp,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF14211B),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }
}
