// import 'package:flutter/material.dart';
// features/review/screens/notifications/widgets/notifications_list.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../../localization/app_localizations.dart';

import '../../../controllers/notification_controller.dart';
import '../../../models/notification_model.dart';
import 'milestone_badge.dart';
import 'notification_action_button.dart';
import 'notification_card.dart';
import 'package:reviews_app/common/widgets/animations/fade_in_slide.dart';

class NotificationList extends StatelessWidget {
  const NotificationList({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = NotificationController.instance;

    return Obx(() {
      if (controller.isLoading.value && controller.notifications.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }

      final notifications = controller.notifications;

      if (notifications.isEmpty) {
        return RefreshIndicator(
          onRefresh: () => controller.fetchNotifications(),
          child: const SingleChildScrollView(
            physics: AlwaysScrollableScrollPhysics(),
            child: SizedBox(height: 500, child: _EmptyNotifications()),
          ),
        );
      }

      return RefreshIndicator(
        onRefresh: () => controller.fetchNotifications(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: ListView.separated(
            controller: controller.scrollController,
            physics: const BouncingScrollPhysics(),
            itemCount:
                notifications.length + (controller.isLoadingMore.value ? 1 : 0),
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              if (index == notifications.length) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(16.0),
                    child: CircularProgressIndicator(),
                  ),
                );
              }
              final notification = notifications[index];
              return _NotificationItem(
                notification: notification,
                index: index,
              );
            },
          ),
        ),
      );
    });
  }
}

class _NotificationItem extends StatelessWidget {
  final NotificationModel notification;
  final int index;

  const _NotificationItem({required this.notification, required this.index});

  @override
  Widget build(BuildContext context) {
    final iconData = _getIconData(notification.type);
    final gradientColors = _getGradientColors(notification.type);
    final actionButton = _getActionButton(notification);
    final milestoneBadge = _getMilestoneBadge(notification);

    return FadeInSlide(
      duration: const Duration(milliseconds: 400),
      delay: Duration(milliseconds: 100 * (index > 10 ? 10 : index)),
      direction: FadeInSlideDirection.bottomToTop,
      child: NotificationCard(
        icon: iconData,
        title: notification.title,
        timeAgo: AppLocalizations.of(
          context,
        ).formatTimeAgo(notification.timestamp),
        description: notification.body,
        gradientColors: gradientColors,
        actionButton: actionButton,
        milestoneBadge: milestoneBadge,
        userAvatars: [notification.senderAvatar],
        isRead: notification.isRead,
        onTap: () => _handleNotificationTap(notification),
      ),
    );
  }

  IconData _getIconData(String type) {
    switch (type) {
      case 'new_review':
        return Icons.rate_review_rounded;
      case 'review_liked':
      case 'comment_liked':
        return Icons.thumb_up_rounded;
      case 'new_comment':
      case 'comment_replied':
        return Icons.comment_rounded;
      case 'new_follower':
        return Icons.person_add_rounded;
      case 'place_featured':
        return Icons.star_rounded;
      default:
        return Icons.notifications_rounded;
    }
  }

  List<Color> _getGradientColors(String type) {
    switch (type) {
      case 'new_review':
        return [Color(0xFF0066CC), Color(0xFF004499)];
      case 'review_liked':
      case 'comment_liked':
        return [Color(0xFFCC0000), Color(0xFF990000)];
      case 'new_comment':
      case 'comment_replied':
        return [Color(0xFF00AA00), Color(0xFF008800)];
      case 'new_follower':
        return [Color(0xFFFF6600), Color(0xFFCC4400)];
      case 'place_featured':
        return [Color(0xFFFFD700), Color(0xFFFFAA00)];
      default:
        return [Color(0xFF666666), Color(0xFF444444)];
    }
  }

  NotificationActionButton? _getActionButton(NotificationModel notification) {
    switch (notification.type) {
      case 'new_review':
        return NotificationActionButton(
          text: txt.viewReview,
          backgroundColor: Color(0xFFE7F3FF),
          textColor: Color(0xFF0066CC),
        );
      case 'new_follower':
        return NotificationActionButton(
          text: txt.followBack,
          backgroundColor: Color(0xFFE7FFE7),
          textColor: Color(0xFF00AA00),
        );
      default:
        return null;
    }
  }

  MilestoneBadge? _getMilestoneBadge(NotificationModel notification) {
    if (notification.type == 'place_featured') {
      return MilestoneBadge(
        icon: Icons.emoji_events_rounded,
        text: txt.featured,
      );
    }
    return null;
  }

  void _handleNotificationTap(NotificationModel notification) {
    if (!notification.isRead) {
      NotificationController.instance.markAsRead(notification.id);
    }

    // Navigate based on notification type
    final controller = NotificationController.instance;
    controller.navigateToNotificationTarget(
      notification.type,
      notification.extraData,
      targetId: notification.targetId,
      targetType: notification.targetType,
    );
  }
}

class _EmptyNotifications extends StatelessWidget {
  const _EmptyNotifications();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.notifications_off_rounded,
            size: 64,
            color: Colors.grey[400],
          ),
          SizedBox(height: 16),
          Text(
            txt.noNotifications,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(color: Colors.grey[600]),
          ),
          SizedBox(height: 8),
          Text(
            txt.noNotificationsMessage,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: Colors.grey[500]),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
