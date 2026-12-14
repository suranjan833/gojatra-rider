enum NotificationCategory {
  subscription,
  kyc,
  ride,
  earnings,
  system,
}

class NotificationItem {
  final String id;
  final String title;
  final String message;
  final String timeLabel;
  final NotificationCategory category;
  final bool isRead;
  final String? actionRoute;

  const NotificationItem({
    required this.id,
    required this.title,
    required this.message,
    required this.timeLabel,
    required this.category,
    this.isRead = false,
    this.actionRoute,
  });

  NotificationItem copyWith({bool? isRead}) {
    return NotificationItem(
      id: id,
      title: title,
      message: message,
      timeLabel: timeLabel,
      category: category,
      isRead: isRead ?? this.isRead,
      actionRoute: actionRoute,
    );
  }
}
