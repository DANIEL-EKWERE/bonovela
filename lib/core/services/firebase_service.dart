import 'dart:async';
import 'dart:convert';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';

import '../../config/routes.dart';
import '../../firebase_options.dart';
import '../api/api_client.dart';

/// Background pushes. Pushes that carry a `notification` block are shown by
/// Android / iOS themselves; a tap arrives through onMessageOpenedApp or
/// getInitialMessage, so nothing is shown here (that would duplicate it).
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
}

/// Firebase: push notifications (FCM) and Analytics, set up like NoveluX.
///
/// Everything is optional: until `flutterfire configure` has been run (or on
/// web / desktop / tests) [enabled] stays false and the app runs without it.
///
/// Push data keys the app understands: `book_id` opens that book; `route`
/// opens an app route (e.g. `/inbox`).
class FirebaseService extends GetxService {
  bool enabled = false;
  FirebaseAnalytics? analytics;
  final _local = FlutterLocalNotificationsPlugin();
  Map<String, dynamic>? _pendingOpen;
  String? _token;

  static const _channel = AndroidNotificationChannel(
    'bonovela_default',
    'Bonovela notifications',
    description: 'New chapters, rewards and account updates.',
    importance: Importance.high,
  );

  ApiClient? get _api => Get.isRegistered<ApiClient>() ? Get.find<ApiClient>() : null;

  /// Starts Firebase. Fast; push setup continues in the background.
  Future<FirebaseService> init() async {
    if (kIsWeb || !(defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS)) {
      return this;
    }
    try {
      await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
      enabled = true;
    } catch (e) {
      debugPrint('[Firebase] not configured: $e');
      return this;
    }
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    analytics = FirebaseAnalytics.instance;
    await analytics!.setAnalyticsCollectionEnabled(!kDebugMode);
    unawaited(_setUpPush());
    return this;
  }

  /// Screen tracking for GetMaterialApp.navigatorObservers.
  List<NavigatorObserver> get observers =>
      analytics == null ? const [] : [FirebaseAnalyticsObserver(analytics: analytics!)];

  Future<void> logEvent(String name, [Map<String, Object>? params]) async {
    if (analytics != null) await analytics!.logEvent(name: name, parameters: params);
  }

  // ── Push notifications ─────────────────────────────────────────────────────
  Future<void> _setUpPush() async {
    try {
      await _local.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          iOS: DarwinInitializationSettings(),
        ),
        onDidReceiveNotificationResponse: (r) => _openPayload(r.payload),
      );
      await _local
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(_channel);

      final fcm = FirebaseMessaging.instance;
      await fcm.setForegroundNotificationPresentationOptions(alert: true, badge: true, sound: true);
      FirebaseMessaging.onMessage.listen(_showForeground);
      FirebaseMessaging.onMessageOpenedApp.listen((m) => open(m.data));
      final initial = await fcm.getInitialMessage();
      if (initial != null) _pendingOpen = initial.data;
      fcm.onTokenRefresh.listen(_saveToken);

      final settings = await fcm.requestPermission(alert: true, badge: true, sound: true);
      if (settings.authorizationStatus == AuthorizationStatus.denied) return;
      final token = await fcm.getToken();
      if (token != null) await _saveToken(token);
    } catch (e) {
      debugPrint('[Firebase] push setup failed: $e');
    }
  }

  /// Android doesn't show pushes while the app is open, so show them here.
  void _showForeground(RemoteMessage m) {
    final n = m.notification;
    if (n == null || defaultTargetPlatform != TargetPlatform.android) return; // iOS shows it itself
    _local.show(
      id: m.hashCode,
      title: n.title,
      body: n.body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(_channel.id, _channel.name,
            channelDescription: _channel.description, importance: Importance.high, priority: Priority.high),
      ),
      payload: jsonEncode(m.data),
    );
  }

  void _openPayload(String? payload) {
    if (payload == null || payload.isEmpty) return;
    try {
      open(Map<String, dynamic>.from(jsonDecode(payload) as Map));
    } catch (_) {}
  }

  /// Opens what a notification points at.
  void open(Map<String, dynamic> data) {
    final bookId = data['book_id']?.toString();
    final route = data['route']?.toString();
    if (bookId != null && bookId.isNotEmpty) {
      Get.toNamed(AppRoutes.bookDetail, arguments: bookId);
    } else if (route != null && route.startsWith('/')) {
      Get.toNamed(route);
    }
  }

  /// A notification that launched the app; the main screen opens it once it's up.
  void openPending() {
    final data = _pendingOpen;
    _pendingOpen = null;
    if (data != null) open(data);
  }

  // ── Device token (lets Bonovela send pushes to this phone) ──────────────────
  Future<void> _saveToken(String token) async {
    _token = token;
    await registerDevice();
  }

  /// Sends this phone's push token to Bonovela (call again after sign-in so
  /// the token is linked to the account).
  Future<void> registerDevice() async {
    final api = _api;
    final token = _token;
    if (api == null || token == null) return;
    try {
      await api.post('devices/', {
        'token': token,
        'platform': defaultTargetPlatform == TargetPlatform.iOS ? 'ios' : 'android',
      });
    } catch (e) {
      debugPrint('[Firebase] device registration failed: $e');
    }
  }

  /// On sign-out: stop sending this account's pushes to this phone.
  Future<void> unregisterDevice() async {
    final api = _api;
    final token = _token;
    if (api == null || token == null) return;
    try {
      await api.post('devices/remove/', {'token': token});
    } catch (_) {}
  }
}
