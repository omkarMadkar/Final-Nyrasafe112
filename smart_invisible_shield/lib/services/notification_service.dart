import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'dart:async';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notificationsPlugin = FlutterLocalNotificationsPlugin();
  
  // A stream to broadcast incoming SOS payload triggers to the active app
  final StreamController<String?> _sosPayloadStream = StreamController<String?>.broadcast();
  Stream<String?> get onSOSTriggered => _sosPayloadStream.stream;

  Future<void> initialize() async {
    const AndroidInitializationSettings initializationSettingsAndroid = AndroidInitializationSettings('@mipmap/launcher_icon');
    
    // We don't implement iOS settings for now, focusing on Android foreground tasks
    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
    );

    await _notificationsPlugin.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse: _onNotificationResponse,
      onDidReceiveBackgroundNotificationResponse: _onBackgroundNotificationResponse,
    );
    
    // Create the high priority channel
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'sos_alerts', 
      'SOS Emergencies', 
      description: 'Used for critical emergency alerts and full screen intents.',
      importance: Importance.max,
      playSound: true,
      enableVibration: true,
    );

    await _notificationsPlugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);
  }

  void _onNotificationResponse(NotificationResponse response) {
    if (response.payload == 'trigger_sos') {
      _sosPayloadStream.sink.add(response.payload);
    }
  }

  static void _onBackgroundNotificationResponse(NotificationResponse response) {
    // This runs in a separate isolate when app is killed!
    // Often doesn't have access to UI tree.
    // If the user tapped the notification, it will wake the app up and 
    // the payload can be handled when the UI isolate boots.
  }

  Future<void> showFullScreenSOSNotification() async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'sos_alerts',
      'SOS Emergencies',
      channelDescription: 'Used for critical emergency alerts and full screen intents.',
      importance: Importance.max,
      priority: Priority.max,
      fullScreenIntent: true,
      category: AndroidNotificationCategory.alarm,
      visibility: NotificationVisibility.public,
      ongoing: true, // Prevents swipe dismiss
      autoCancel: false,
    );

    const NotificationDetails platformDetails = NotificationDetails(
      android: androidDetails,
    );

    // Cancel any previous ongoing SOS notification so repeat triggers re-alert cleanly
    await _notificationsPlugin.cancel(id: 911);

    await _notificationsPlugin.show(
      id: 911,
      title: 'SOS TRIGGERED',
      body: 'Violent shake detected. Tap here immediately to cancel or send alert.',
      notificationDetails: platformDetails,
      payload: 'trigger_sos',
    );
  }
  
  Future<String?> getLaunchPayload() async {
    try {
      final details = await _notificationsPlugin.getNotificationAppLaunchDetails();
      if (details?.didNotificationLaunchApp == true) {
        return details?.notificationResponse?.payload;
      }
    } catch (e) {
      print('[NotificationService] Launch details error: $e');
    }
    return null;
  }

  Future<void> cancelSOSNotification() async {
    await _notificationsPlugin.cancel(id: 911);
  }
}
