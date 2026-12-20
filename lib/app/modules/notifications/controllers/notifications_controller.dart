import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../data/services/rider_api_service.dart';
import '../../../routes/app_pages.dart';
import '../../home/controllers/home_controller.dart';
import '../../subscription/models/subscription_models.dart';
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
        final timeLabel = home.totalRemainingSeconds.value > 0
            ? RiderSubscriptionRecord.formatDurationSeconds(
                home.totalRemainingSeconds.value)
            : '${home.remainingSubscriptionDays.value}d';
        if (home.expiringSoon.value) {
          items.add(
            NotificationItem(
              id: 'sub_expiring_soon',
              title: 'Captain Pass Expiring Soon'.tr,
              message:
                  'Only @time remaining on your active pass. Renew early to queue your next pass seamlessly.'
                      .trParams({'time': timeLabel}),
              timeLabel: '2h Alert'.tr,
              category: NotificationCategory.subscription,
              isRead: false,
              actionRoute: Routes.SUBSCRIPTION,
            ),
          );
        } else {
          final queuedNote = home.queuedCount.value > 0
              ? ' (+${home.queuedCount.value} queued)'
              : '';
          items.add(
            NotificationItem(
              id: 'sub_active',
              title: 'Captain Pass Active'.tr,
              message: '@time remaining on your active pass$queuedNote.'
                  .trParams({'time': timeLabel}),
              timeLabel: 'Active'.tr,
              category: NotificationCategory.subscription,
              isRead: true,
              actionRoute: Routes.SUBSCRIPTION,
            ),
          );
        }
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
