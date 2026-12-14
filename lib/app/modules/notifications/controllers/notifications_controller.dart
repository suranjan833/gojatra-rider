import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../data/services/rider_api_service.dart';
import '../../../routes/app_pages.dart';
import '../../home/controllers/home_controller.dart';
import '../models/notification_item_model.dart';

class NotificationsController extends GetxController {
  final notifications = <NotificationItem>[].obs;
  final selectedFilter = 'All'.obs;

  int get unreadCount => notifications.where((n) => !n.isRead).length;

  List<NotificationItem> get filteredNotifications {
    switch (selectedFilter.value) {
      case 'Unread':
        return notifications.where((n) => !n.isRead).toList();
      case 'Pass':
        return notifications
            .where((n) => n.category == NotificationCategory.subscription)
            .toList();
      case 'KYC':
        return notifications
            .where((n) => n.category == NotificationCategory.kyc)
            .toList();
      default:
        return notifications;
    }
  }

  @override
  void onInit() {
    super.onInit();
    loadNotifications();
  }

  void loadNotifications() {
    final items = <NotificationItem>[];

    if (Get.isRegistered<HomeController>()) {
      final home = Get.find<HomeController>();
      if (!home.hasActiveSubscription.value) {
        final isExpired = home.subscriptionStatus.value == 'expired';
        items.add(
          NotificationItem(
            id: 'sub_alert',
            title: isExpired
                ? 'Subscription Expired'.tr
                : 'Subscription Required'.tr,
            message: isExpired
                ? 'Your Captain pass has expired. Recharge via Cashfree to go online and receive bookings.'
                    .tr
                : 'Activate a Captain subscription pass to turn Duty ON and receive ride requests.'
                    .tr,
            timeLabel: 'Just now'.tr,
            category: NotificationCategory.subscription,
            actionRoute: Routes.SUBSCRIPTION,
          ),
        );
      } else {
        items.add(
          NotificationItem(
            id: 'sub_active',
            title: 'Captain Pass Active'.tr,
            message: '@days day(s) remaining on your active pass.'
                .trParams({'days': '${home.remainingSubscriptionDays.value}'}),
            timeLabel: 'Active'.tr,
            category: NotificationCategory.subscription,
            isRead: true,
            actionRoute: Routes.SUBSCRIPTION,
          ),
        );
      }
    }

    final progress = RiderApiService.instance.latestProgress;
    final kycStatus = (progress?['kyc_status'] ?? 'approved').toString();
    if (kycStatus == 'rejected') {
      items.add(
        NotificationItem(
          id: 'kyc_rejected',
          title: 'KYC Action Required'.tr,
          message: (progress?['rejection_reason'] ??
                  'One or more KYC documents need re-upload.')
              .toString(),
          timeLabel: 'Today'.tr,
          category: NotificationCategory.kyc,
          actionRoute: Routes.KYC_SUBMISSION,
        ),
      );
    } else {
      items.add(
        NotificationItem(
          id: 'kyc_verified',
          title: 'KYC Documents Verified'.tr,
          message:
              'Your driving licence, RC, ID proof & insurance are verified.'.tr,
          timeLabel: 'Verified'.tr,
          category: NotificationCategory.kyc,
          isRead: true,
          actionRoute: Routes.KYC_DOCUMENTS,
        ),
      );
    }

    items.add(
      NotificationItem(
        id: 'welcome_captain',
        title: 'Welcome to GO JATRA Captain'.tr,
        message:
            'Keep your GPS and network active while online for instant ride matching.'
                .tr,
        timeLabel: 'System'.tr,
        category: NotificationCategory.system,
        isRead: true,
      ),
    );

    notifications.assignAll(items);
  }

  void setFilter(String filter) {
    HapticFeedback.selectionClick();
    selectedFilter.value = filter;
  }

  void markAsRead(String id) {
    final idx = notifications.indexWhere((n) => n.id == id);
    if (idx != -1 && !notifications[idx].isRead) {
      notifications[idx] = notifications[idx].copyWith(isRead: true);
    }
  }

  void markAllAsRead() {
    HapticFeedback.selectionClick();
    notifications.assignAll(
      notifications.map((n) => n.copyWith(isRead: true)).toList(),
    );
  }

  void onTapNotification(NotificationItem item) {
    HapticFeedback.selectionClick();
    markAsRead(item.id);
    if (item.actionRoute != null && item.actionRoute!.isNotEmpty) {
      Get.toNamed(item.actionRoute!);
    }
  }
}
