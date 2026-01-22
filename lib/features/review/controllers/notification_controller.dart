import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;
import 'package:permission_handler/permission_handler.dart';
import 'package:reviews_app/data/repositories/authentication/authentication_repository.dart';
import 'package:reviews_app/features/review/controllers/place_controller.dart';
import 'package:reviews_app/localization/app_localizations.dart';
import 'package:reviews_app/features/review/screens/notifications/notifications.dart';
import 'package:reviews_app/features/review/screens/place_details/place_details.dart';
import 'package:reviews_app/data/repositories/place/place_repository.dart';

import 'package:reviews_app/utils/constants/api_constants.dart';
import '../../../utils/constants/colors.dart';
import 'package:reviews_app/data/repositories/user/user_repository.dart';
import '../models/notification_model.dart';
import 'package:reviews_app/features/review/models/post_model.dart';
import 'package:reviews_app/data/repositories/post/post_repository.dart';
import 'package:reviews_app/features/review/controllers/post_controller.dart';
import 'package:reviews_app/features/review/screens/posts/posts.dart';
import 'package:reviews_app/features/chat/screens/chat_screen.dart';
import 'package:reviews_app/features/chat/controllers/chat_controller.dart';
import 'package:reviews_app/features/review/screens/creator/creator_details.dart';
import 'package:reviews_app/features/personalization/models/user_model.dart';
import 'package:reviews_app/features/personalization/controllers/settings_controller.dart';

class NotificationController extends GetxController {
  static NotificationController get instance => Get.find();
  AppLocalizations get txt => AppLocalizations.of(Get.context!);

  // Observables
  final RxString _userId = RxString('');
  final RxString _userName = RxString('');
  final RxString _userAvatar = RxString('');
  final RxInt _unreadNotificationCount = RxInt(0);
  final RxList<NotificationModel> _notifications = <NotificationModel>[].obs;
  final RxBool _isLoading = RxBool(false);

  // Pagination State
  final RxBool _isLoadingMore = RxBool(false);
  final RxBool _hasMoreNotifications = RxBool(true);
  DocumentSnapshot? _lastNotificationDoc;
  final ScrollController scrollController = ScrollController();

  // Pending Navigation State
  Map<String, dynamic>? _pendingNotificationData;
  String? _pendingTargetType;
  String? _pendingTargetId;
  String? _pendingNotificationType;
  bool _isNavigationPending = false;

  final RxBool _hasNotificationPermission = RxBool(false);

  // Services
  static final FlutterLocalNotificationsPlugin _staticPlugin =
      FlutterLocalNotificationsPlugin();

  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Static storage for initial message to avoid losing it during cold start
  static RemoteMessage? initialMessage;

  // Stream subscriptions
  StreamSubscription? _notificationsSubscription;
  StreamSubscription? _unreadCountSubscription;

  // PRO-LEVEL: Initialization lock to handle cold start intents
  final Completer<void> _initCompleter = Completer<void>();

  // Getters
  RxInt get unreadNotificationCount => _unreadNotificationCount;
  RxList<NotificationModel> get notifications => _notifications;
  RxBool get isLoading => _isLoading;
  RxBool get isLoadingMore => _isLoadingMore;
  RxBool get hasMoreNotifications => _hasMoreNotifications;
  RxBool get hasNotificationPermission => _hasNotificationPermission;
  bool get isAnyNavigationPending => _isNavigationPending;
  String get userId => _userId.value;
  String get userName => _userName.value;
  String get userAvatar => _userAvatar.value;

  @override
  void onInit() {
    super.onInit();
    _initLocalNotifications();

    // Initialize FCM handlers early to capture getInitialMessage
    _configureMessageHandlers();

    // Listen to AuthenticationRepository user changes
    ever(AuthenticationRepository.instance.firebaseUser, (user) {
      if (user != null) {
        _userId.value = user.uid;
        _setCurrentUser(); // Refetch user details (name/avatar)
        _initializeFCM(); // PRO-LEVEL: Ensure FCM is initialized and token is registered
      } else {
        _userId.value = '';
      }
    });

    // Determine initial user state
    final authUser = AuthenticationRepository.instance.authUser;
    if (authUser != null) {
      _userId.value = authUser.uid;
      _setCurrentUser();
      _initializeFCM(); // Initial check
    }

    // Setup Scroll Listener
    scrollController.addListener(_onScroll);
  }

  void setPendingNotification(RemoteMessage message) {
    debugPrint('📌 Storing pending notification for cold start');
    _pendingNotificationType = message.data['type'];
    _pendingNotificationData = message.data;
    _pendingTargetId = message.data['targetId'];
    _pendingTargetType = message.data['targetType'];
    _isNavigationPending = true;
  }

  void processPendingNavigation() async {
    // PRO-LEVEL: Wait for controller to finish its own internal discovery (Local Notifs check)
    debugPrint(
      '⏳ NotificationController: Waiting for initialization before processing navigation...',
    );
    // PRO-LEVEL: Get localizations
    // final T = AppLocalizations.of(Get.context!);

    // Get.snackbar(
    //   txt.notification,
    //   txt.loadingNotification,
    //   snackPosition: SnackPosition.BOTTOM,
    //   backgroundColor: Colors.black87,
    //   colorText: Colors.white,
    //   icon: const Icon(Icons.sync, color: Colors.white),
    //   duration: const Duration(seconds: 2),
    // );
    await _initCompleter.future;

    if (!_isNavigationPending || _pendingNotificationType == null) {
      debugPrint('ℹ️ No pending navigation to process after initialization');
      return;
    }

    final type = _pendingNotificationType!;
    final data = _pendingNotificationData ?? {};
    final tid = _pendingTargetId;
    final ttype = _pendingTargetType;

    // Use a robust delay to ensure NavigationMenu is fully mounted and redirects are finished
    // PRO-LEVEL: Safety loop to ensure we are on a stable route before pushing
    int attempts = 0;
    while (attempts < 15) {
      // Increased attempts for slower cold starts
      final currentRoute = Get.currentRoute;
      debugPrint(
        '🔍 Checking route stability: $currentRoute (Attempt ${attempts + 1})',
      );

      // If we are still on the splash or a transition, wait a bit longer
      // NavigationMenu is usually the goal route
      if (currentRoute.isEmpty ||
          currentRoute == '/' ||
          currentRoute.contains('splash')) {
        await Future.delayed(const Duration(milliseconds: 300));
        attempts++;
        continue;
      }

      // We are on a real screen, safe to push
      break;
    }

    debugPrint('🚀 PRO-LEVEL: Executing coordinated deep link push: $type');
    // Get.snackbar(
    //   txt.notification,
    //   txt.redirectingToContent,
    //   snackPosition: SnackPosition.TOP,
    //   backgroundColor: AppColors.primaryColor,
    //   colorText: Colors.white,
    //   icon: const Icon(Icons.launch, color: Colors.white),
    //   duration: const Duration(seconds: 2),
    // );

    navigateToNotificationTarget(type, data, targetId: tid, targetType: ttype);

    _clearPendingState();
  }

  void _clearPendingState() {
    _pendingNotificationType = null;
    _pendingNotificationData = null;
    _pendingTargetId = null;
    _pendingTargetType = null;
    _isNavigationPending = false;
  }

  // --- HIGHLIGHTING STATE ---
  final RxString highlightId = ''.obs;
  // Auto-clear highlight after delay
  void setHighlightId(String id) {
    highlightId.value = id;
    Future.delayed(const Duration(seconds: 5), () {
      if (highlightId.value == id) highlightId.value = '';
    });
  }

  void _onScroll() {
    if (scrollController.hasClients) {
      final maxScroll = scrollController.position.maxScrollExtent;
      final currentScroll = scrollController.position.pixels;
      if (currentScroll >= maxScroll * 0.9 &&
          !_isLoadingMore.value &&
          _hasMoreNotifications.value) {
        loadMoreNotifications();
      }
    }
  }

  @override
  void onClose() {
    _notificationsSubscription?.cancel();
    _unreadCountSubscription?.cancel();
    scrollController.dispose();
    super.onClose();
  }

  Future<void> _initLocalNotifications() async {
    try {
      const AndroidInitializationSettings initializationSettingsAndroid =
          AndroidInitializationSettings('@mipmap/launcher_icon');

      const DarwinInitializationSettings initializationSettingsIOS =
          DarwinInitializationSettings(
            requestAlertPermission: true,
            requestBadgePermission: true,
            requestSoundPermission: true,
          );

      const InitializationSettings initializationSettings =
          InitializationSettings(
            android: initializationSettingsAndroid,
            iOS: initializationSettingsIOS,
          );

      // Use the static plugin for initialization too
      await _staticPlugin.initialize(
        initializationSettings,
        // This handles notification taps and actions
        onDidReceiveNotificationResponse: (NotificationResponse response) {
          handleNotificationAction(response);
        },
      );

      // Create notification channel for Android
      if (Platform.isAndroid) {
        const AndroidNotificationChannel channel = AndroidNotificationChannel(
          'reviews_channel',
          'Reviews Notifications',
          description: 'Notifications for reviews, comments, and follows',
          importance: Importance.max,
          // priority: Priority.high,
          playSound: true,
          enableVibration: true,
          showBadge: true,
        );

        await _staticPlugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >()
            ?.createNotificationChannel(channel);
      }

      debugPrint('✅ Local notifications initialized with action support');

      // PRO-LEVEL: Check if app was launched from a local notification (Cold Start)
      final NotificationAppLaunchDetails? notificationAppLaunchDetails =
          await _staticPlugin.getNotificationAppLaunchDetails();

      if (notificationAppLaunchDetails != null &&
          notificationAppLaunchDetails.didNotificationLaunchApp) {
        final payload =
            notificationAppLaunchDetails.notificationResponse?.payload;
        if (payload != null) {
          debugPrint(
            '🚀 App launched via Local Notification payload: $payload',
          );
          // Get.snackbar(
          //   '🚀 Intent Found',
          //   'Local Notification payload discovered',
          //   snackPosition: SnackPosition.BOTTOM,
          //   backgroundColor: Colors.blue.withValues(alpha: 0.8),
          //   colorText: Colors.white,
          // );
          try {
            final Map<String, dynamic> payloadData = jsonDecode(payload);
            final String? type = payloadData['type'];
            final Map<String, dynamic> data = Map<String, dynamic>.from(
              payloadData['data'] ?? {},
            );

            // PRO-LEVEL: Ensure 'type' is in the data map for consistency with FCM messages
            if (type != null && !data.containsKey('type')) {
              data['type'] = type;
            }

            // Convert to RemoteMessage-like structure for unified handling
            setPendingNotification(
              RemoteMessage(
                data: Map<String, String>.from(
                  data.map((key, value) => MapEntry(key, value.toString())),
                ),
                notification: RemoteNotification(
                  title:
                      data['title']?.toString() ??
                      data['senderName']?.toString() ??
                      '',
                  body: data['body']?.toString() ?? '',
                ),
              ),
            );
          } catch (e) {
            debugPrint('❌ Error parsing local notification launch payload: $e');
          }
        }
      }

      // If we got here, local intent check is done
      if (!_initCompleter.isCompleted) _initCompleter.complete();
    } catch (e) {
      debugPrint('❌ Error initializing local notifications: $e');
      if (!_initCompleter.isCompleted) _initCompleter.complete();
    }
  }

  // Set current user from authentication
  Future<void> _setCurrentUser() async {
    try {
      final authRepo = AuthenticationRepository.instance;
      final currentUser = authRepo.getUserID;

      if (currentUser.isNotEmpty) {
        _userId.value = currentUser;
        debugPrint('✅ Current user set: $currentUser');

        // Get user details from Firestore
        final userDoc = await _firestore
            .collection('Users')
            .doc(currentUser)
            .get();
        if (userDoc.exists) {
          // ignore: unnecessary_cast
          final userData = userDoc.data() as Map<String, dynamic>?;
          _userName.value = userData?['name'] ?? userData?['Username'] ?? '';
          _userAvatar.value =
              userData?['avatar'] ?? userData?['ProfilePicture'] ?? '';
          debugPrint('✅ User details loaded: ${_userName.value}');
        }

        // PRO-LEVEL: Automatically load notifications and start unread count listener
        await fetchNotifications();
        _listenForUnreadCount();
      } else {
        debugPrint('⚠️ No user logged in yet');
        // Clear data on logout
        _notifications.clear();
        _unreadNotificationCount.value = 0;
        _unreadCountSubscription?.cancel();
      }
    } catch (e) {
      debugPrint('❌ Error setting current user: $e');
    }
  }

  // Initialize FCM and request permissions
  Future<void> _initializeFCM() async {
    try {
      debugPrint('🔄 Initializing FCM...');

      // Request notification permissions
      await _requestNotificationPermissions();

      // Get current FCM token
      String? fcmToken = await _firebaseMessaging.getToken();
      debugPrint('📱 FCM Token: $fcmToken');

      // Register token with server
      if (_userId.value.isNotEmpty) {
        await _registerFcmTokenWithServer(fcmToken ?? '');
      } else {
        debugPrint('⚠️ FCM token or userId is empty, skipping registration');
      }

      // Configure message handlers (Now called in onInit)
      // _configureMessageHandlers();

      // Listen for token refresh
      _firebaseMessaging.onTokenRefresh.listen((newToken) async {
        debugPrint('🔄 FCM token refreshed');
        if (_userId.value.isNotEmpty) {
          await _registerFcmTokenWithServer(newToken);
        }
      });

      debugPrint('✅ FCM initialized successfully');
    } catch (e) {
      debugPrint('❌ Error initializing FCM: $e');
    }
  }

  // Request notification permissions
  Future<void> _requestNotificationPermissions() async {
    try {
      debugPrint('🔔 Requesting notification permissions...');

      if (Platform.isAndroid) {
        // For Android 13+
        final status = await Permission.notification.request();
        _hasNotificationPermission.value = status.isGranted;
        debugPrint('Android notification permission: $status');
      }

      // Firebase permission request
      NotificationSettings settings = await _firebaseMessaging
          .requestPermission(
            alert: true,
            announcement: false,
            badge: true,
            carPlay: false,
            criticalAlert: false,
            provisional: false,
            sound: true,
          );

      _hasNotificationPermission.value =
          settings.authorizationStatus == AuthorizationStatus.authorized;
      debugPrint(
        'Firebase notification permission: ${settings.authorizationStatus}',
      );
    } catch (e) {
      debugPrint('❌ Error requesting notification permissions: $e');
    } finally {
      // Ensure we always complete the init process even on error
      if (!_initCompleter.isCompleted) _initCompleter.complete();
    }
  }

  // Configure FCM message handlers
  void _configureMessageHandlers() {
    // Handle messages when app is in foreground
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint(
        '📨 Foreground message received: ${message.notification?.title}',
      );
      _showLocalNotification(message);
      _handleNewNotification(message);
    });

    // Handle messages when app is opened from background (not terminated)
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      debugPrint(
        '📱 App opened from notification: ${message.notification?.title}',
      );
      _handleNotificationTap(
        message.data['type'] ?? 'default',
        message.data,
        targetId: message.data['targetId'] as String?,
        targetType: message.data['targetType'] as String?,
      );
    });

    // Handle initial notification when app is launched (terminated state)
    // Check if we already have it from main.dart
    if (initialMessage != null) {
      debugPrint(
        '🚀 Handling initial message captured in main.dart: ${initialMessage?.notification?.title}',
      );
      setPendingNotification(initialMessage!);
      initialMessage = null; // Clear so it only happens once
    } else {
      FirebaseMessaging.instance.getInitialMessage().then((
        RemoteMessage? message,
      ) {
        if (message != null) {
          debugPrint(
            '🚀 Initial message on app launch: ${message.notification?.title}',
          );
          setPendingNotification(message);
        }
      });
    }
  }

  // Register FCM token with server
  Future<void> _registerFcmTokenWithServer(String token) async {
    try {
      debugPrint('🔄 Registering FCM token with server...');

      final response = await http.post(
        Uri.parse('${ApiConstants.serverUrl}/register-token'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'userId': _userId.value, 'fcmToken': token}),
      );

      if (response.statusCode == 200) {
        debugPrint('✅ FCM token registered with server');

        // Also update in Firestore for backup
        await _firestore.collection('Users').doc(_userId.value).update({
          'fcmToken': token,
          'fcmTokenUpdatedAt': FieldValue.serverTimestamp(),
        });
      } else {
        debugPrint(
          '❌ Failed to register FCM token: ${response.statusCode} - ${response.body}',
        );
      }
    } catch (e) {
      debugPrint('❌ Error registering FCM token: $e');
      // Fallback: save to Firestore directly
      try {
        await _firestore.collection('Users').doc(_userId.value).update({
          'fcmToken': token,
          'fcmTokenUpdatedAt': FieldValue.serverTimestamp(),
        });
        debugPrint('✅ FCM token saved to Firestore as fallback');
      } catch (firestoreError) {
        debugPrint('❌ Failed to save FCM token to Firestore: $firestoreError');
      }
    }
  }

  // Fetch notifications with pagination
  Future<void> fetchNotifications({int limit = 20}) async {
    if (_userId.value.isEmpty) return;

    try {
      _isLoading.value = true;
      _notifications.clear();
      _lastNotificationDoc = null;
      _hasMoreNotifications.value = true;

      final query = _firestore
          .collection('Users')
          .doc(_userId.value)
          .collection('Notifications')
          .orderBy('timestamp', descending: true)
          .limit(limit);

      final snapshot = await query.get();

      if (snapshot.docs.length < limit) {
        _hasMoreNotifications.value = false;
      }

      if (snapshot.docs.isNotEmpty) {
        _lastNotificationDoc = snapshot.docs.last;
        final newNotifications = _parseNotifications(snapshot.docs);
        _notifications.assignAll(newNotifications);
      }
    } catch (e) {
      debugPrint('❌ Error fetching notifications: $e');
    } finally {
      _isLoading.value = false;
    }
  }

  // Load more notifications
  Future<void> loadMoreNotifications() async {
    if (_userId.value.isEmpty ||
        !_hasMoreNotifications.value ||
        _isLoadingMore.value ||
        _lastNotificationDoc == null) {
      return;
    }

    try {
      _isLoadingMore.value = true;

      final query = _firestore
          .collection('Users')
          .doc(_userId.value)
          .collection('Notifications')
          .orderBy('timestamp', descending: true)
          .startAfterDocument(_lastNotificationDoc!)
          .limit(20);

      final snapshot = await query.get();

      if (snapshot.docs.length < 20) {
        _hasMoreNotifications.value = false;
      }

      if (snapshot.docs.isNotEmpty) {
        _lastNotificationDoc = snapshot.docs.last;
        final newNotifications = _parseNotifications(snapshot.docs);
        _notifications.addAll(newNotifications);
      }
    } catch (e) {
      debugPrint('❌ Error loading more notifications: $e');
    } finally {
      _isLoadingMore.value = false;
    }
  }

  // Helper to parse notifications
  List<NotificationModel> _parseNotifications(
    List<QueryDocumentSnapshot> docs,
  ) {
    final list = <NotificationModel>[];
    for (var doc in docs) {
      try {
        final data = doc.data() as Map<String, dynamic>;
        // Handle different timestamp formats
        DateTime timestamp;
        if (data['timestamp'] is Timestamp) {
          timestamp = (data['timestamp'] as Timestamp).toDate();
        } else if (data['timestamp'] is String) {
          timestamp = DateTime.parse(data['timestamp']);
        } else {
          timestamp = DateTime.now();
        }

        // Create notification model with fallback values
        final notification = NotificationModel(
          id: doc.id,
          type: data['type'] ?? 'general',
          title: data['title'] ?? '',
          body: data['body'] ?? '',
          senderId: data['senderId'] ?? data['senderId'] ?? '',
          senderName: data['senderName'] ?? '',
          senderAvatar: data['senderAvatar'] ?? '',
          targetId: data['targetId'] ?? '',
          targetType: data['targetType'] ?? '',
          isRead: data['isRead'] ?? false,
          timestamp: timestamp,
          extraData: Map<String, dynamic>.from(data['extraData'] ?? {}),
        );
        list.add(notification);
      } catch (e) {
        debugPrint('❌ Error parsing notification ${doc.id}: $e');
      }
    }
    return list;
  }

  // Listen for user notifications from Firestore (Deprecated - removed)
  // void _listenForNotifications() { ... }

  // Listen for unread notification count
  void _listenForUnreadCount() {
    _unreadCountSubscription?.cancel();

    if (_userId.value.isEmpty) return;

    _unreadCountSubscription = _firestore
        .collection('Users')
        .doc(_userId.value)
        .collection('Notifications')
        .where('isRead', isEqualTo: false)
        .snapshots()
        .listen(
          (snapshot) {
            _unreadNotificationCount.value = snapshot.docs.length;
            debugPrint(
              '📊 Unread notifications: ${_unreadNotificationCount.value}',
            );
          },
          onError: (error) {
            debugPrint('❌ Error listening to unread count: $error');
          },
        );
  }

  // showing the notification
  Future<void> _showLocalNotification(RemoteMessage message) async {
    await showStaticLocalNotification(message);
  }

  /// PRO-LEVEL STATIC HANDLER: Can be called from background or foreground
  static Future<void> showStaticLocalNotification(RemoteMessage message) async {
    // ---------------------------------------------------------
    // 🛡️ Filtering Logic (Client-Side)
    // ---------------------------------------------------------
    try {
      // Access SettingsController safely
      if (Get.isRegistered<SettingsController>()) {
        final settings = SettingsController.instance;

        // 1. Master Switch
        if (!settings.enableNotifications.value) {
          debugPrint('🔕 Notification suppressed: Master switch OFF');
          return; // Exit, do not show notification
        }

        // 2. Granular Filtering based on 'type'
        final data = message.data;
        final type = data['type'] ?? 'default';
        bool shouldShow = true;

        switch (type) {
          case 'new_review':
          case 'review_reply':
            shouldShow = settings.enableReviewNotifications.value;
            break;
          case 'review_liked':
          case 'post_liked':
          case 'comment_liked':
          case 'new_like': // Catch-all for likes
          case 'place_liked':
          case 'comment_like':
          case 'reply_like':
            shouldShow = settings.enableLikeNotifications.value;
            break;
          // case 'new_comment':
          // case 'comment_replied':
          case 'new_comment':
          case 'comment_replied':
          case 'new_place_comment':
          case 'post_comment':
          case 'reply':
            shouldShow = settings.enableCommentNotifications.value;
            break;
          // case 'new_follower':
          case 'new_follower':
          case 'follow_accepted':
            shouldShow = settings.enableFollowerNotifications.value;
            break;
          case 'new_message':
          case 'chat_message':
          case 'chat':
            shouldShow = settings.enableMessageNotifications.value;
            break;
          case 'place_featured':
          case 'place_approved':
          case 'new_place':
          case 'new_post':
            shouldShow = settings.enablePlaceNotifications.value;
            break;
          case 'system':
          case 'security':
          case 'admin_notification':
          case 'system_notification':
          case 'account_status':
          case 'role_update':
          case 'admin_broadcast':
            shouldShow = settings.enableSystemNotifications.value;
            break;
          default:
            // Fallback for unknown types (e.g. 'test')
            shouldShow = settings.enableSystemNotifications.value;
        }

        if (!shouldShow) {
          debugPrint(
            '🔕 Notification suppressed: Type [$type] disabled by user',
          );
          return; // Exit
        }
      }
    } catch (e) {
      debugPrint('⚠️ Notification filtering error: $e. Proceeding to show.');
    }
    // ---------------------------------------------------------

    try {
      final data = message.data;
      final title =
          data['senderName'] ??
          message.notification?.title ??
          'New Notification';
      final body = message.notification?.body ?? data['body'] ?? '';
      final type = data['type'] ?? 'default';
      final senderAvatar = data['senderAvatar'] as String? ?? '';
      final senderName = data['senderName'] ?? '';

      // Check if we have an avatar
      final hasAvatar =
          senderAvatar.isNotEmpty && senderAvatar.startsWith('http');

      // Android notification details
      final AndroidNotificationDetails androidDetails =
          AndroidNotificationDetails(
            'reviews_channel',
            'Reviews Notifications',
            channelDescription:
                'Notifications for reviews, comments, and follows',
            importance: Importance.max,
            priority: Priority.high,
            playSound: true,
            enableVibration: true,
            showWhen: true,
            when: DateTime.now().millisecondsSinceEpoch,
            // color: const Color(0xFF25D366), /
            // Use a clean branding color
            color: AppColors.primaryColor,
            largeIcon: hasAvatar ? FilePathAndroidBitmap(senderAvatar) : null,
            icon: '@mipmap/launcher_icon',
            styleInformation: hasAvatar
                ? BigPictureStyleInformation(
                    FilePathAndroidBitmap(senderAvatar),
                    largeIcon: FilePathAndroidBitmap(senderAvatar),
                    contentTitle: senderName.isNotEmpty ? senderName : title,
                    summaryText: body,
                    htmlFormatContentTitle: true,
                    htmlFormatSummaryText: true,
                  )
                : null,
          );

      final NotificationDetails platformChannelSpecifics = NotificationDetails(
        android: androidDetails,
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      );

      // Unique ID for each notification
      final int notificationId = DateTime.now().millisecondsSinceEpoch.hashCode;

      await _staticPlugin.show(
        notificationId,
        title,
        body,
        platformChannelSpecifics,
        payload: jsonEncode({'type': type, 'data': data}),
      );
    } catch (e) {
      debugPrint('❌ Error in static notification handler: $e');
    }
  }

  // Handle notification actions when tapped
  Future<void> handleNotificationAction(NotificationResponse response) async {
    debugPrint('🔘 Notification action tapped: ${response.actionId}');

    try {
      if (response.payload != null) {
        final payloadData = jsonDecode(response.payload!);
        final data = payloadData['data'] ?? {};
        final notificationId = payloadData['notificationId'];

        final actionId = response.actionId ?? 'default';

        switch (actionId) {
          case 'view_action':
            navigateToNotificationTarget(
              data['type'] ?? 'default',
              data,
              targetId: data['targetId'] as String?,
              targetType: data['targetType'] as String?,
            );
            break;

          case 'mark_read_action':
            if (notificationId != null) {
              await markAsRead(notificationId.toString());
              // Show confirmation
              Get.snackbar(
                txt.markAsRead, // 'Marked as Read'
                txt.notificationMarkedAsRead, // 'Notification marked as read'
                snackPosition: SnackPosition.BOTTOM,
                duration: const Duration(seconds: 2),
                backgroundColor: Colors.green,
                colorText: Colors.white,
              );
            }
            break;

          default:
            // Default tap action
            navigateToNotificationTarget(
              data['type'] ?? 'default',
              data,
              targetId: data['targetId'] as String?,
              targetType: data['targetType'] as String?,
            );
        }
      }
    } catch (e) {
      debugPrint('❌ Error handling notification action: $e');
    }
  }

  /// Navigate to the appropriate screen based on notification type
  /// Handles all notification types from foreground, background, and terminated states
  void navigateToNotificationTarget(
    String type,
    Map<String, dynamic> data, {
    String? targetId,
    String? targetType,
  }) {
    try {
      debugPrint('📍 Navigating for notification type: $type');
      debugPrint('📍 Navigation data: $data');
      debugPrint('📍 TargetId: $targetId, TargetType: $targetType');

      // Extract common data with fallbacks and trim everything
      final placeId =
          (data['placeId'] as String? ??
                  data['id'] as String? ??
                  (targetType == 'place' ? targetId : null) ??
                  (data['targetType'] == 'place'
                      ? data['targetId'] as String?
                      : null))
              ?.trim();

      final postId =
          (data['postId'] as String? ??
                  data['id'] as String? ??
                  (targetType == 'post' ? targetId : null) ??
                  (data['targetType'] == 'post'
                      ? data['targetId'] as String?
                      : null))
              ?.trim();

      final userId =
          (data['userId'] as String? ??
                  data['senderId'] as String? ??
                  data['id'] as String? ??
                  (targetType == 'user' ? targetId : null) ??
                  (data['targetType'] == 'user'
                      ? data['targetId'] as String?
                      : null))
              ?.trim();

      final notificationId = (data['notificationId'] as String?)?.trim();

      // Mark notification as read if ID exists
      if (notificationId != null) {
        markAsRead(notificationId);
      }

      // Extract specific IDs for Deep Highlighting
      final commentId =
          (data['commentId'] as String? ??
                  (targetType == 'comment' ? targetId : null) ??
                  (data['targetType'] == 'comment'
                      ? data['targetId'] as String?
                      : null))
              ?.trim();

      final reviewId =
          (data['reviewId'] as String? ??
                  (targetType == 'review' ? targetId : null) ??
                  (data['targetType'] == 'review'
                      ? data['targetId'] as String?
                      : null))
              ?.trim();

      final replyId = (data['replyId'] as String?)
          ?.trim(); // If reply is the target item

      // Navigate based on type
      switch (type) {
        // POST NOTIFICATIONS
        case 'new_post':
        case 'post_report':
          if (postId != null) {
            _navigateToPost(postId);
          } else {
            Get.to(() => const NotificationsScreen());
          }
          break;
        case 'post_liked':
        case 'post_comment':
        case 'comment_like':
        case 'reply': // Added explicit handling
        case 'reply_like': // Added explicit handling
          if (postId != null) {
            // Priority: Highlight reply if available, then comment
            final targetHighlight = replyId ?? commentId;
            _navigateToPost(
              postId,
              scrollToComments: true,
              highlightId: targetHighlight,
            );
          } else {
            Get.to(() => const NotificationsScreen());
          }
          break;

        // CHAT NOTIFICATIONS
        case 'new_message':
        case 'chat_message':
        case 'chat':
          final roomId =
              data['roomId'] as String? ?? data['targetId'] as String?;
          final messageId =
              data['messageId'] as String? ??
              data['id'] as String?; // Extract message ID
          if (roomId != null) {
            _navigateToChat(roomId, data, highlightMessageId: messageId);
          } else {
            Get.to(() => NotificationsScreen());
          }
          break;

        // PLACE NOTIFICATIONS
        case 'new_place':
        case 'place':
          if (placeId != null) {
            _navigateToPlace(placeId);
          } else {
            Get.to(() => const NotificationsScreen());
          }
          break;

        case 'new_review':
        case 'review_liked':
        case 'place_liked':
        case 'review_reply': // Added explicit handling
          if (placeId != null) {
            // Determine initial bottom sheet based on type
            String sheet =
                'review'; // Default for new_review, review_liked, review_reply

            // If it's just a place like, maybe no sheet or 'details'
            if (type == 'place_liked') {
              sheet =
                  'details'; // Or verify if 'details' is valid, otherwise null
            }

            // Highlight Logic:
            // For review_reply, target is the review or the reply itself.
            // Using reviewId or commentId generic highlighter
            final highlight = reviewId ?? commentId ?? data['id'];

            _navigateToPlace(
              placeId,
              initialBottomSheet: sheet,
              highlightId: highlight,
            );
          } else {
            Get.to(() => const NotificationsScreen());
          }
          break;

        // COMMENT NOTIFICATIONS
        case 'new_comment':
        case 'comment_replied':
        case 'new_place_comment':
        case 'comment_liked':
          // CHECK IF THIS IS POST RELATED FIRST
          if (postId != null) {
            final targetHighlight = replyId ?? commentId;
            _navigateToPost(
              postId,
              scrollToComments: true,
              highlightId: targetHighlight,
            );
          } else if (placeId != null) {
            // Determine highlighting target
            final targetHighlight = commentId ?? reviewId;

            String sheetType = 'comment'; // Default to comment sheet
            if (type == 'new_comment') {
              if (reviewId != null) {
                sheetType = 'review';
              }
            }

            _navigateToPlace(
              placeId,
              initialBottomSheet: sheetType,
              highlightId: targetHighlight,
            );
          } else {
            Get.to(() => const NotificationsScreen());
          }
          break;

        // FOLLOW NOTIFICATIONS
        case 'new_follower':
        case 'follow_accepted':
          if (userId != null) {
            _navigateToProfile(userId);
          } else {
            Get.to(() => NotificationsScreen());
          }
          break;

        // FEATURED/GENERAL
        case 'place_featured':
        case 'place_approved':
          if (placeId != null) {
            _navigateToPlace(placeId);
          } else {
            Get.to(() => NotificationsScreen());
          }
          break;
        case 'admin_warning':
        case 'system_removal':
        case 'system_notification':
        case 'admin_notification':
        case 'account_status':
        case 'role_update':
        case 'system':
        case 'top_creator_promotion':
        case 'admin_broadcast':
          _showNotificationDialog(
            data['title'] ?? data['body'] ?? 'Notification',
            data['body'] ?? '',
            data,
            type: type,
            targetId: targetId,
            targetType: targetType,
          );
          break;

        // DEFAULT
        default:
          debugPrint('⚠️ Unknown notification type: $type');
          Get.to(() => NotificationsScreen());
      }
    } catch (e) {
      debugPrint('❌ Error navigating to notification target: $e');
      Get.to(() => NotificationsScreen());
    }
  }

  /// Show a premium, interactive notification dialog
  void _showNotificationDialog(
    String title,
    String body,
    Map<String, dynamic> data, {
    String? type,
    String? targetId,
    String? targetType,
  }) {
    // Determine color and icon based on type
    Color primaryColor = AppColors.primaryColor;
    IconData icon = Icons.notifications_active_rounded;
    String headerText = txt.notificationDialogTitle;

    if (type == 'admin_warning' || type == 'system_removal') {
      primaryColor = Colors.orange.shade700;
      icon = Icons.warning_amber_rounded;
      headerText = txt.adminWarning;
    } else if (type == 'system_notification' || type == 'system') {
      primaryColor = Colors.blue.shade700;
      icon = Icons.info_outline_rounded;
      headerText = txt.systemUpdate;
    } else if (type == 'account_status' || type == 'role_update') {
      primaryColor = AppColors.secondary;
      icon = Icons.security_rounded;
      headerText = txt.accountUpdate;
    }

    // Check if we have a valid target to navigate to
    // Check if we have a valid target to navigate to
    final placeId =
        ((data['placeId']?.toString().isNotEmpty == true)
                ? data['placeId']
                : (targetType == 'place' && targetId?.isNotEmpty == true
                      ? targetId
                      : (data['targetType'] == 'place' &&
                                data['targetId']?.toString().isNotEmpty == true
                            ? data['targetId']
                            : null)))
            ?.toString()
            .trim();

    final postId =
        ((data['postId']?.toString().isNotEmpty == true)
                ? data['postId']
                : (targetType == 'post' && targetId?.isNotEmpty == true
                      ? targetId
                      : (data['targetType'] == 'post' &&
                                data['targetId']?.toString().isNotEmpty == true
                            ? data['targetId']
                            : null)))
            ?.toString()
            .trim();

    final userId =
        ((data['userId']?.toString().isNotEmpty == true)
                ? data['userId']
                : (targetType == 'user' && targetId?.isNotEmpty == true
                      ? targetId
                      : (data['targetType'] == 'user' &&
                                data['targetId']?.toString().isNotEmpty == true
                            ? data['targetId']
                            : null)))
            ?.toString()
            .trim();

    final roomId =
        (data['roomId']?.toString().isNotEmpty == true
                ? data['roomId']
                : (data['targetId']?.toString().isNotEmpty == true
                      ? data['targetId']
                      : null))
            ?.toString()
            .trim();

    debugPrint('🔔 Parsing Notification Target:');
    debugPrint('   - Payload: $data');
    debugPrint('   - Extracted placeId: "$placeId"');
    debugPrint('   - Extracted postId: "$postId"');

    final canNavigate =
        placeId != null ||
        postId != null ||
        (userId != null && targetType == 'user') ||
        (roomId != null && (type == 'chat' || targetType == 'chat'));

    final context = Get.context;

    Get.dialog(
      Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: Container(
          decoration: BoxDecoration(
            color: context != null
                ? Theme.of(context).cardColor.withValues(alpha: 0.95)
                : Colors.white.withValues(alpha: 0.95),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: primaryColor.withValues(alpha: 0.3),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: primaryColor.withValues(alpha: 0.2),
                blurRadius: 20,
                spreadRadius: 5,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header Gradient
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [primaryColor, primaryColor.withValues(alpha: 0.8)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(24),
                    topRight: Radius.circular(24),
                  ),
                ),
                child: Icon(icon, color: Colors.white, size: 48),
              ),

              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Text(
                      headerText,
                      style: context != null
                          ? Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: primaryColor,
                            )
                          : TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: primaryColor,
                            ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      title,
                      style: context != null
                          ? Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            )
                          : const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      body,
                      style: context != null
                          ? Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Colors.grey.shade600,
                              height: 1.5,
                            )
                          : TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade600,
                              height: 1.5,
                            ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 32),

                    // Actions
                    if (canNavigate)
                      Row(
                        children: [
                          Expanded(
                            child: TextButton(
                              onPressed: () => Get.back(),
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  side: BorderSide(color: Colors.grey.shade300),
                                ),
                              ),
                              child: Text(
                                txt.dismiss,
                                style: TextStyle(color: Colors.grey.shade700),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () {
                                Get.back();
                                // Perform the original navigation
                                _performDelayedNavigation(
                                  data,
                                  targetId: targetId,
                                  targetType: targetType,
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primaryColor,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 0,
                              ),
                              child: Text(
                                txt.viewContent,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ],
                      )
                    else
                      SizedBox(
                        width: double.infinity,
                        child: TextButton(
                          onPressed: () => Get.back(),
                          style: TextButton.styleFrom(
                            backgroundColor: Colors.grey.shade100,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            txt.dismiss, // or 'Close'
                            style: TextStyle(
                              color: Colors.grey.shade800,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: true,
    );
  }

  /// Helper to perform navigation after dialog dismissal
  void _performDelayedNavigation(
    Map<String, dynamic> data, {
    String? targetId,
    String? targetType,
  }) {
    final placeId =
        data['placeId'] as String? ??
        (targetType == 'place' ? targetId : null) ??
        (data['targetType'] == 'place' ? data['targetId'] as String? : null);

    final postId =
        data['postId'] as String? ??
        (targetType == 'post' ? targetId : null) ??
        (data['targetType'] == 'post' ? data['targetId'] as String? : null);

    final userId =
        data['userId'] as String? ??
        data['senderId'] as String? ??
        (targetType == 'user' ? targetId : null) ??
        (data['targetType'] == 'user' ? data['targetId'] as String? : null);

    final roomId = data['roomId'] as String? ?? data['targetId'] as String?;

    if (userId != null && targetType == 'user') {
      _navigateToProfile(userId);
    } else if (placeId != null) {
      _navigateToPlace(placeId);
    } else if (postId != null) {
      _navigateToPost(postId);
    } else if (roomId != null &&
        (data['type'] == 'chat' || targetType == 'chat')) {
      _navigateToChat(roomId, data);
    } else {
      Get.to(() => const NotificationsScreen());
    }
  }

  /// Navigate to post details
  void _navigateToPost(
    String postId, {
    bool scrollToComments = false,
    String? highlightId,
  }) async {
    try {
      debugPrint(
        '📍 Navigating to post: $postId (scrollToComments: $scrollToComments, highlight: $highlightId)',
      );

      if (highlightId != null) setHighlightId(highlightId);

      final postController = PostController.instance;

      // 1. Try to find in memory first
      var post = postController.allPosts.firstWhereOrNull(
        (p) => p.id == postId,
      );

      // 2. If not in memory (e.g., cold start), fetch from repository
      if (post == null) {
        debugPrint('🔍 Post not in memory, fetching from repository...');
        final postRepo = Get.isRegistered<PostRepository>()
            ? PostRepository.instance
            : Get.put(PostRepository());
        post = await postRepo.getPostById(postId);
      }

      if (post != null) {
        // Navigate to posts screen first if not already there
        if (Get.currentRoute != '/PostsScreen') {
          Get.to(() => const PostsScreen());
        }

        // Then show post details
        await Future.delayed(const Duration(milliseconds: 300));
        postController.showPostDetails(
          Get.context!,
          post,
          scrollToComments: scrollToComments,
        );
      } else {
        debugPrint('⚠️ Post not found: $postId');
        Get.to(() => NotificationsScreen());
      }
    } catch (e) {
      debugPrint('❌ Error navigating to post: $e');
      Get.to(() => const PostsScreen());
    }
  }

  /// Navigate to chat details
  void _navigateToChat(
    String roomId,
    Map<String, dynamic> data, {
    String? highlightMessageId,
  }) async {
    try {
      debugPrint(
        '📍 Navigating to chat room: $roomId (highlight: $highlightMessageId)',
      );

      if (highlightMessageId != null) setHighlightId(highlightMessageId);

      // 1. Ensure ChatController is initialized
      if (!Get.isRegistered<ChatController>()) {
        Get.put(ChatController());
      }

      // 2. Extract or Fetch target user details
      final otherUserId = data['senderId'] as String?;
      if (otherUserId == null) {
        Get.to(() => NotificationsScreen());
        return;
      }

      // If we have minimal user data in payload, use it
      UserModel targetUser = UserModel(
        id: otherUserId,
        firstName: data['senderName']?.split(' ').first ?? 'User',
        lastName: data['senderName']?.split(' ').length > 1
            ? data['senderName'].split(' ').sublist(1).join(' ')
            : '',
        userName: '',
        email: '',
        phoneNumber: '',
        profilePicture: data['senderAvatar'] ?? '',
      );

      // Optionally fetch full user details if needed
      final freshUser = await UserRepository.instance.fetchUserById(
        otherUserId,
      );
      if (freshUser.id != null) {
        targetUser = freshUser;
      }

      // 3. Navigate to ChatScreen
      Get.to(() => ChatScreen(roomId: roomId, targetUser: targetUser));
    } catch (e) {
      debugPrint('❌ Error navigating to chat: $e');
      Get.to(() => NotificationsScreen());
    }
  }

  /// Navigate to place details
  void _navigateToPlace(
    String placeId, {
    String? initialBottomSheet,
    String? highlightId,
  }) async {
    try {
      debugPrint(
        '📍 Navigating to place: $placeId (sheet: $initialBottomSheet, highlight: $highlightId)',
      );

      if (highlightId != null) setHighlightId(highlightId);

      // Get place from repository
      // final place = await placeRepo.getPlaceById(placeId);
      var place = PlaceController.instance.places.firstWhereOrNull(
        (p) => p.id == placeId,
      );

      if (place == null) {
        final placeRepo = Get.isRegistered<PlaceRepository>()
            ? PlaceRepository.instance
            : Get.put(PlaceRepository());
        place = await placeRepo.getPlaceById(placeId);
      }

      if (place != null) {
        await Future.delayed(const Duration(milliseconds: 300));
        Get.to(
          () => PlaceDetailsScreen(
            place: place!,
            initialBottomSheet: initialBottomSheet,
            highlightId: highlightId,
          ),
        );
      } else {
        debugPrint('⚠️ Place not found: $placeId');
        Get.snackbar(
          txt.contentNotFound,
          txt.contentProbablyDeleted,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.withValues(alpha: 0.1),
          colorText: Colors.red,
          duration: const Duration(seconds: 3),
        );
        Get.to(() => NotificationsScreen());
      }
    } catch (e) {
      debugPrint('❌ Error navigating to place: $e');
      Get.to(() => NotificationsScreen());
    }
  }

  /// Navigate to user profile
  void _navigateToProfile(String userId) async {
    try {
      debugPrint('📍 Navigating to profile: $userId');

      // Use CreatorDetailsScreen for professional looking profile view
      final userRepo = UserRepository.instance;
      final user = await userRepo.fetchUserById(userId);

      if (user.id != null) {
        Get.to(() => CreatorDetailsScreen(creator: user));
      } else {
        Get.to(() => NotificationsScreen());
      }
    } catch (e) {
      debugPrint('❌ Error navigating to profile: $e');
      Get.to(() => NotificationsScreen());
    }
  }

  // Handle new notification from FCM
  void _handleNewNotification(RemoteMessage message) {
    try {
      final data = message.data;
      final notification = NotificationModel(
        id: 'temp_${DateTime.now().millisecondsSinceEpoch}',
        type: data['type'] ?? 'general',
        title: message.notification?.title ?? data['title'] ?? '',
        body: message.notification?.body ?? data['body'] ?? '',
        senderId: data['senderId'] ?? '',
        senderName: data['senderName'] ?? '',
        senderAvatar: data['senderAvatar'] ?? '',
        targetId: data['targetId'] ?? '',
        targetType: data['targetType'] ?? '',
        isRead: false,
        timestamp: DateTime.now(),
        extraData: data,
      );

      // Add to notifications list
      _notifications.insert(0, notification);

      // Update unread count
      _unreadNotificationCount.value++;

      debugPrint('📨 New notification handled: ${notification.title}');

      // Show in-app snackbar for important notifications
      // if (data['type'] != 'general') {
      //   Get.snackbar(
      //     notification.title,
      //     notification.body,
      //     snackPosition: SnackPosition.TOP,
      //     duration: const Duration(seconds: 3),
      //     backgroundColor: Colors.blueAccent.withValues(alpha: 0.9),
      //     colorText: Colors.white,
      //     onTap: (snack) {
      //       _handleNotificationTap(notification.type, notification.extraData);
      //     },
      //   );
      // }
    } catch (e) {
      debugPrint('❌ Error handling new notification: $e');
    }
  }

  // Handle notification tap
  void _handleNotificationTap(
    String? type,
    Map<String, dynamic>? data, {
    String? targetId,
    String? targetType,
  }) {
    // If user is not set yet, store as pending
    if (_userId.value.isEmpty) {
      debugPrint('⚠️ User not set, storing pending notification navigation');
      _pendingNotificationType = type ?? 'default';
      _pendingNotificationData = data;
      _pendingTargetId = targetId;
      _pendingTargetType = targetType;
      _isNavigationPending = true;
      return;
    }

    try {
      debugPrint('👆 Notification tapped - Type: $type');
      debugPrint('👆 Notification data: $data');

      // If no type provided, go to notifications screen
      if (type == null || type.isEmpty || type == 'default') {
        Get.to(() => NotificationsScreen());
        return;
      }

      // If data is provided, use it directly (from background/terminated)
      if (data != null && data.isNotEmpty) {
        navigateToNotificationTarget(
          type,
          data,
          targetId: targetId,
          targetType: targetType,
        );
        return;
      }

      // Otherwise, try to parse from payload (from local notification)
      try {
        final payloadData = jsonDecode(type);
        final notificationType = payloadData['type'] ?? 'default';
        final notificationData = payloadData['data'] ?? {};
        navigateToNotificationTarget(
          notificationType,
          notificationData,
          targetId: targetId ?? payloadData['targetId'],
          targetType: targetType ?? payloadData['targetType'],
        );
      } catch (e) {
        // If parsing fails, treat type as the notification type
        navigateToNotificationTarget(
          type,
          data ?? {},
          targetId: targetId,
          targetType: targetType,
        );
      }
    } catch (e) {
      debugPrint('❌ Error handling notification tap: $e');
      Get.to(() => NotificationsScreen());
    }
  }

  // Load user notifications (manual refresh)
  Future<void> loadUserNotifications() async {
    if (_userId.value.isEmpty) {
      debugPrint('⚠️ Cannot load notifications: userId is empty');
      return;
    }

    _isLoading.value = true;
    debugPrint('🔄 Manually loading notifications...');

    try {
      final snapshot = await _firestore
          .collection('Users')
          .doc(_userId.value)
          .collection('Notifications')
          .orderBy('timestamp', descending: true)
          .limit(50)
          .get();

      final loadedNotifications = <NotificationModel>[];
      for (var doc in snapshot.docs) {
        try {
          final data = doc.data();

          // Handle different timestamp formats
          DateTime timestamp;
          if (data['timestamp'] is Timestamp) {
            timestamp = (data['timestamp'] as Timestamp).toDate();
          } else if (data['timestamp'] is String) {
            timestamp = DateTime.parse(data['timestamp']);
          } else {
            timestamp = DateTime.now();
          }

          final notification = NotificationModel(
            id: doc.id,
            type: data['type'] ?? 'general',
            title: data['title'] ?? '',
            body: data['body'] ?? '',
            senderId: data['senderId'] ?? '',
            senderName: data['senderName'] ?? '',
            senderAvatar: data['senderAvatar'] ?? '',
            targetId: data['targetId'] ?? '',
            targetType: data['targetType'] ?? '',
            isRead: data['isRead'] ?? false,
            timestamp: timestamp,
            extraData: Map<String, dynamic>.from(data['extraData'] ?? {}),
          );

          loadedNotifications.add(notification);
        } catch (e) {
          debugPrint('❌ Error parsing notification ${doc.id}: $e');
        }
      }

      _notifications.value = loadedNotifications;
      debugPrint(
        '✅ Loaded ${loadedNotifications.length} notifications manually',
      );
    } catch (e) {
      debugPrint('❌ Error loading notifications: $e');
      Get.snackbar(
        txt.error,
        txt.failedToLoadNotifications,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      _isLoading.value = false;
    }
  }

  Future<bool> sendNewReviewNotification({
    required String placeOwnerId,
    required String placeId,
    required String placeName,
    required double rating,
    required String reviewText,
  }) async {
    return await sendNotification(
      toUserId: placeOwnerId,
      type: 'new_review',
      title: txt.notificationTitleNewReview,
      body: txt.notificationBodyNewReview(
        _userName.value,
        placeName,
        reviewText,
        rating: rating.toInt(),
      ),
      targetId: placeId,
      targetType: 'place',
      extraData: {
        'placeId': placeId,
        'placeName': placeName,
        'rating': rating.toString(),
        'reviewText': reviewText,
        'click_action': 'FLUTTER_NOTIFICATION_CLICK',
      },
    );
  }

  Future<bool> sendReviewLikedNotification({
    required String reviewAuthorId,
    required String reviewId,
    required String placeId,
    required int likeCount,
  }) async {
    return await sendNotification(
      toUserId: reviewAuthorId,
      type: 'review_liked',
      title: txt.notificationTitleReviewLiked,
      body: txt.notificationBodyReviewLiked(_userName.value, ''),
      targetId: reviewId,
      targetType: 'review',
      extraData: {
        'reviewId': reviewId,
        'placeId': placeId,
        'likeCount': likeCount.toString(),
        'click_action': 'FLUTTER_NOTIFICATION_CLICK',
      },
    );
  }

  Future<bool> sendNewCommentNotification({
    required String reviewAuthorId,
    required String reviewId,
    required String placeId,
    required String placeName,
    required String commentId,
    required String commentText,
  }) async {
    return await sendNotification(
      toUserId: reviewAuthorId,
      type: 'new_comment',
      title: txt.notificationTitleNewComment,
      body: txt.notificationBodyNewComment(
        _userName.value,
        placeName,
        commentText,
      ),
      targetId: reviewId,
      targetType: 'review',
      extraData: {
        'reviewId': reviewId,
        'placeId': placeId,
        'commentId': commentId,
        'commentText': commentText,
        'click_action': 'FLUTTER_NOTIFICATION_CLICK',
      },
    );
  }

  Future<bool> sendCommentReplyNotification({
    required String parentCommentAuthorId,
    required String commentId,
    required String parentCommentId,
    required String placeId,
    required String replyText,
  }) async {
    return await sendNotification(
      toUserId: parentCommentAuthorId,
      type: 'comment_replied',
      title: txt.notificationTitleReply,
      body: txt.notificationBodyReply(_userName.value, replyText),
      targetId: parentCommentId,
      targetType: 'comment',
      extraData: {
        'commentId': commentId,
        'parentCommentId': parentCommentId,
        'placeId': placeId,
        'replyText': replyText,
        'click_action': 'FLUTTER_NOTIFICATION_CLICK',
      },
    );
  }

  Future<bool> sendReviewReplyNotification({
    required String reviewAuthorId,
    required String reviewId,
    required String placeId,
    required String replyText,
  }) async {
    return await sendNotification(
      toUserId: reviewAuthorId,
      type: 'review_reply',
      title: txt.notificationTitleReply,
      body: txt.notificationBodyReply(_userName.value, replyText),
      targetId: reviewId,
      targetType: 'review',
      extraData: {
        'reviewId': reviewId,
        'placeId': placeId,
        'replyText': replyText,
        'click_action': 'FLUTTER_NOTIFICATION_CLICK',
      },
    );
  }

  Future<bool> sendPlaceFeaturedNotification({
    required String placeOwnerId,
    required String placeId,
    required String placeName,
  }) async {
    return await sendNotification(
      toUserId: placeOwnerId,
      type: 'place_featured',
      title: txt.notificationTitlePlaceFeatured,
      body: txt.notificationBodyPlaceFeatured(placeName),
      // senderName: 'Reviews App',
      senderName: 'Reviews App',
      senderAvatar: '',
      targetId: placeId,
      targetType: 'place',
      extraData: {
        'placeId': placeId,
        'placeName': placeName,
        'click_action': 'FLUTTER_NOTIFICATION_CLICK',
      },
    );
  }

  Future<bool> sendPlaceLikedNotification({
    required String placeOwnerId,
    required String placeId,
    required String placeName,
  }) async {
    return await sendNotification(
      toUserId: placeOwnerId,
      type: 'place_liked',
      title: txt.notificationTitlePlaceLiked,
      body: txt.notificationBodyPlaceLiked(_userName.value, placeName),
      targetId: placeId,
      targetType: 'place',
      extraData: {
        'placeId': placeId,
        'placeName': placeName,
        'click_action': 'FLUTTER_NOTIFICATION_CLICK',
      },
    );
  }

  Future<bool> sendPlaceCommentNotification({
    required String placeOwnerId,
    required String placeId,
    required String placeName,
    required String commentId,
    required String commentText,
  }) async {
    debugPrint('notification sent');
    return await sendNotification(
      toUserId: placeOwnerId,
      type: 'new_place_comment',
      title: txt.notificationTitleNewComment,
      body: txt.notificationBodyNewComment(
        _userName.value,
        placeName,
        commentText,
      ),
      targetId: placeId,
      targetType: 'place',
      extraData: {
        'placeId': placeId,
        'placeName': placeName,
        'commentId': commentId,
        'commentText': commentText,
        'click_action': 'FLUTTER_NOTIFICATION_CLICK',
      },
    );
  }

  Future<bool> sendCommentLikedNotification({
    required String commentAuthorId,
    required String placeId,
    required String commentId,
    required String commentText,
  }) async {
    return await sendNotification(
      toUserId: commentAuthorId,
      type: 'comment_liked',
      title: txt.notificationTitleCommentLiked,
      body: txt.notificationBodyCommentLiked(_userName.value, commentText),
      targetId: placeId,
      targetType: 'place',
      extraData: {
        'placeId': placeId,
        'commentId': commentId,
        'commentText': commentText,
        'click_action': 'FLUTTER_NOTIFICATION_CLICK',
      },
    );
  }

  // Mark notification as read
  Future<void> markAsRead(String notificationId) async {
    try {
      if (_userId.value.isEmpty) return;

      await _firestore
          .collection('Users')
          .doc(_userId.value)
          .collection('Notifications')
          .doc(notificationId)
          .update({'isRead': true});

      // Update local state
      final index = _notifications.indexWhere((n) => n.id == notificationId);
      if (index != -1) {
        _notifications[index] = _notifications[index].copyWith(isRead: true);
        _notifications.refresh();
      }

      // Update unread count
      if (_unreadNotificationCount.value > 0) {
        _unreadNotificationCount.value--;
      }
    } catch (e) {
      debugPrint('Error marking notification as read: $e');
    }
  }

  // Mark specific notifications as read by type
  Future<void> markNotificationsAsReadByType(String type) async {
    try {
      if (_userId.value.isEmpty) return;

      final batch = _firestore.batch();
      final notifications = await _firestore
          .collection('Users')
          .doc(_userId.value)
          .collection('Notifications')
          .where('type', isEqualTo: type)
          .where('isRead', isEqualTo: false)
          .get();

      for (var doc in notifications.docs) {
        batch.update(doc.reference, {'isRead': true});
      }

      await batch.commit();

      // Update local state
      for (int i = 0; i < _notifications.length; i++) {
        if (_notifications[i].type == type && !_notifications[i].isRead) {
          _notifications[i] = _notifications[i].copyWith(isRead: true);
        }
      }
      _notifications.refresh();

      // Recalculate unread count
      _unreadNotificationCount.value = _notifications
          .where((n) => !n.isRead)
          .length;
    } catch (e) {
      debugPrint('Error marking notifications by type as read: $e');
    }
  }

  // Mark all notifications as read
  Future<void> markAllAsRead() async {
    try {
      if (_userId.value.isEmpty) return;

      final batch = _firestore.batch();
      final notifications = await _firestore
          .collection('Users')
          .doc(_userId.value)
          .collection('Notifications')
          .where('isRead', isEqualTo: false)
          .get();

      for (var doc in notifications.docs) {
        batch.update(doc.reference, {'isRead': true});
      }

      await batch.commit();

      // Update local state
      for (int i = 0; i < _notifications.length; i++) {
        if (!_notifications[i].isRead) {
          _notifications[i] = _notifications[i].copyWith(isRead: true);
        }
      }
      _notifications.refresh();
      _unreadNotificationCount.value = 0;
    } catch (e) {
      debugPrint('Error marking all notifications as read: $e');
    }
  }

  // Delete notification
  Future<void> deleteNotification(String notificationId) async {
    try {
      if (_userId.value.isEmpty) return;

      await _firestore
          .collection('Users')
          .doc(_userId.value)
          .collection('Notifications')
          .doc(notificationId)
          .delete();

      // Update local state
      _notifications.removeWhere((n) => n.id == notificationId);
      _notifications.refresh();

      // Update unread count if needed
      _unreadNotificationCount.value = _notifications
          .where((n) => !n.isRead)
          .length;
    } catch (e) {
      debugPrint('Error deleting notification: $e');
    }
  }

  // Clear all notifications
  Future<void> clearAllNotifications() async {
    try {
      if (_userId.value.isEmpty) return;

      final batch = _firestore.batch();
      final notifications = await _firestore
          .collection('Users')
          .doc(_userId.value)
          .collection('Notifications')
          .get();

      for (var doc in notifications.docs) {
        batch.delete(doc.reference);
      }

      await batch.commit();

      // Clear local state
      _notifications.clear();
      _unreadNotificationCount.value = 0;
    } catch (e) {
      debugPrint('Error clearing all notifications: $e');
    }
  }

  // Check if user has notification permission
  Future<void> checkNotificationPermission() async {
    try {
      final settings = await _firebaseMessaging.getNotificationSettings();
      _hasNotificationPermission.value =
          settings.authorizationStatus == AuthorizationStatus.authorized;
    } catch (e) {
      debugPrint('Error checking notification permission: $e');
    }
  }

  // Open app notification settings
  Future<void> openNotificationSettings() async {
    try {
      await openAppSettings();
    } catch (e) {
      debugPrint('Error opening notification settings: $e');
    }
  }

  // Get notification by ID
  NotificationModel? getNotificationById(String id) {
    try {
      return _notifications.firstWhere((n) => n.id == id);
    } catch (e) {
      return null;
    }
  }

  // Get unread notifications
  List<NotificationModel> getUnreadNotifications() {
    return _notifications.where((n) => !n.isRead).toList();
  }

  // Get notifications by type
  List<NotificationModel> getNotificationsByType(String type) {
    return _notifications.where((n) => n.type == type).toList();
  }

  // Get notification count by type
  int getNotificationCountByType(String type) {
    return _notifications.where((n) => n.type == type).length;
  }

  // Get unread notification count by type
  int getUnreadNotificationCountByType(String type) {
    return _notifications.where((n) => n.type == type && !n.isRead).length;
  }

  // Check if user has any unread notifications
  bool get hasUnreadNotifications {
    return _unreadNotificationCount.value > 0;
  }

  // Refresh user data
  Future<void> refreshUserData() async {
    await _setCurrentUser();
    await loadUserNotifications();
  }

  // Check server connection
  Future<bool> checkServerConnection() async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConstants.serverUrl}/ping'),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // Get latest notifications (last N)
  List<NotificationModel> getLatestNotifications(int count) {
    return _notifications.take(count).toList();
  }

  // Get notifications from specific date range
  List<NotificationModel> getNotificationsInDateRange(
    DateTime start,
    DateTime end,
  ) {
    return _notifications
        .where((n) => n.timestamp.isAfter(start) && n.timestamp.isBefore(end))
        .toList();
  }

  // Filter notifications by search query
  List<NotificationModel> searchNotifications(String query) {
    final lowercaseQuery = query.toLowerCase();
    return _notifications.where((notification) {
      return notification.title.toLowerCase().contains(lowercaseQuery) ||
          notification.body.toLowerCase().contains(lowercaseQuery) ||
          notification.senderName.toLowerCase().contains(lowercaseQuery);
    }).toList();
  }

  // Send notification through server
  Future<bool> sendNotification({
    required String toUserId,
    required String type,
    required String title,
    required String body,
    String senderName = '',
    String senderAvatar = '',
    String targetId = '',
    String targetType = '',
    Map<String, dynamic>? extraData,
  }) async {
    try {
      debugPrint('📤 Sending notification to user: $toUserId');

      // Don't send notification to self
      // if (toUserId == _userId.value) {
      //   debugPrint('⚠️ Skipping notification to self');
      //   return false;
      // }

      // Convert all extraData values to strings for server
      final stringExtraData = <String, String>{};
      if (extraData != null) {
        extraData.forEach((key, value) {
          if (value == null) {
            stringExtraData[key] = '';
          } else if (value is Map || value is List) {
            stringExtraData[key] = jsonEncode(value);
          } else {
            stringExtraData[key] = value.toString();
          }
        });
      }

      final response = await http.post(
        Uri.parse('${ApiConstants.serverUrl}/send-notification'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'toUserId': toUserId,
          'type': type,
          'title': title,
          'body': body,
          'senderName': senderName.isNotEmpty ? senderName : _userName.value,
          'senderAvatar': senderAvatar.isNotEmpty
              ? senderAvatar
              : _userAvatar.value,
          'targetId': targetId,
          'targetType': targetType,
          'extraData': {'senderId': _userId.value, ...stringExtraData},
        }),
      );

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        debugPrint('✅ Notification sent successfully: ${result['message']}');
        return result['success'] == true;
      } else {
        debugPrint(
          '❌ Failed to send notification: ${response.statusCode} - ${response.body}',
        );
        return false;
      }
    } catch (e) {
      debugPrint('❌ Error sending notification: $e');
      return false;
    }
  }

  // Initialize controller (call this after user login)
  Future<void> initializeForUser() async {
    await _setCurrentUser();
    if (_userId.value.isNotEmpty) {
      await _initializeFCM();
      fetchNotifications();
      _listenForUnreadCount();
    }
  }

  // Clear user data (call this on logout)
  Future<void> clearUserData() async {
    _userId.value = '';
    _userName.value = '';
    _userAvatar.value = '';
    _notifications.clear();
    _unreadNotificationCount.value = 0;
    _notificationsSubscription?.cancel();
    _unreadCountSubscription?.cancel();
    _notificationsSubscription = null;
    _unreadCountSubscription = null;
  }

  Future<bool> sendNewPlaceNotification({
    required String creatorId,
    required String creatorName,
    required String placeId,
    required String placeName,
  }) async {
    try {
      final userRepository = Get.put(UserRepository());
      final followers = await userRepository.getCreatorFollowers(creatorId);

      if (followers.isEmpty) {
        debugPrint('ℹ️ No followers found for creator $creatorId');
        return true;
      }

      debugPrint(
        '📤 Sending new place notifications to ${followers.length} followers',
      );

      final List<Future<bool>> sendTasks = followers.map((follower) {
        return sendNotification(
          toUserId: follower.id ?? '',
          type: 'new_place',
          // title: 'New Place from $creatorName',
          title: txt.notificationTitleNewPlace,
          body: txt.notificationBodyNewPlace(creatorName, placeName),
          targetId: placeId,
          targetType: 'place',
          extraData: {
            'placeId': placeId,
            'placeName': placeName,
            'click_action': 'FLUTTER_NOTIFICATION_CLICK',
          },
        ).catchError((e) {
          debugPrint(
            '⚠️ Failed to send notification to follower ${follower.id}: $e',
          );
          return false; // Return false but don't crash the batch
        });
      }).toList();

      // Wait for all tasks to complete, even if some fail
      final results = await Future.wait(sendTasks);

      final successCount = results.where((success) => success).length;
      debugPrint('✅ Sent $successCount/${followers.length} notifications');

      // We return true if at least one succeeded OR if the loop finished without crashing
      // Since the server now saves to Firestore even if FCM fails, we consider it a "process success"
      return true;
    } catch (e) {
      debugPrint('❌ Error in sendNewPlaceNotification loop: $e');
      return false;
    }
  }

  Future<bool> sendNewFollowerNotification({
    required String followedUserId,
  }) async {
    return await sendNotification(
      toUserId: followedUserId,
      type: 'new_follower',
      title: txt.notificationTitleNewFollower,
      // body: '${_userName.value} started following you',
      body: txt.notificationBodyNewFollower(_userName.value),
      targetId: _userId.value,
      targetType: 'user',
      extraData: {
        'followerId': _userId.value,
        'followerName': _userName.value,
        'click_action': 'FLUTTER_NOTIFICATION_CLICK',
      },
    );
  }

  Future<bool> sendNewMessageNotification({
    required String recipientId,
    required String text,
    required String roomId,
  }) async {
    return await sendNotification(
      toUserId: recipientId,
      type: 'new_message',
      title: _userName.value,
      // body: txt.sentAMessage, // Use translated "Sent a message" instead of raw text
      body: text,
      targetId: roomId,
      targetType: 'chat',
      extraData: {
        'roomId': roomId,
        'senderId': _userId.value,
        'click_action': 'FLUTTER_NOTIFICATION_CLICK',
      },
    );
  }

  /// Send notification to followers about a new post
  Future<void> sendPostNotificationToFollowers(PostModel post) async {
    try {
      final followers = await UserRepository.instance
          .getFollowersStream(userId)
          .first;

      for (final follower in followers) {
        // if (follower.id != null && follower.id != userId) {
        if (follower.id != null) {
          sendNotification(
            toUserId: follower.id!,
            title: txt.notificationTitleNewPost,
            body: txt.notificationBodyNewPost(userName, post.title),
            type: 'new_post',
            targetId: post.id,
            targetType: 'post',
            extraData: {
              'postId': post.id,
              'senderId': userId,
              'senderName': userName,
              'senderAvatar': userAvatar,
              'click_action': 'FLUTTER_NOTIFICATION_CLICK',
            },
          );
        }
      }
    } catch (e) {
      debugPrint('Error sending post notifications: $e');
    }
  }

  /// Send notification for a new comment on a post
  Future<void> sendPostCommentNotification({
    required String targetUserId,
    required String postId,
    required String postTitle,
    required String comment,
  }) async {
    // if (targetUserId == userId) return; // Don't notify self

    await sendNotification(
      toUserId: targetUserId,
      title: txt.notificationTitlePostNewComment,
      body: txt.notificationBodyNewPostComment(userName, postTitle, comment),
      type: 'post_comment',
      targetId: postId,
      targetType: 'post',
      extraData: {
        'postId': postId,
        'senderId': userId,
        'senderName': userName,
        'senderAvatar': userAvatar,
        'click_action': 'FLUTTER_NOTIFICATION_CLICK',
      },
    );
  }

  /// Send notification for a like on a post
  Future<void> sendPostLikeNotification({
    required String targetUserId,
    required String postId,
    required String postTitle,
  }) async {
    // if (targetUserId == userId) return; // Don't notify self

    await sendNotification(
      toUserId: targetUserId,
      // title: 'New Like',
      title: txt.notificationTitlePostLiked,
      // body:
      //     '$userName liked your post${postTitle.isNotEmpty ? ': "$postTitle"' : ''}',
      body: txt.notificationBodyPostLiked(userName, postTitle: postTitle),
      type: 'post_liked',
      targetId: postId,
      targetType: 'post',
      extraData: {
        'postId': postId,
        'senderId': userId,
        'senderName': userName,
        'senderAvatar': userAvatar,
        'click_action': 'FLUTTER_NOTIFICATION_CLICK',
      },
    );
  }

  /// Generic send notification method implementation if not strictly defined earlier in public interface
  /// Send notification when someone likes a comment
  Future<void> sendCommentLikeNotification({
    required String targetUserId,
    required String postId,
    required String postTitle,
    required String comment,
    required String likerId,
    required String likerName,
    required String likerAvatar,
  }) async {
    // Don't notify self
    // if (targetUserId == likerId) return;

    await sendNotification(
      toUserId:
          targetUserId, // Mapped locally usually, or changed to match definition
      title: txt.notificationTitleCommentLiked,
      body: txt.notificationBodyCommentLiked(likerName, comment),
      type: 'comment_like',
      targetId: postId,
      targetType: 'post',
      extraData: {
        'postId': postId,
        'targetScreen': 'post_details',
        'senderId': likerId,
        'senderName': likerName,
        'senderAvatar': likerAvatar,
        'click_action': 'FLUTTER_NOTIFICATION_CLICK',
      },
    );
  }

  /// Send notification when someone replies to a comment
  Future<void> sendReplyNotification({
    required String targetUserId,
    required String postId,
    required String postTitle,
    required String reply,
    required String replierId,
    required String replierName,
    required String replierAvatar,
    required String commentId, // Root/Parent comment
    required String replyId, // The specific reply
  }) async {
    // Don't notify self
    // if (targetUserId == replierId) return;

    await sendNotification(
      toUserId: targetUserId,
      title: txt.notificationTitleReply,
      body: txt.notificationBodyReply(replierName, reply),
      type: 'reply',
      targetId: postId,
      targetType: 'post',
      extraData: {
        'postId': postId,
        'commentId': commentId,
        'replyId': replyId,
        'targetScreen': 'post_details',
        'senderId': replierId,
        'senderName': replierName,
        'senderAvatar': replierAvatar,
        'click_action': 'FLUTTER_NOTIFICATION_CLICK',
      },
    );
  }

  /// Send notification when someone likes a reply
  Future<void> sendReplyLikeNotification({
    required String targetUserId,
    required String postId,
    required String replyText,
    required String likerId,
    required String likerName,
    required String likerAvatar,
    required String commentId, // Root commentId
    required String replyId,
  }) async {
    // Don't notify self
    // if (targetUserId == likerId) return;

    await sendNotification(
      toUserId: targetUserId,
      title: txt.notificationTitleReplyLiked,
      body: txt.notificationBodyReplyLiked(likerName, replyText),
      type: 'reply_like',
      targetId: postId,
      targetType: 'post',
      extraData: {
        'postId': postId,
        'commentId': commentId,
        'replyId': replyId,
        'targetScreen': 'post_details',
        'senderId': likerId,
        'senderName': likerName,
        'senderAvatar': likerAvatar,
        'click_action': 'FLUTTER_NOTIFICATION_CLICK',
      },
    );
  }

  // Send System Notification (for reports, warnings, etc.)
  Future<void> sendSystemNotification({
    required String userId,
    required String title,
    required String body,
    String? targetId,
    String? targetType,
  }) async {
    try {
      final notification = NotificationModel(
        id: '', // Will be set by Firestore
        type: 'system',
        title: title,
        body: body,
        senderId: 'system',
        senderName: 'System',
        senderAvatar: '', // Generic system icon usually
        targetId: targetId ?? '',
        targetType: targetType ?? '',
        isRead: false,
        timestamp: DateTime.now(),
        extraData: {'urgent': true},
      );

      await _firestore
          .collection('Users')
          .doc(userId)
          .collection('Notifications')
          .add(notification.toJson());

      debugPrint('✅ System notification sent to $userId');
    } catch (e) {
      debugPrint('❌ Error sending system notification: $e');
    }
  }
}
