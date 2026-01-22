import json
import os

def add_notification_keys(path, lang):
    with open(path, 'r', encoding='utf-8-sig') as f:
        data = json.load(f)
    
    keys_en = {
        "stayUpdated": "Stay updated with reviews and recommendations",
        "noNotifications": "No notifications yet",
        "noNotificationsMessage": "When you get notifications, they'll appear here",
        "viewReview": "View Review",
        "followBack": "Follow Back",
        "featured": "Featured",
        "notificationTitlePlaceFeatured": "Your Place is Featured!",
        "notificationTitlePlaceLiked": "New Like on Your Place",
        "notificationTitleNewComment": "New Comment on Your Place",
        "notificationTitleReply": "New Reply to Your Comment",
        "notificationTitleCommentLiked": "Your Comment Got Liked",
        "notificationTitleNewReview": "New Review on Your Place",
        "notificationTitleReviewLiked": "Your Review Got Liked",
        "notificationTitleNewFollower": "New Follower",
        "notificationTitleNewCommentOnReview": "New Comment on Your Review",
        "markAsRead": "Marked as Read",
        "notificationMarkedAsRead": "Notification marked as read",
        "markAllAsRead": "Mark all as read",
        "notifications": "Notifications"
    }

    keys_ar = {
        "stayUpdated": "ابق على اطلاع بآخر التقييمات والتوصيات",
        "noNotifications": "لا توجد تنبيهات بعد",
        "noNotificationsMessage": "عندما تصلك تنبيهات، ستظهر هنا",
        "viewReview": "عرض التقييم",
        "followBack": "رد المتابعة",
        "featured": "مميز",
        "notificationTitlePlaceFeatured": "تم تمييز مكانك!",
        "notificationTitlePlaceLiked": "إعجاب جديد بمكانك",
        "notificationTitleNewComment": "تعليق جديد على مكانك",
        "notificationTitleReply": "رد جديد على تعليقك",
        "notificationTitleCommentLiked": "تم الإعجاب بتعليقك",
        "notificationTitleNewReview": "تقييم جديد على مكانك",
        "notificationTitleReviewLiked": "تم الإعجاب بتقييمك",
        "notificationTitleNewFollower": "متابع جديد",
        "notificationTitleNewCommentOnReview": "تعليق جديد على تقييمك",
        "markAsRead": "تم التحديد كمقروء",
        "notificationMarkedAsRead": "تم تحديد التنبيه كمقروء",
        "markAllAsRead": "تحديد الكل كمقروء",
        "notifications": "التنبيهات"
    }

    correct_keys = keys_en if lang == 'en' else keys_ar
    data.update(correct_keys)
    
    with open(path, 'w', encoding='utf-8') as f:
        json.dump(data, f, ensure_ascii=False, indent=2)

en_arb = r'c:\Users\pro\StudioProjects\reviews_app\assets\l10n\intl_en.arb'
ar_arb = r'c:\Users\pro\StudioProjects\reviews_app\assets\l10n\intl_ar.arb'

add_notification_keys(en_arb, 'en')
add_notification_keys(ar_arb, 'ar')

print("Notification keys added to ARB files successfully.")
