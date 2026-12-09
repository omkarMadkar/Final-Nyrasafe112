import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:async';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'services/sos_email_helper.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/bottom_nav_bar.dart';
import 'features/home/screens/home_screen.dart';
import 'features/navigate/screens/navigate_screen.dart';
import 'features/community/screens/community_screen.dart';
import 'features/checkin/screens/checkin_screen.dart';
import 'features/profile/screens/profile_screen.dart';
import 'features/alerts/screens/alerts_screen.dart';
import 'services/shake_detector_service.dart';
import 'services/sos_engine.dart';
import 'services/location_service.dart';
import 'data/demo_data.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'services/background_service.dart';
import 'services/notification_service.dart';
import 'services/evidence_service.dart';

class SmartShieldApp extends StatefulWidget {
  const SmartShieldApp({super.key});

  @override
  State<SmartShieldApp> createState() => _SmartShieldAppState();
}

class _SmartShieldAppState extends State<SmartShieldApp> {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NyraSafe',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.light,
      home: const MainShell(),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> with WidgetsBindingObserver {
  int _currentIndex = 0;
  late final List<Widget> _screens;

  final ShakeDetectorService _shakeDetectorService = ShakeDetectorService();
  final SOSEngine _sosEngine = SOSEngine();
  final LocationService _locationService = LocationService();
  static const _sosChannel = MethodChannel('com.smartshield/sos');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _locationService.initLocation().then((_) {
      _locationService.startTracking();
    });
    _initSensors();
    _screens = [
      HomeScreen(
        onNavigateToAlerts: () => _navigateToAlerts(),
        onNavigateToNavigate: () => setState(() => _currentIndex = 1),
        onNavigateToRoutes: () => setState(() => _currentIndex = 1),
      ),
      const NavigateScreen(),
      const CommunityScreen(),
      const CheckInScreen(),
      const ProfileScreen(),
    ];
  }

  void _initSensors() async {
    // final prefs = await SharedPreferences.getInstance();
    // For debugging: Force it to false if you want to test again by uncommenting below
    // await prefs.setBool('has_enrolled_voice', false);
    // final hasEnrolled = prefs.getBool('has_enrolled_voice') ?? false;

    /* 
    if (!hasEnrolled) {
      // Show UI if not enrolled
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showVoiceEnrollmentDialog();
      });
    } else {
      // Request mic permission and start active background loop
      var status = await Permission.microphone.request();
      if (status.isGranted) {
        await _voiceDefenseService.initializeContinuousDefense();
      }
    }
    */

    // --- SOS Evidence Recovery: Ensuring listener is active BEFORE sensors start ---
    EvidenceService().onEvidenceUploaded.listen((urls) {
      print(
        '[SOS-LOG] -> Main App Isolate received broadcasted URLs. Sending SMS...',
      );
      _sendEvidencePhotosSms(urls);
    });

    _shakeDetectorService.onViolentShakeDetected = () {
      print('VIOLENT SHAKE DETECTED! Triggering SOS pre-alert countdown.');
      _showSOSCountdownDialog();
    };

    _shakeDetectorService.onShakeDetected = (intensity) {
      if (intensity > 0.8) {
        _showSOSCountdownDialog();
      }
    };

    _sosEngine.onSOSActivated = () {
      print('--- SOS HAS BEEN ACTIVATED ---');
      _navigateToAlerts();
      _sendSMSAlert();
    };

    _sosEngine.onCameraCaptureRequired = (_, __) {
      print('--- TRIGGERING SILENT SOS EVIDENCE CAPTURE ---');
      final double actualLat = _locationService.currentLat;
      final double actualLng = _locationService.currentLng;
      _triggerSilentEvidenceCapture(actualLat, actualLng);
    };

    _shakeDetectorService.startMonitoring();

    // Initialize Background SOS Protection (Android/iOS platform channels)
    try {
      await BackgroundSOSService().initialize();

      // Listen for background service isolate triggering an SOS
      FlutterBackgroundService().on('sosTriggered').listen((event) {
        print('BACKGROUND SOS TRIGGER RECEIVED!');
        _handleBackgroundWakeSOS();
      });

      // Listen for Notification Taps (when app was killed and user taps the red banner)
      NotificationService().onSOSTriggered.listen((payload) {
        if (payload == 'trigger_sos') {
          _handleBackgroundWakeSOS();
        }
      });

      // Handle cold-start wake via notification tap or pending background SOS
      final String? launchPayload = await NotificationService().getLaunchPayload();
      if (launchPayload == 'trigger_sos') {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _handleBackgroundWakeSOS();
        });
      } else {
        await _checkPendingBackgroundSOS();
      }

      // Request Overlay & Notification Permissions (Needed on Android 10–13+)
      if (await Permission.notification.isDenied) {
        await Permission.notification.request();
      }
      if (await Permission.systemAlertWindow.isDenied) {
        await Permission.systemAlertWindow.request();
      }
      if (await Permission.ignoreBatteryOptimizations.isDenied) {
        await Permission.ignoreBatteryOptimizations.request();
      }

      // Pre-request SOS runtime permissions cleanly so emergency capture runs silently
      await [
        Permission.camera,
        Permission.microphone,
        Permission.photos,
        Permission.sms,
      ].request();
    } catch (e) {
      print('[MainShell] Background/platform listener init skipped: $e');
    }
  }

  DateTime? _lastBackgroundWakeAt;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkPendingBackgroundSOS();
    }
  }

  Future<void> _checkPendingBackgroundSOS() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.reload();
      final String? pendingTs = prefs.getString(kPendingSosTimestampKey);
      if (pendingTs == null) return;

      final DateTime? triggeredAt = DateTime.tryParse(pendingTs);
      await prefs.remove(kPendingSosTimestampKey);
      if (triggeredAt == null ||
          DateTime.now().difference(triggeredAt) > const Duration(seconds: 60)) {
        return;
      }

      await _handleBackgroundWakeSOS();
    } catch (e) {
      print('[MainShell] Pending background SOS check error: $e');
    }
  }

  Future<void> _handleBackgroundWakeSOS() async {
    final now = DateTime.now();
    if (_lastBackgroundWakeAt != null &&
        now.difference(_lastBackgroundWakeAt!) < const Duration(seconds: 5)) {
      return;
    }
    _lastBackgroundWakeAt = now;

    try {
      FlutterBackgroundService().invoke('sosAck', {});
    } catch (_) {}
    await NotificationService().cancelSOSNotification();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.reload();
      await prefs.remove(kPendingSosTimestampKey);
      final String? smsSentTs = prefs.getString(kPendingSosSmsSentAtKey);
      if (smsSentTs != null) {
        await prefs.remove(kPendingSosSmsSentAtKey);
        final DateTime? sentAt = DateTime.tryParse(smsSentTs);
        if (sentAt != null &&
            DateTime.now().difference(sentAt) <= const Duration(seconds: 60)) {
          // Background isolate already sent SMS; jump straight to Alerts & silent local evidence
          if (mounted) {
            _navigateToAlerts();
            _triggerSilentEvidenceCapture(
              _locationService.currentLat,
              _locationService.currentLng,
            );
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'Background SOS SMS already dispatched! Capturing local evidence...',
                ),
                backgroundColor: Colors.red,
              ),
            );
          }
          return;
        }
      }
    } catch (e) {
      print('[MainShell] Background wake state check failed: $e');
    }

    _showSOSCountdownDialog();
  }

  /*
  void _showVoiceEnrollmentDialog() {
    // ... code truncated ...
  }
  */

  int _dialogActiveCount = 0;

  void _showSOSCountdownDialog() async {
    try {
      FlutterBackgroundService().invoke('sosAck', {});
    } catch (_) {}

    // Bring app to foreground if it's in the background
    try {
      await _sosChannel.invokeMethod('bringToForeground');
    } catch (e) {
      print('Failed to bring app to foreground: $e');
    }

    if (!mounted || _dialogActiveCount > 0) {
      return; // prevent multiple dialogs or unmounted context
    }
    _dialogActiveCount++;
    NotificationService().cancelSOSNotification();

    int secondsRemaining = 5;
    Timer? countdownTimer;
    bool isCancelled = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            countdownTimer ??= Timer.periodic(const Duration(seconds: 1), (
              timer,
            ) {
              if (secondsRemaining > 0) {
                setDialogState(() {
                  secondsRemaining--;
                });
              } else {
                timer.cancel();
                if (!isCancelled) {
                  isCancelled = true;
                  Navigator.of(dialogContext).pop();
                  _executeSOSAction();
                }
              }
            });

            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              backgroundColor: Colors.white,
              title: const Row(
                children: [
                  Icon(
                    Icons.warning_amber_rounded,
                    color: Colors.red,
                    size: 32,
                  ),
                  SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      'SOS Triggered!',
                      style: TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'An emergency alert with your location will be sent to your trusted contacts in:',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '$secondsRemaining',
                    style: const TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      color: Colors.red,
                    ),
                  ),
                  const Text('seconds', style: TextStyle(color: Colors.grey)),
                ],
              ),
              actionsAlignment: MainAxisAlignment.spaceEvenly,
              actions: [
                TextButton(
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 12,
                    ),
                    backgroundColor: Colors.grey[200],
                  ),
                  onPressed: () {
                    isCancelled = true;
                    countdownTimer?.cancel();
                    Navigator.of(dialogContext).pop();
                  },
                  child: const Text(
                    'Cancel',
                    style: TextStyle(
                      color: Colors.black87,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 12,
                    ),
                    backgroundColor: Colors.red,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: () {
                    isCancelled = true;
                    countdownTimer?.cancel();
                    Navigator.of(dialogContext).pop();
                    _executeSOSAction();
                  },
                  child: const Text(
                    'Send Now',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    ).then((_) {
      countdownTimer?.cancel();
      _dialogActiveCount = (_dialogActiveCount - 1).clamp(0, 10);
    });
  }

  void _executeSOSAction() {
    print('Sending automatic SOS alert...');
    _sosEngine.triggerManualSOS(); // Forces immediate SOS directly
  }

  Future<void> _triggerSilentEvidenceCapture(double lat, double lng) async {
    try {
      bool hasCamera = await Permission.camera.isGranted;
      if (!hasCamera) {
        final statuses = await [
          Permission.camera,
          Permission.microphone,
          Permission.photos,
        ].request();
        hasCamera = statuses[Permission.camera]?.isGranted ?? false;
      }

      if (hasCamera) {
        await EvidenceService().triggerSOSCapture(
          latitude: lat,
          longitude: lng,
        );
      } else {
        print('[SOS-LOG] Camera permission denied; skipping silent photo capture.');
      }
    } catch (e) {
      print('[SOS-LOG] Silent evidence capture error: $e');
    } finally {
      // Allow subsequent SOS triggers after this capture cycle finishes
      _sosEngine.resetSOS();
    }
  }

  Future<void> _launchSOSEmail() async {
    try {
      await launchSOSEmailAlert();
    } catch (e) {
      print('[SOS-LOG] Failed to open email app: $e');
    }
  }

  Future<void> _sendSMSAlert() async {
    try {
      final contacts = DemoData.currentUser.trustedContacts;
      if (contacts.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'No trusted contacts added. Add one in Profile → Trusted Contacts.',
              ),
              backgroundColor: Colors.orange,
            ),
          );
        }
        return;
      }
      String address = _locationService.currentAddress;
      if (address == 'Locating...') {
        address =
            "Lat: ${_locationService.currentLat.toStringAsFixed(4)}, Lng: ${_locationService.currentLng.toStringAsFixed(4)}";
      }
      final String message =
          "SOS! Emergency alert from Anika. I need immediate help. My current location is: $address. http://maps.google.com/?q=${_locationService.currentLat},${_locationService.currentLng}";

      bool hasPermission = await Permission.sms.isGranted;
      if (!hasPermission) {
        PermissionStatus status = await Permission.sms.request();
        hasPermission = status.isGranted;
      }

      if (hasPermission == true) {
        int successCount = 0;
        const platform = MethodChannel('com.smartshield/sms');
        for (var contact in contacts) {
          try {
            // Strip any whitespace from the phone number so Android SMSManager doesn't fail
            final cleanPhone = contact.phone.replaceAll(' ', '');

            await platform.invokeMethod('sendSMS', {
              'phone': cleanPhone,
              'message': message,
            });
            successCount++;
          } catch (e) {
            print('Failed on number ${contact.phone}: $e');
          }
        }

        if (mounted) {
          final bool hasEmailContacts =
              contacts.any((c) => c.email.trim().isNotEmpty);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'SOS Alert discreetly sent to $successCount trusted contacts!',
              ),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 6),
              action: hasEmailContacts
                  ? SnackBarAction(
                      label: 'Send Email',
                      textColor: Colors.white,
                      onPressed: _launchSOSEmail,
                    )
                  : null,
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Failed to send SOS: SMS permission denied.'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      print('Error sending SMS: $e');
    }
  }

  Future<void> _sendEvidencePhotosSms(List<String> urls) async {
    try {
      bool hasPermission = await Permission.sms.isGranted;
      if (!hasPermission) {
        hasPermission = (await Permission.sms.request()).isGranted;
      }
      if (!hasPermission) {
        print('SMS permission denied. Cannot send evidence photo links.');
        return;
      }

      final contacts = DemoData.currentUser.trustedContacts;
      const platform = MethodChannel('com.smartshield/sms');
      final hasPhotoLinks = urls.any((u) => u.startsWith('http'));

      for (var contact in contacts) {
        final cleanPhone = contact.phone.replaceAll(' ', '');

        // Send a separate SMS for each image to ensure the links are clickable
        // and not truncated by the carrier/SMS app.
        for (int i = 0; i < urls.length; i++) {
          final entry = urls[i];
          final String message =
              entry.startsWith('http')
                  ? "NyraSafe Evidence Photo ${i + 1}: $entry"
                  : "NyraSafe Evidence Status: $entry";

          try {
            await platform.invokeMethod('sendSMS', {
              'phone': cleanPhone,
              'message': message,
            });
            print('Successfully sent evidence photo ${i + 1} to $cleanPhone');
          } catch (e) {
            print('Failed to send evidence photo ${i + 1} to $cleanPhone: $e');
          }
        }
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              hasPhotoLinks
                  ? 'SOS secure evidence photos shared separately with your contacts.'
                  : 'Evidence saved locally; cloud upload status sent to contacts.',
            ),
            backgroundColor: hasPhotoLinks ? Colors.green : Colors.orange,
          ),
        );
      }
    } catch (e) {
      print('Error in evidence SMS orchestration: $e');
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _shakeDetectorService.dispose();
    super.dispose();
  }

  void _navigateToAlerts() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const AlertsScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
      ),
    );
  }
}
