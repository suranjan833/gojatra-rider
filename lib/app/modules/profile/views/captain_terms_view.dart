import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import '../../../data/config/appcolor.dart';
import '../controllers/captain_terms_controller.dart';

class CaptainTermsView extends GetView<CaptainTermsController> {
  const CaptainTermsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: Text(
          'Terms & Captain Policies'.tr,
          style: TextStyle(
            fontFamily: 'Manrope',
            fontSize: 18.sp,
            fontWeight: FontWeight.w800,
            color: AppColors.nearBlack,
          ),
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.errorMessage.value.isNotEmpty &&
            controller.terms.isEmpty) {
          return Center(
            child: Padding(
              padding: EdgeInsets.all(24.r),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Iconsax.info_circle,
                    size: 40.sp,
                    color: AppColors.softSlate,
                  ),
                  SizedBox(height: 12.h),
                  Text(
                    controller.errorMessage.value,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 14.sp,
                      color: AppColors.softSlate,
                    ),
                  ),
                  SizedBox(height: 14.h),
                  ElevatedButton(
                    onPressed: controller.fetchTerms,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.deepForestGreen,
                    ),
                    child: const Text(
                      'Retry',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        if (controller.terms.isEmpty) {
          return Center(
            child: Text(
              'No captain terms published yet.'.tr,
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 14.sp,
                color: AppColors.softSlate,
              ),
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: controller.fetchTerms,
          child: ListView.separated(
            padding: EdgeInsets.all(20.r),
            itemCount: controller.terms.length,
            separatorBuilder: (_, _) => SizedBox(height: 12.h),
            itemBuilder: (context, index) {
              final item = controller.terms[index];
              final title = (item['title'] ?? '').toString();
              final content = (item['content'] ?? '').toString();
              final audience = (item['audience'] ?? 'all').toString();

              return Container(
                padding: EdgeInsets.all(16.r),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(color: AppColors.warmBeige),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 26.w,
                          height: 26.w,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: const Color(0xFFEBF2ED),
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          child: Text(
                            '${index + 1}',
                            style: TextStyle(
                              fontFamily: 'Manrope',
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w800,
                              color: AppColors.deepForestGreen,
                            ),
                          ),
                        ),
                        SizedBox(width: 10.w),
                        Expanded(
                          child: Text(
                            title,
                            style: TextStyle(
                              fontFamily: 'Manrope',
                              fontSize: 14.5.sp,
                              fontWeight: FontWeight.w800,
                              color: AppColors.nearBlack,
                            ),
                          ),
                        ),
                        if (audience == 'rider')
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 8.w,
                              vertical: 3.h,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.stone,
                              borderRadius: BorderRadius.circular(6.r),
                            ),
                            child: Text(
                              'Captain',
                              style: TextStyle(
                                fontFamily: 'Manrope',
                                fontSize: 10.sp,
                                fontWeight: FontWeight.w700,
                                color: AppColors.deepForestGreen,
                              ),
                            ),
                          ),
                      ],
                    ),
                    SizedBox(height: 10.h),
                    Text(
                      content,
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 13.sp,
                        height: 1.5,
                        color: AppColors.softSlate,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      }),
    );
  }
}
