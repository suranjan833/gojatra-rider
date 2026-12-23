import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import '../../../data/config/appcolor.dart';
import '../controllers/insurance_coverage_controller.dart';

class InsuranceCoverageView extends GetView<InsuranceCoverageController> {
  const InsuranceCoverageView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: Text(
          'Insurance & Coverage'.tr,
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

        final data = controller.data;
        final policy = (data['policy'] as Map<String, dynamic>?) ?? {};
        final motor = (data['motor_insurance'] as Map<String, dynamic>?) ?? {};
        final isCovered = data['is_covered'] == true;
        final healthCover = (policy['health_cover_label'] ?? '₹5 Lakh').toString();
        final accidentCover = (policy['accident_cover_label'] ?? '₹10 Lakh').toString();
        final healthNo = (policy['health_policy_number'] ?? 'GJ-GRP-HLT-2026').toString();
        final accidentNo = (policy['accident_policy_number'] ?? 'GJ-GRP-PA-2026').toString();
        final certUrl = (policy['certificate_url'] ?? '').toString();
        final helpline = (policy['claim_helpline'] ?? '9088188440').toString();
        final motorExpiry = motor['expiry_date']?.toString();

        return ListView(
          padding: EdgeInsets.all(20.r),
          children: [
            Container(
              padding: EdgeInsets.all(16.r),
              decoration: BoxDecoration(
                color: isCovered ? const Color(0xFFEBF2ED) : Colors.amber.shade50,
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(
                  color: isCovered ? AppColors.deepForestGreen : Colors.amber.shade300,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Iconsax.shield_tick,
                    color: isCovered ? AppColors.deepForestGreen : Colors.amber.shade800,
                    size: 28.sp,
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isCovered
                              ? 'Active Captain Protection'.tr
                              : 'Coverage Activates After KYC Approval'.tr,
                          style: TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w800,
                            color: AppColors.nearBlack,
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          (policy['insurer_name'] ?? 'Go Jatra Group Protection').toString(),
                          style: TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: 12.sp,
                            color: AppColors.softSlate,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 16.h),
            _buildCoverCard(
              title: 'Group Health Insurance',
              amount: healthCover,
              policyNo: 'Policy: $healthNo',
              icon: Iconsax.hospital,
            ),
            SizedBox(height: 12.h),
            _buildCoverCard(
              title: 'Group Personal Accident / Term Cover',
              amount: accidentCover,
              policyNo: 'Policy: $accidentNo',
              icon: Iconsax.heart,
            ),
            SizedBox(height: 12.h),
            _buildCoverCard(
              title: 'Commercial Motor Insurance',
              amount: motorExpiry != null && motorExpiry.isNotEmpty
                  ? 'Valid till $motorExpiry'
                  : 'Upload in KYC Documents',
              policyNo: 'Required for active commercial rides',
              icon: Iconsax.car,
            ),
            SizedBox(height: 20.h),
            if (certUrl.isNotEmpty)
              ElevatedButton.icon(
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: certUrl));
                  Get.snackbar(
                    'Policy Certificate',
                    'Certificate download link copied: $certUrl',
                    snackPosition: SnackPosition.BOTTOM,
                  );
                },
                icon: const Icon(Iconsax.document_download, color: Colors.white),
                label: const Text(
                  'Download Policy Certificate',
                  style: TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w700, color: Colors.white),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.deepForestGreen,
                  padding: EdgeInsets.symmetric(vertical: 14.h),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.r)),
                ),
              ),
            SizedBox(height: 12.h),
            OutlinedButton.icon(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: helpline));
                Get.snackbar(
                  'Claim Helpline',
                  'Helpline $helpline copied to clipboard.',
                  snackPosition: SnackPosition.BOTTOM,
                );
              },
              icon: const Icon(Iconsax.call, color: AppColors.deepForestGreen),
              label: Text(
                'Claim Helpline: $helpline',
                style: const TextStyle(
                  fontFamily: 'Manrope',
                  fontWeight: FontWeight.w700,
                  color: AppColors.deepForestGreen,
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.deepForestGreen),
                padding: EdgeInsets.symmetric(vertical: 14.h),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.r)),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildCoverCard({
    required String title,
    required String amount,
    required String policyNo,
    required IconData icon,
  }) {
    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.warmBeige),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22.r,
            backgroundColor: AppColors.stone,
            child: Icon(icon, color: AppColors.deepForestGreen),
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.softSlate,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  amount,
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 17.sp,
                    fontWeight: FontWeight.w800,
                    color: AppColors.nearBlack,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  policyNo,
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 11.5.sp,
                    color: AppColors.softSlate,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
