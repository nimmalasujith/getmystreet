import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:http/http.dart' as http;

class NotificationService {
  NotificationService._();
  static final instance = NotificationService._();

  final _fcm = FirebaseMessaging.instance;
  final _local = FlutterLocalNotificationsPlugin();

  /// ANDROID CHANNEL
  static const AndroidNotificationChannel _channel =
  AndroidNotificationChannel(
    'orders_channel',
    'Order Notifications',
    description: 'Order updates & promotions',
    importance: Importance.high,
  );

  // ───────────────── INIT ─────────────────

  Future<void> init() async {
    // Local notification init
    const androidInit =
    AndroidInitializationSettings('@drawable/ic_notification');

    const iosInit = DarwinInitializationSettings();

    const initSettings =
    InitializationSettings(android: androidInit, iOS: iosInit);

    await _local.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTap,
    );

    // Create Android channel
    await _local
        .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_channel);

    // Permissions
    await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    // Foreground
    FirebaseMessaging.onMessage.listen(_onForegroundMessage);

    // Background tap
    FirebaseMessaging.onMessageOpenedApp.listen(_onMessageOpened);

    // Terminated
    final initial = await _fcm.getInitialMessage();
    if (initial != null) {
      _handleMessage(initial);
    }
  }

  // ───────────────── TOKEN ─────────────────

  Future<String?> getToken() async {
    if (Platform.isIOS) {
      // iOS simulator → null (expected)
      final token = await _fcm.getToken();
      return token; // null on simulator
    }
    return await _fcm.getToken();
  }

  // ───────────────── HANDLERS ─────────────────

  void _onForegroundMessage(RemoteMessage msg) async {
    await _showLocalNotification(msg);
  }

  void _onMessageOpened(RemoteMessage msg) {
    _handleMessage(msg);
  }

  void _handleMessage(RemoteMessage msg) {
    final data = msg.data;
    final orderId = data['orderId'];

    debugPrint('Notification tapped → OrderID: $orderId');

    // TODO: Navigate to order details page
  }

  void _onNotificationTap(NotificationResponse response) {
    if (response.payload != null) {
      final data = jsonDecode(response.payload!);
      final orderId = data['orderId'];
      debugPrint('Local tap → OrderID: $orderId');
    }
  }

  // ───────────────── SHOW NOTIFICATION ─────────────────

  Future<void> _showLocalNotification(RemoteMessage msg) async {
    final notif = msg.notification;
    final data = msg.data;

    BigPictureStyleInformation? bigPicture;

    if (data['image'] != null && data['image'].toString().isNotEmpty) {
      final imagePath = await _downloadImage(data['image']);
      if (imagePath != null) {
        bigPicture = BigPictureStyleInformation(
          FilePathAndroidBitmap(imagePath),
        );
      }
    }

    final androidDetails = AndroidNotificationDetails(
      _channel.id,
      _channel.name,
      channelDescription: _channel.description,
      importance: Importance.high,
      priority: Priority.high,
      styleInformation: bigPicture,
    );

    const iosDetails = DarwinNotificationDetails();

    final details =
    NotificationDetails(android: androidDetails, iOS: iosDetails);

    await _local.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      notif?.title ?? 'Order Update',
      notif?.body ?? '',
      details,
      payload: jsonEncode(data),
    );
  }

  // ───────────────── IMAGE DOWNLOAD ─────────────────

  Future<String?> _downloadImage(String url) async {
    try {
      final res = await http.get(Uri.parse(url));
      final dir = Directory.systemTemp;
      final file = File('${dir.path}/${DateTime.now().millisecondsSinceEpoch}.jpg');
      await file.writeAsBytes(res.bodyBytes);
      return file.path;
    } catch (_) {
      return null;
    }
  }
}