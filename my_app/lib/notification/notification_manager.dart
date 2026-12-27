
import 'dart:convert';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';

class NotificationManager {
  NotificationManager._();

  static final FirebaseMessaging _firebaseMessaging =
      FirebaseMessaging.instance;

  static final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  static const AndroidNotificationChannel _channel =
      AndroidNotificationChannel(
    'default_channel',
    'Default Notifications',
    description: 'Default notification channel',
    importance: Importance.high,
  );

  // Add your Firebase Web VAPID key here through --dart-define.
  static const String _webVapidKey =
      String.fromEnvironment('FCM_VAPID_KEY');

  static bool _initialized = false;
  static Future<void>? _initializationFuture;

  // Prevent duplicate Firebase listeners.
  static bool _listenersRegistered = false;

  static bool get isInitialized => _initialized;

  // ============================================================
  // INITIALIZE
  // ============================================================

  static Future<void> initialize() async {
    if (_initialized) return;

    if (_initializationFuture != null) {
      return _initializationFuture!;
    }

    _initializationFuture = _initializeInternal();

    try {
      await _initializationFuture;
    } catch (e, stackTrace) {
      _initializationFuture = null;

      debugPrint('Notification initialization failed: $e');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  static Future<void> _initializeInternal() async {
    try {
      await _initializeLocalNotifications();

      _setupForegroundMessage();
      _setupNotificationTap();

      await _handleInitialMessage();

      // Get FCM token. Web requires a VAPID key.
      await _getFCMToken();

      _initialized = true;

      debugPrint('NotificationManager initialized successfully.');
    } catch (e, stackTrace) {
      _initialized = false;

      debugPrint('NotificationManager error: $e');
      debugPrintStack(stackTrace: stackTrace);

      rethrow;
    }
  }

  // ============================================================
  // LOCAL NOTIFICATION INITIALIZATION
  // ============================================================

  static Future<void> _initializeLocalNotifications() async {
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );

    const darwinSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    const webSettings = WebInitializationSettings();

    const initializationSettings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
      macOS: darwinSettings,
      web: webSettings,
    );

    await _localNotifications.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse: _onNotificationResponse,
    );

    // Create Android notification channel.
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      final androidPlugin = _localNotifications
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();

      await androidPlugin?.createNotificationChannel(_channel);
    }

    debugPrint('Local notification plugin initialized.');
  }

  // ============================================================
  // REQUEST PERMISSION
  // Call this from a button press, not automatically on Web startup.
  // ============================================================

  static Future<bool> requestPermission() async {
    await initialize();

    if (!_initialized) {
      debugPrint('Cannot request permission: not initialized.');
      return false;
    }

    try {
      final settings = await _firebaseMessaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
      );

      debugPrint(
        'Firebase notification permission: '
        '${settings.authorizationStatus}',
      );

      bool granted =
          settings.authorizationStatus == AuthorizationStatus.authorized ||
          settings.authorizationStatus == AuthorizationStatus.provisional;

      // Web local notification permission.
      if (kIsWeb) {
        final webPlugin = _localNotifications
            .resolvePlatformSpecificImplementation<
                WebFlutterLocalNotificationsPlugin>();

        if (webPlugin == null) {
          debugPrint('Web notification plugin is unavailable.');
          return false;
        }

        if (webPlugin.permissionStatus ==
            WebNotificationPermission.granted) {
          return true;
        }

        final webGranted =
            await webPlugin.requestNotificationsPermission();

        granted = webGranted == true;
      }

      // Android 13+ local notification permission.
      if (!kIsWeb &&
          defaultTargetPlatform == TargetPlatform.android) {
        final androidPlugin = _localNotifications
            .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>();

        final androidGranted =
            await androidPlugin?.requestNotificationsPermission();

        if (androidGranted == false) {
          granted = false;
        }
      }

      debugPrint('Notification permission granted: $granted');

      return granted;
    } catch (e) {
      debugPrint('Request notification permission error: $e');
      return false;
    }
  }

  // ============================================================
  // FCM TOKEN
  // ============================================================

  static Future<void> _getFCMToken() async {
    try {
      // Web FCM requires a VAPID key.
      if (kIsWeb && _webVapidKey.isEmpty) {
        debugPrint(
          'FCM Web token skipped: FCM_VAPID_KEY is not configured.',
        );
        return;
      }

      final token = await _firebaseMessaging.getToken(
        vapidKey: kIsWeb ? _webVapidKey : null,
      );

      debugPrint('================================');
      debugPrint('FCM TOKEN:');
      debugPrint(token ?? 'No FCM token available');
      debugPrint('================================');
    } catch (e) {
      debugPrint('Get FCM token error: $e');
    }
  }

  static Future<String?> getToken() async {
    try {
      await initialize();

      if (!_initialized) return null;

      if (kIsWeb && _webVapidKey.isEmpty) {
        debugPrint('Cannot get Web FCM token: VAPID key missing.');
        return null;
      }

      return await _firebaseMessaging.getToken(
        vapidKey: kIsWeb ? _webVapidKey : null,
      );
    } catch (e) {
      debugPrint('Get token error: $e');
      return null;
    }
  }

  // ============================================================
  // FOREGROUND FCM MESSAGE
  // ============================================================

  static void _setupForegroundMessage() {
    if (_listenersRegistered) return;

    FirebaseMessaging.onMessage.listen(
      (RemoteMessage message) async {
        debugPrint('Foreground FCM notification received.');

        await _showLocalNotification(message);
      },
      onError: (error) {
        debugPrint('Foreground message listener error: $error');
      },
    );

    _listenersRegistered = true;
  }

  // ============================================================
  // NOTIFICATION CLICK
  // ============================================================

  static void _setupNotificationTap() {
    FirebaseMessaging.onMessageOpenedApp.listen(
      (RemoteMessage message) {
        debugPrint('FCM notification clicked.');

        _handleNotificationData(message.data);
      },
      onError: (error) {
        debugPrint('Notification tap error: $error');
      },
    );
  }

  static Future<void> _handleInitialMessage() async {
    try {
      final message = await _firebaseMessaging.getInitialMessage();

      if (message != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _handleNotificationData(message.data);
        });
      }
    } catch (e) {
      debugPrint('Initial notification error: $e');
    }
  }

  // ============================================================
  // SHOW FOREGROUND FCM NOTIFICATION
  // ============================================================

  static Future<void> _showLocalNotification(
    RemoteMessage message,
  ) async {
    final notification = message.notification;

    final title = notification?.title ??
        message.data['title']?.toString() ??
        'Notification';

    final body = notification?.body ??
        message.data['body']?.toString() ??
        '';

    await show(
      title: title,
      body: body,
      data: message.data,
    );
  }

  // ============================================================
  // LOCAL NOTIFICATION CLICK
  // ============================================================

  static void _onNotificationResponse(
    NotificationResponse response,
  ) {
    final payload = response.payload;

    if (payload == null || payload.isEmpty) return;

    try {
      final decoded = jsonDecode(payload);

      if (decoded is Map) {
        _handleNotificationData(
          Map<String, dynamic>.from(decoded),
        );
      }
    } catch (e) {
      debugPrint('Notification payload decode error: $e');
    }
  }

  // ============================================================
  // HANDLE NAVIGATION
  // ============================================================

  static void _handleNotificationData(
    Map<String, dynamic> data,
  ) {
    debugPrint('Notification data: $data');

    final type = data['type']?.toString();

    switch (type) {
      case 'order':
        final orderId = data['order_id'];

        if (orderId != null) {
          Get.toNamed(
            '/order-detail',
            arguments: orderId,
          );
        }
        break;

      case 'message':
        Get.toNamed('/messages');
        break;

      case 'category':
        Get.toNamed('/categories');
        break;

      default:
        debugPrint('Unknown notification type: $type');
    }
  }

  // ============================================================
  // SHOW LOCAL NOTIFICATION
  // Used for Create, Update, Delete, etc.
  // ============================================================

  static Future<void> show({
    required String title,
    required String body,
    Map<String, dynamic>? data,
  }) async {
    await initialize();

    if (!_initialized) {
      debugPrint('Cannot show notification: initialization failed.');
      return;
    }

    try {
      // Web notifications require permission first.
      if (kIsWeb) {
        final webPlugin = _localNotifications
            .resolvePlatformSpecificImplementation<
                WebFlutterLocalNotificationsPlugin>();

        if (webPlugin == null ||
            webPlugin.permissionStatus !=
                WebNotificationPermission.granted) {
          debugPrint('Web notification permission not granted.');
          return;
        }
      }

      const androidDetails = AndroidNotificationDetails(
        'default_channel',
        'Default Notifications',
        channelDescription: 'Default notification channel',
        importance: Importance.high,
        priority: Priority.high,
        playSound: true,
      );

      const notificationDetails = NotificationDetails(
        android: androidDetails,
        web: WebNotificationDetails(
          requireInteraction: false,
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
        macOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      );

      final int notificationId =
          DateTime.now().microsecondsSinceEpoch.remainder(2147483647);

      await _localNotifications.show(
        id: notificationId,
        title: title,
        body: body,
        notificationDetails: notificationDetails,
        payload: data == null ? null : jsonEncode(data),
      );

      debugPrint('Local notification shown: $title');
    } catch (e, stackTrace) {
      debugPrint('Show local notification error: $e');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  // ============================================================
  // CANCEL ALL NOTIFICATIONS
  // ============================================================

  static Future<void> cancelAll() async {
    try {
      await initialize();

      if (!_initialized) return;

      await _localNotifications.cancelAll();

      debugPrint('All notifications cancelled.');
    } catch (e) {
      debugPrint('Cancel notifications error: $e');
    }
  }
}
