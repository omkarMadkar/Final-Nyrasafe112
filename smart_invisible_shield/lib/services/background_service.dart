import 'dart:async';
import 'dart:math';
import 'dart:ui';
import 'package:flutter/widgets.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:flutter/services.dart';
import 'notification_service.dart';

class BackgroundSOSService {
  static final BackgroundSOSService _instance = BackgroundSOSService._internal();
  factory BackgroundSOSService() => _instance;
  BackgroundSOSService._internal();

  Future<void> initialize() async {
    final service = FlutterBackgroundService();

    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'nyrasafe_protection', // id
      'NyraSafe Active', // title
      description: 'This channel is used for continuous background protection.', // description
      importance: Importance.low, // must be at low or higher for foreground service
    );

    final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
        FlutterLocalNotificationsPlugin();

    await flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);

    await service.configure(
      androidConfiguration: AndroidConfiguration(
        onStart: onStart,
        autoStart: true,
        autoStartOnBoot: true,
        isForegroundMode: true,
        notificationChannelId: 'nyrasafe_protection',
        initialNotificationTitle: 'NyraSafe Protection Active',
        initialNotificationContent: 'Monitoring for dangerous situations',
        foregroundServiceNotificationId: 888,
      ),
      iosConfiguration: IosConfiguration(
        autoStart: false, // Disabling iOS for this task scope
        onForeground: onStart,
      ),
    );
  }
}

// Ensure this runs in an isolated context
@pragma('vm:entry-point')
void onStart(ServiceInstance service) async {
  // Only available for flutter 3.0.0 and later
  DartPluginRegistrant.ensureInitialized();

  // Setup SOS notification service inside the isolate
  final notificationService = NotificationService();
  await notificationService.initialize();

  // Bring service to foreground
  if (service is AndroidServiceInstance) {
    service.setAsForegroundService();
  }

  // --- Shake Detection Logic (Migrated from ShakeDetectorService for background) ---
  const double shakeThreshold = 35.0; // m/s²
  const int shakeCountThreshold = 5;
  const Duration shakeWindow = Duration(milliseconds: 2000);
  
  List<DateTime> recentShakes = [];

  userAccelerometerEventStream().listen((UserAccelerometerEvent event) async {
    final magnitude = sqrt(event.x * event.x + event.y * event.y + event.z * event.z);

    if (magnitude > shakeThreshold) {
      final now = DateTime.now();
      recentShakes.add(now);

      // Clean up old shakes outside window
      recentShakes.removeWhere((ts) => now.difference(ts) > shakeWindow);

      if (recentShakes.length >= shakeCountThreshold) {
        // VIOLENT SHAKE DETECTED IN BACKGROUND!
        recentShakes.clear();
        
        // 1. Show the full screen high-priority notification overlay
        notificationService.showFullScreenSOSNotification();
        
        // 2. Transmit to the foreground UI isolate if it happens to be running
        service.invoke('sosTriggered', {'timestamp': now.toIso8601String()});

        // 3. Force the app to the foreground directly from the background service
        const backgroundSosChannel = MethodChannel('com.smartshield/sos');
        try {
          await backgroundSosChannel.invokeMethod('bringToForeground');
        } catch (e) {
          print('Background auto-launch failed: $e');
        }
      }
    }
  });

  // Keep alive ping
  Timer.periodic(const Duration(seconds: 1), (timer) async {
    if (service is AndroidServiceInstance) {
      if (await service.isForegroundService()) {
        service.setForegroundNotificationInfo(
          title: "NyraSafe Active",
          content: "Protecting you in the background",
        );
      }
    }
  });
}
