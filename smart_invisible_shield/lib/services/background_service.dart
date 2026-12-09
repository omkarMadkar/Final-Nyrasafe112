import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:ui';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:geolocator/geolocator.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/demo_data.dart';
import '../data/models/user_model.dart';
import '../firebase_options.dart';
import 'notification_service.dart';

const String kPendingSosTimestampKey = 'pending_sos_timestamp';
const String kPendingSosSmsSentAtKey = 'pending_sos_sms_sent_at';

class BackgroundSOSService {
  static final BackgroundSOSService _instance = BackgroundSOSService._internal();
  factory BackgroundSOSService() => _instance;
  BackgroundSOSService._internal();

  Future<void> initialize() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return;
    }

    try {
      final service = FlutterBackgroundService();

      const AndroidNotificationChannel channel = AndroidNotificationChannel(
        'nyrasafe_protection',
        'NyraSafe Active',
        description: 'This channel is used for continuous background protection.',
        importance: Importance.low,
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
          autoStart: false,
          onForeground: onStart,
        ),
      );

      if (!await service.isRunning()) {
        await service.startService();
      }
    } catch (e) {
      print('[BackgroundSOSService] Initialization skipped or failed: $e');
    }
  }
}

/// Dispatches SOS SMS and Firestore alert directly from the background isolate
/// when the app UI was closed or screen-locked and could not acknowledge in time.
Future<void> _dispatchBackgroundSOSEmergency(DateTime triggeredAt) async {
  try {
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();

    // Load latest trusted contacts saved by the UI isolate
    List<TrustedContact> contacts = List.from(DemoData.trustedContacts);
    final String? contactsJson = prefs.getString('trusted_contacts');
    if (contactsJson != null) {
      try {
        final List<dynamic> decoded = jsonDecode(contactsJson);
        contacts = decoded
            .map((item) => TrustedContact.fromJson(item as Map<String, dynamic>))
            .toList();
      } catch (_) {}
    }

    // Obtain best available GPS coordinates without hanging
    double lat = 0.0;
    double lng = 0.0;
    try {
      final Position pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      ).timeout(const Duration(seconds: 4));
      lat = pos.latitude;
      lng = pos.longitude;
    } catch (_) {
      try {
        final Position? last = await Geolocator.getLastKnownPosition();
        if (last != null) {
          lat = last.latitude;
          lng = last.longitude;
        }
      } catch (_) {}
    }

    final String locationText = (lat == 0.0 && lng == 0.0)
        ? 'Location unavailable'
        : 'Lat: ${lat.toStringAsFixed(4)}, Lng: ${lng.toStringAsFixed(4)}';
    final String mapsPart = (lat == 0.0 && lng == 0.0)
        ? ''
        : ' http://maps.google.com/?q=$lat,$lng';
    final String message =
        'SOS! Emergency alert from ${DemoData.currentUser.name}. I need immediate help. My current location is: $locationText.$mapsPart';

    const smsChannel = MethodChannel('com.smartshield/sms');
    int sentCount = 0;
    for (final contact in contacts) {
      final String cleanPhone = contact.phone.replaceAll(' ', '');
      if (cleanPhone.isEmpty) continue;
      try {
        await smsChannel.invokeMethod('sendSMS', {
          'phone': cleanPhone,
          'message': message,
        });
        sentCount++;
      } catch (e) {
        print('[BackgroundSOS] SMS failed for $cleanPhone: $e');
      }
    }

    if (sentCount > 0) {
      await prefs.setString(
        kPendingSosSmsSentAtKey,
        DateTime.now().toIso8601String(),
      );
      print('[BackgroundSOS] Sent background SOS SMS to $sentCount contacts.');
    }

    // Log SOS alert to Firestore (with short timeout so offline mode never hangs)
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );
      }
      if (FirebaseAuth.instance.currentUser == null) {
        await FirebaseAuth.instance
            .signInAnonymously()
            .timeout(const Duration(seconds: 4));
      }
      final String? uid = FirebaseAuth.instance.currentUser?.uid;
      final firestore = FirebaseFirestore.instance;
      final docRef = firestore.collection('sos_alerts').doc();
      await docRef
          .set({
            'id': docRef.id,
            'timestamp': Timestamp.fromDate(triggeredAt),
            'latitude': lat,
            'longitude': lng,
            'filePaths': <String>[],
            'isUploaded': false,
            'storageMode': 'background_sms',
            if (uid != null) 'uid': uid,
          })
          .timeout(const Duration(seconds: 3));
    } catch (e) {
      print('[BackgroundSOS] Firestore log skipped/queued: $e');
    }
  } catch (e) {
    print('[BackgroundSOS] Failed background emergency dispatch: $e');
  }
}

const _backgroundSosChannel = MethodChannel('com.smartshield/sos');

Future<bool> _isAppActivelyInForeground() async {
  try {
    final bool? active =
        await _backgroundSosChannel.invokeMethod<bool>('isAppInForeground');
    return active ?? false;
  } catch (_) {
    return false;
  }
}

@pragma('vm:entry-point')
void onStart(ServiceInstance service) async {
  DartPluginRegistrant.ensureInitialized();

  final notificationService = NotificationService();
  await notificationService.initialize();

  if (service is AndroidServiceInstance) {
    service.setAsForegroundService();
  }

  bool uiAcknowledged = false;
  bool isHandlingTrigger = false;
  DateTime? lastTriggerTime;

  service.on('sosAck').listen((event) {
    uiAcknowledged = true;
  });

  const double shakeThreshold = 26.0; // m/s^2 linear acceleration
  const int shakeCountThreshold = 5;
  const Duration shakeWindow = Duration(milliseconds: 2500);
  const Duration triggerCooldown = Duration(seconds: 12);

  final List<DateTime> recentShakes = [];

  userAccelerometerEventStream(
    samplingPeriod: SensorInterval.gameInterval,
  ).listen((UserAccelerometerEvent event) async {
    final magnitude =
        sqrt(event.x * event.x + event.y * event.y + event.z * event.z);

    if (magnitude > shakeThreshold) {
      final now = DateTime.now();
      recentShakes.add(now);
      recentShakes.removeWhere((ts) => now.difference(ts) > shakeWindow);

      if (recentShakes.length >= shakeCountThreshold) {
        recentShakes.clear();

        if (isHandlingTrigger) return;
        if (lastTriggerTime != null &&
            now.difference(lastTriggerTime!) < triggerCooldown) {
          return;
        }

        isHandlingTrigger = true;
        try {
          // Ask Android natively if the UI activity is actively resumed & unlocked.
          // Unlike Dart IPC flags, this never gets stuck when the UI is swiped away.
          if (await _isAppActivelyInForeground()) {
            return;
          }

          lastTriggerTime = now;
          uiAcknowledged = false;

          print('[BackgroundSOS] VIOLENT SHAKE DETECTED IN BACKGROUND!');

          try {
            final prefs = await SharedPreferences.getInstance();
            await prefs.setString(
              kPendingSosTimestampKey,
              now.toIso8601String(),
            );
          } catch (e) {
            print('[BackgroundSOS] Could not persist pending SOS flag: $e');
          }

          // 1. Show full-screen high-priority notification
          await notificationService.showFullScreenSOSNotification();

          // 2. Notify UI isolate if it happens to be alive in memory
          service.invoke('sosTriggered', {'timestamp': now.toIso8601String()});

          // 3. Bring app to foreground via SosNativeBridgePlugin
          try {
            await _backgroundSosChannel.invokeMethod('bringToForeground');
          } catch (e) {
            print('[BackgroundSOS] Background auto-launch failed: $e');
          }

          // 4. Fallback: if UI was killed/locked and did not acknowledge within 6s,
          // send SOS SMS + GPS + Firestore directly from the background isolate.
          Future.delayed(const Duration(seconds: 6), () async {
            if (!uiAcknowledged && !(await _isAppActivelyInForeground())) {
              print('[BackgroundSOS] UI did not ack in 6s; dispatching background SMS...');
              await _dispatchBackgroundSOSEmergency(now);
            }
          });
        } finally {
          isHandlingTrigger = false;
        }
      }
    }
  });

  // Periodic keep-alive check (every 30s)
  Timer.periodic(const Duration(seconds: 30), (timer) async {
    if (service is AndroidServiceInstance) {
      if (await service.isForegroundService()) {
        service.setForegroundNotificationInfo(
          title: 'NyraSafe Active',
          content: 'Protecting you in the background',
        );
      }
    }
  });
}
