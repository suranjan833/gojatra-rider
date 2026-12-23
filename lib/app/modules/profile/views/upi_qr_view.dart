import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import '../../../data/config/appcolor.dart';
import '../controllers/upi_qr_controller.dart';

class UpiQrView extends GetView<UpiQrController> {
  const UpiQrView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: Text(
          'My Payment UPI QR'.tr,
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

        final hasLocal = controller.localFilePath.value.isNotEmpty;
        final hasRemote = controller.qrUrl.value.isNotEmpty;

        return ListView(
          padding: EdgeInsets.all(20.r),
          children: [
            Container(
              padding: EdgeInsets.all(16.r),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20.r),
                border: Border.all(color: AppColors.warmBeige),
              ),
              child: Column(
                children: [
                  Text(
                    'Direct Rider UPI Payment QR'.tr,
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w800,
                      color: AppColors.nearBlack,
                    ),
                  ),
                  SizedBox(height: 6.h),
                  Text(
                    'Customers will see this QR code at ride completion to pay directly to your UPI account.'.tr,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 12.sp,
                      color: AppColors.softSlate,
                    ),
                  ),
                  SizedBox(height: 18.h),
                  GestureDetector(
                    onTap: controller.pickQrImage,
                    child: Container(
                      width: 220.w,
                      height: 220.w,
                      decoration: BoxDecoration(
                        color: AppColors.stone,
                        borderRadius: BorderRadius.circular(18.r),
                        border: Border.all(color: AppColors.warmBeige),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: hasLocal
                          ? Image.file(
                              File(controller.localFilePath.value),
                              fit: BoxFit.contain,
                            )
                          : hasRemote
                              ? Image.network(
                                  controller.qrUrl.value,
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, _, _) => _placeholder(),
                                )
                              : _placeholder(),
                    ),
                  ),
                  SizedBox(height: 14.h),
                  OutlinedButton.icon(
                    onPressed: controller.pickQrImage,
                    icon: const Icon(Iconsax.gallery_add, color: AppColors.deepForestGreen),
                    label: Text(
                      hasLocal || hasRemote ? 'Change QR Image'.tr : 'Upload UPI QR Image'.tr,
                      style: const TextStyle(
                        fontFamily: 'Manrope',
                        fontWeight: FontWeight.w700,
                        color: AppColors.deepForestGreen,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.deepForestGreen),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 16.h),
            TextField(
              controller: controller.upiIdController,
              decoration: InputDecoration(
                labelText: 'UPI ID (Optional, e.g. name@okaxis)'.tr,
                filled: true,
                fillColor: Colors.white,
                prefixIcon: const Icon(Iconsax.wallet_2, color: AppColors.deepForestGreen),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14.r)),
              ),
            ),
            SizedBox(height: 20.h),
            ElevatedButton(
              onPressed: controller.isSaving.value ? null : controller.saveUpiQr,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.deepForestGreen,
                minimumSize: Size(double.infinity, 52.h),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
              ),
              child: controller.isSaving.value
                  ? const CircularProgressIndicator(color: Colors.white)
                  : Text(
                      'Save Payment QR'.tr,
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
            ),
          ],
        );
      }),
    );
  }

  Widget _placeholder() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Iconsax.scan_barcode, size: 48.sp, color: AppColors.deepForestGreen),
        SizedBox(height: 8.h),
        Text(
          'Tap to pick QR image'.tr,
          style: TextStyle(
            fontFamily: 'Manrope',
            fontSize: 12.5.sp,
            fontWeight: FontWeight.w700,
            color: AppColors.softSlate,
          ),
        ),
      ],
    );
  }
}
