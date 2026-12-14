import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/config/app_typography.dart';
import '../../../data/config/appcolor.dart';
import '../controllers/notifications_controller.dart';
import '../models/notification_item_model.dart';

class NotificationsView extends GetView<NotificationsController> {
  const NotificationsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.warmIvory,
      appBar: AppBar(
        backgroundColor: AppColors.warmIvory,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'Notifications'.tr,
          style: AppTypography.headingLarge.copyWith(
            fontSize: 18.sp,
            color: AppColors.nearBlack,
          ),
        ),
        actions: [
          Obx(() {
            if (controller.unreadCount == 0) return const SizedBox.shrink();
            return TextButton(
              onPressed: controller.markAllAsRead,
              child: Text(
                'Mark all read'.tr,
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.deepForestGreen,
                ),
              ),
            );
          }),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            _buildFilterBar(),
            Expanded(
              child: Obx(() {
                final list = controller.filteredNotifications;
                if (list.isEmpty) {
                  return _buildEmptyState();
                }
                return ListView.separated(
                  padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
                  itemCount: list.length,
                  separatorBuilder: (_, _) => SizedBox(height: 10.h),
                  itemBuilder: (_, index) => _buildNotificationCard(list[index]),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterBar() {
    const filters = ['All', 'Unread', 'Pass', 'KYC'];
    return SizedBox(
      height: 44.h,
      child: Obx(() {
        final active = controller.selectedFilter.value;
        return ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
          itemCount: filters.length,
          separatorBuilder: (_, _) => SizedBox(width: 8.w),
          itemBuilder: (_, index) {
            final label = filters[index];
            final isSelected = active == label;
            return GestureDetector(
              onTap: () => controller.setFilter(label),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 14.w),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.deepForestGreen
                      : AppColors.softWhite,
                  borderRadius: BorderRadius.circular(20.r),
                  border: Border.all(
                    color: isSelected
                        ? AppColors.deepForestGreen
                        : AppColors.warmBeige,
                  ),
                ),
                child: Center(
                  child: Text(
                    label.tr,
                    style: TextStyle(
                      fontSize: 11.5.sp,
                      fontWeight: FontWeight.w700,
                      color: isSelected ? Colors.white : AppColors.nearBlack,
                    ),
                  ),
                ),
              ),
            );
          },
        );
      }),
    );
  }

  Widget _buildNotificationCard(NotificationItem item) {
    final (icon, accent) = _styleForCategory(item.category);

    return InkWell(
      onTap: () => controller.onTapNotification(item),
      borderRadius: BorderRadius.circular(16.r),
      child: Container(
        padding: EdgeInsets.all(13.r),
        decoration: BoxDecoration(
          color: item.isRead ? AppColors.softWhite : const Color(0xFFF4F8F5),
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: item.isRead
                ? AppColors.warmBeige
                : AppColors.deepForestGreen.withValues(alpha: 0.35),
            width: 1.w,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 10.r,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 38.r,
              height: 38.r,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(11.r),
              ),
              child: Icon(icon, size: 18.sp, color: accent),
            ),
            SizedBox(width: 11.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13.5.sp,
                            fontWeight: FontWeight.w700,
                            color: AppColors.nearBlack,
                          ),
                        ),
                      ),
                      SizedBox(width: 6.w),
                      Text(
                        item.timeLabel,
                        style: TextStyle(
                          fontSize: 10.sp,
                          color: AppColors.softSlate,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (!item.isRead) ...[
                        SizedBox(width: 6.w),
                        Container(
                          width: 7.r,
                          height: 7.r,
                          decoration: const BoxDecoration(
                            color: AppColors.deepForestGreen,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ],
                  ),
                  SizedBox(height: 3.h),
                  Text(
                    item.message,
                    style: TextStyle(
                      fontSize: 11.5.sp,
                      color: AppColors.softSlate,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24.r),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Iconsax.notification_bing,
              size: 42.sp,
              color: AppColors.softSlate.withValues(alpha: 0.6),
            ),
            SizedBox(height: 10.h),
            Text(
              'No notifications yet'.tr,
              style: AppTypography.headingLarge.copyWith(
                fontSize: 15.sp,
                color: AppColors.nearBlack,
              ),
            ),
            SizedBox(height: 4.h),
            Text(
              'Subscription alerts, KYC updates & ride notices appear here.'.tr,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11.5.sp,
                color: AppColors.softSlate,
              ),
            ),
          ],
        ),
      ),
    );
  }

  (IconData, Color) _styleForCategory(NotificationCategory category) {
    switch (category) {
      case NotificationCategory.subscription:
        return (Iconsax.crown_1, const Color(0xFFB45309));
      case NotificationCategory.kyc:
        return (Iconsax.document_text, AppColors.deepForestGreen);
      case NotificationCategory.ride:
        return (Iconsax.routing, AppColors.freshGreen);
      case NotificationCategory.earnings:
        return (Iconsax.wallet_check, AppColors.deepForestGreen);
      case NotificationCategory.system:
        return (Iconsax.notification, AppColors.softSlate);
    }
  }
}
