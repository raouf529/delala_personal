import 'dart:convert';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:http/http.dart' as http;
import '../../config/api_config.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  debugPrint('📩 Background message received: ${message.messageId}');
  debugPrint('   Title: ${message.notification?.title}');
  debugPrint('   Body: ${message.notification?.body}');
  debugPrint('   Data: ${message.data}');
}

class FirebaseMessagingService {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications = 
      FlutterLocalNotificationsPlugin();
  
  String? _currentToken;
  String? _authToken;
  final String _baseUrl = ApiConfig.baseUrl;

  static final FirebaseMessagingService _instance = 
      FirebaseMessagingService._internal();
  factory FirebaseMessagingService() => _instance;
  FirebaseMessagingService._internal();

  void setAuthToken(String token) {
    _authToken = token;
    debugPrint('Auth token set for FCM service');
  }

  Future<void> initialize() async {
    try {
      debugPrint('Initializing Firebase Messaging Service...');
      
      await requestPermission();
      await _initializeLocalNotifications();
      await _setupToken();
      _setupMessageHandlers();
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
      
      debugPrint('Firebase Messaging Service initialized successfully');
    } catch (e) {
      debugPrint('Error initializing Firebase Messaging: $e');
    }
  }

  Future<NotificationSettings> requestPermission() async {
    try {
      NotificationSettings settings = await _messaging.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: false,
        provisional: false,
        sound: true,
      );

      debugPrint('Notification permission status: ${settings.authorizationStatus}');
      
      if (settings.authorizationStatus == AuthorizationStatus.authorized) {
        debugPrint('User granted notification permission');
      } else if (settings.authorizationStatus == AuthorizationStatus.provisional) {
        debugPrint('User granted provisional notification permission');
      } else {
        debugPrint('User declined or has not accepted notification permission');
      }
      
      return settings;
    } catch (e) {
      debugPrint('Error requesting permission: $e');
      rethrow;
    }
  }

  Future<void> _initializeLocalNotifications() async {
    const AndroidInitializationSettings androidSettings = 
        AndroidInitializationSettings('@mipmap/ic_launcher');
    
    const DarwinInitializationSettings iosSettings = 
        DarwinInitializationSettings(
          requestAlertPermission: true,
          requestBadgePermission: true,
          requestSoundPermission: true,
        );
    
    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(
      settings,
      onDidReceiveNotificationResponse: _onNotificationTap,
    );

    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'high_importance_channel',
      'High Importance Notifications',
      description: 'This channel is used for important notifications.',
      importance: Importance.high,
      playSound: true,
    );

    await _localNotifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);

    debugPrint('Local notifications initialized');
  }

  Future<void> _setupToken() async {
    try {
      _currentToken = await _messaging.getToken();
      
      if (_currentToken != null) {
        debugPrint('FCM Token obtained: ${_currentToken!.substring(0, 20)}...');
        // Only send to backend if auth token is already set (user is logged in)
        if (_authToken != null) {
          await sendTokenToBackend(_currentToken!);
        }
      } else {
        debugPrint('FCM Token is null');
      }

      _messaging.onTokenRefresh.listen((newToken) {
        debugPrint('FCM Token refreshed: ${newToken.substring(0, 20)}...');
        _currentToken = newToken;
        // Only send refreshed token if auth token is set
        if (_authToken != null) {
          sendTokenToBackend(newToken);
        }
      });
    } catch (e) {
      debugPrint('Error setting up FCM token: $e');
    }
  }

  void _setupMessageHandlers() {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint('Foreground message received: ${message.messageId}');
      _handleForegroundMessage(message);
    });

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      debugPrint('App opened from notification: ${message.messageId}');
      _handleNotificationTap(message.data);
    });

    _messaging.getInitialMessage().then((RemoteMessage? message) {
      if (message != null) {
        debugPrint('App launched from notification: ${message.messageId}');
        _handleNotificationTap(message.data);
      }
    });
  }

  Future<void> _handleForegroundMessage(RemoteMessage message) async {
    RemoteNotification? notification = message.notification;
    
    if (notification != null) {
      await _localNotifications.show(
        notification.hashCode,
        notification.title,
        notification.body,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'high_importance_channel',
            'High Importance Notifications',
            channelDescription: 'This channel is used for important notifications.',
            importance: Importance.high,
            priority: Priority.high,
            playSound: true,
            icon: '@mipmap/ic_launcher',
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
        payload: jsonEncode(message.data),
      );

      debugPrint('Foreground notification displayed');
    }
  }

  void _onNotificationTap(NotificationResponse response) {
    if (response.payload != null) {
      final Map<String, dynamic> data = jsonDecode(response.payload!);
      _handleNotificationTap(data);
    }
  }

  void _handleNotificationTap(Map<String, dynamic> data) {
    debugPrint('Notification tapped with data: $data');
    
    final String? type = data['type'];
    final String? followerId = data['follower_id'];
    
    if (type == 'new_follower' && followerId != null) {
      debugPrint('Navigate to follower profile: $followerId');
    }
  }

  Future<bool> sendTokenToBackend(String token) async {
    if (_authToken == null) {
      debugPrint('Cannot send FCM token: Auth token not set');
      return false;
    }

    try {
      debugPrint('Sending FCM token to backend...');
      
      final response = await http.post(
        Uri.parse('$_baseUrl/auth/fcm-token'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $_authToken',
        },
        body: jsonEncode({'fcm_token': token}),
      ).timeout(const Duration(seconds: 30));

      debugPrint('Response status: ${response.statusCode}');
      debugPrint('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        if (responseData['success'] == true) {
          debugPrint('FCM token sent successfully to backend');
          return true;
        }
      }
      
      debugPrint('Failed to send FCM token: ${response.body}');
      return false;
    } catch (e) {
      debugPrint('Error sending FCM token to backend: $e');
      return false;
    }
  }

  Future<String?> getToken() async {
    if (_currentToken != null) {
      return _currentToken;
    }
    
    try {
      _currentToken = await _messaging.getToken();
      debugPrint('FCM Token: ${_currentToken?.substring(0, 20)}...');
      return _currentToken;
    } catch (e) {
      debugPrint('Error getting FCM token: $e');
      return null;
    }
  }

  Future<void> deleteToken() async {
    try {
      await _messaging.deleteToken();
      _currentToken = null;
      debugPrint('FCM token deleted');
    } catch (e) {
      debugPrint('Error deleting FCM token: $e');
    }
  }

  Future<void> subscribeToTopic(String topic) async {
    try {
      await _messaging.subscribeToTopic(topic);
      debugPrint('Subscribed to topic: $topic');
    } catch (e) {
      debugPrint('Error subscribing to topic: $e');
    }
  }

  Future<void> unsubscribeFromTopic(String topic) async {
    try {
      await _messaging.unsubscribeFromTopic(topic);
      debugPrint('Unsubscribed from topic: $topic');
    } catch (e) {
      debugPrint('Error unsubscribing from topic: $e');
    }
  }
}
