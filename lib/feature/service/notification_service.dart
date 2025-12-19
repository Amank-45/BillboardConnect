

import 'package:billboards/main.dart';
import 'package:billboards/feature/service/firebase_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();

  // --- NAYA PUBLIC FUNCTION ---
  Future<String?> getFcmToken() async {
    try {
      return await _fcm.getToken();
    } catch (e) {
      print("Could not get FCM token: $e");
      return null;
    }
  }

  // --- Initialization Function ---
  Future<void> initNotifications() async {
    await _fcm.requestPermission();
    _initLocalNotifications();
    FirebaseMessaging.onMessage.listen(_showLocalNotification);
    _fcm.onTokenRefresh.listen(_saveToken);
    _handleTappedNotification();
  }

  // --- Token Saving Logic ---
  Future<void> saveTokenOnLogin() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final token = await getFcmToken();
    await _saveToken(token);
  }

  Future<void> _saveToken(String? token) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null && token != null) {
      print("Saving FCM Token for user ${user.uid}");
      await FirebaseService().saveUserToken(user.uid, token);
    }
  }


  void _handleTappedNotification() {
    FirebaseMessaging.instance.getInitialMessage().then((message) {
      if (message != null) _navigateToScreen(message.data);
    });
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      _navigateToScreen(message.data);
    });
  }

  void _navigateToScreen(Map<String, dynamic> data) {
    print('Tapped notification data: $data');
    final String? screen = data['screen'];
    if (screen != null && navigatorKey.currentState != null) {
      navigatorKey.currentState!.pushNamed(screen);
    }
  }

  void _initLocalNotifications() async {
    const AndroidInitializationSettings settingsAndroid = AndroidInitializationSettings('@mipmap/ic_launcher');
    const InitializationSettings settings = InitializationSettings(android: settingsAndroid);
    await _localNotifications.initialize(settings);
  }

  void _showLocalNotification(RemoteMessage message) async {
    if (message.notification != null) {
      const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
        'high_importance_channel',
        'High Importance Notifications',
        channelDescription: 'This channel is used for important notifications.',
        importance: Importance.max,
        priority: Priority.high,
      );
      const NotificationDetails platformDetails = NotificationDetails(android: androidDetails);

      await _localNotifications.show(
        message.hashCode,
        message.notification?.title,
        message.notification?.body,
        platformDetails,
      );
    }
  }
}
