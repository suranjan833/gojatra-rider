import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/config/app_typography.dart';
import '../../../data/config/appcolor.dart';
import '../../../data/localization/app_localization.dart';
import '../../../routes/app_pages.dart';
import '../controllers/profile_controller.dart';
import '../controllers/captain_terms_controller.dart';
import '../controllers/insurance_coverage_controller.dart';
import '../controllers/upi_qr_controller.dart';
import 'captain_terms_view.dart';
import 'insurance_coverage_view.dart';
import 'upi_qr_view.dart';
import 'widgets/profile_header_card_widget.dart';

class ProfileView extends GetView<ProfileController> {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.warmIvory,
      appBar: AppBar(
        backgroundColor: AppColors.warmIvory,
        elevation: 0,
        centerTitle: false,
        title: Text(
          'Captain Profile & Settings'.tr,
          style: AppTypography.headingLarge.copyWith(
            fontSize: 18.sp,
            color: AppColors.nearBlack,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.only(
            left: 16.w,
            right: 16.w,
            top: 8.h,
            bottom: 96.h, // 96dp bottom padding per features.md
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Captain Profile & Vehicle Card
              const ProfileHeaderCardWidget(),
              SizedBox(height: 14.h),

              // Account & Compliance List
              _buildSectionHeader('Compliance & Safety'.tr),
              _buildMenuCard([
                _buildMenuItem(
                  title: 'Captain Subscription Pass'.tr,
                  subtitle: 'View active pass, history & recharge via Cashfree'.tr,
                  icon: Iconsax.crown_1,
                  iconColor: const Color(0xFFB45309),
                  onTap: () => Get.toNamed(Routes.SUBSCRIPTION),
                ),
                const Divider(color: AppColors.stone, height: 1),
                _buildMenuItem(
                  title: 'My Payment UPI QR'.tr,
                  subtitle: 'Upload your UPI QR & ID to receive direct ride payments'.tr,
                  icon: Iconsax.scan_barcode,
                  iconColor: AppColors.deepForestGreen,
                  onTap: () {
                    Get.lazyPut<UpiQrController>(() => UpiQrController());
                    Get.to(() => const UpiQrView());
                  },
                ),
                const Divider(color: AppColors.stone, height: 1),
                _buildMenuItem(
                  title: 'Documents & Verification'.tr,
                  subtitle: 'RC, Driving Licence, Commercial Insurance'.tr,
                  icon: Iconsax.document_text,
                  iconColor: AppColors.deepForestGreen,
                  onTap: () => controller.openDocuments(),
                ),
                const Divider(color: AppColors.stone, height: 1),
                _buildMenuItem(
                  title: 'Insurance & Coverage'.tr,
                  subtitle: '₹5L Health · ₹10L Personal Accident Cover'.tr,
                  icon: Iconsax.health,
                  iconColor: AppColors.deepForestGreen,
                  onTap: () {
                    Get.lazyPut<InsuranceCoverageController>(
                      () => InsuranceCoverageController(),
                    );
                    Get.to(() => const InsuranceCoverageView());
                  },
                ),
                const Divider(color: AppColors.stone, height: 1),
                _buildMenuItem(
                  title: 'Safety Centre & SOS'.tr,
                  subtitle: 'Emergency hotline, trusted contacts & incident reports'.tr,
                  icon: Iconsax.shield_tick,
                  iconColor: AppColors.freshGreen,
                  onTap: () => controller.openSafetyCentre(),
                ),
              ]),
              SizedBox(height: 12.h),

              // App Preferences
              _buildSectionHeader('Preferences'.tr),
              _buildMenuCard([
                Obx(
                  () => _buildMenuItem(
                    title: 'App Language'.tr,
                    subtitle: controller.selectedLanguage.value,
                    icon: Iconsax.language_square,
                    iconColor: AppColors.deepForestGreen,
                    onTap: () => _showLanguageDialog(context),
                  ),
                ),
              ]),
              SizedBox(height: 12.h),

              // Help & Legal
              _buildSectionHeader('Support & Legal'.tr),
              _buildMenuCard([
                _buildMenuItem(
                  title: 'Help & 24/7 Captain Support'.tr,
                  subtitle: 'FAQs, ticket history and phone callback'.tr,
                  icon: Iconsax.headphone,
                  iconColor: AppColors.deepForestGreen,
                  onTap: () {
                    Get.snackbar('Support'.tr, '24/7 Captain Support & Grievance: 9088188440'.tr);
                  },
                ),
                const Divider(color: AppColors.stone, height: 1),
                _buildMenuItem(
                  title: 'Terms of Service & Captain Policies'.tr,
                  subtitle: 'Standard operational guidelines and fare policies'.tr,
                  icon: Iconsax.info_circle,
                  iconColor: AppColors.softSlate,
                  onTap: () {
                    Get.lazyPut<CaptainTermsController>(
                      () => CaptainTermsController(),
                    );
                    Get.to(() => const CaptainTermsView());
                  },
                ),
              ]),
              SizedBox(height: 16.h),

              // Logout Button
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: Size(double.infinity, 48.h),
                  side: const BorderSide(color: AppColors.error),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.r)),
                ),
                onPressed: () {
                  HapticFeedback.mediumImpact();
                  controller.logout();
                },
                icon: Icon(Iconsax.logout, size: 18.sp, color: AppColors.error),
                label: Text(
                  'Log Out of Captain Account'.tr,
                  style: TextStyle(
                    color: AppColors.error,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h, left: 2.w),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 12.sp,
          fontWeight: FontWeight.w700,
          color: AppColors.softSlate,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildMenuCard(List<Widget> children) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.softWhite,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.warmBeige, width: 1.w),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10.r,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }

  Widget _buildMenuItem({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      borderRadius: BorderRadius.circular(16.r),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 13.w, vertical: 10.h),
        child: Row(
          children: [
            Container(
              width: 34.r,
              height: 34.r,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Icon(icon, size: 17.sp, color: iconColor),
            ),
            SizedBox(width: 11.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.nearBlack,
                    ),
                  ),
                  SizedBox(height: 1.h),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10.5.sp,
                      color: AppColors.softSlate,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded, size: 13.sp, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }

  void _showLanguageDialog(BuildContext context) {
    Get.dialog(
      SimpleDialog(
        title: Text('Choose App Language'.tr),
        children: AppLocale.nativeNames.entries.map((entry) {
          return SimpleDialogOption(
            onPressed: () {
              controller.setLanguageCode(entry.key);
              Get.back();
            },
            child: Text(entry.value),
          );
        }).toList(),
      ),
    );
  }
}
