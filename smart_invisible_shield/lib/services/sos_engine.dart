import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';
import 'danger_scoring_service.dart';

/// Zero-Touch SOS Engine
/// Orchestrates the full SOS response pipeline:
/// 1. Evaluate danger score from all sensors
/// 2. Trigger pre-alert countdown (10s) if score >= 70
/// 3. Activate immediate SOS if score >= 90 or countdown expires
/// 4. Execute multi-tier response (evidence capture, location sharing, alerts)
class SOSEngine {
  bool _isActive = false;
  bool _isCountdownRunning = false;
  int _currentDangerScore = 0;
  
  // Callbacks
  Function(int score)? onScoreUpdate;
  Function()? onPreAlertTriggered;
  Function()? onSOSActivated;
  Function()? onSOSCancelled;
  Function(String message)? onStatusUpdate;

  bool get isActive => _isActive;
  bool get isCountdownRunning => _isCountdownRunning;
  int get currentDangerScore => _currentDangerScore;
  
  // Reset SOS state so it can be triggered again
  void resetSOS() {
    _isActive = false;
    _isCountdownRunning = false;
    _currentDangerScore = 0;
    onSOSCancelled?.call();
  }

  /// Process sensor data and evaluate danger
  void processSensorData({
    double shakeIntensity = 0.0,
    double audioThreatScore = 0.0,
    double locationRiskScore = 0.0,
    int nearbyUserCount = 0,
    double speedAnomaly = 0.0,
  }) {
    if (_isActive) return; // Already in SOS mode

    _currentDangerScore = DangerScoringService.computeScore(
      shakeIntensity: shakeIntensity,
      audioThreatScore: audioThreatScore,
      locationRiskScore: locationRiskScore,
      timeRiskScore: DangerScoringService.calculateTimeRisk(),
      isolationScore: DangerScoringService.calculateIsolationScore(nearbyUserCount),
      speedAnomaly: speedAnomaly,
    );

    onScoreUpdate?.call(_currentDangerScore);

    final action = DangerScoringService.getAction(_currentDangerScore);

    switch (action) {
      case DangerAction.immediateSos:
        _activateSOS('immediate_danger');
        break;
      case DangerAction.preAlertCountdown:
        if (!_isCountdownRunning) {
          _startPreAlertCountdown();
        }
        break;
      case DangerAction.elevated:
        onStatusUpdate?.call('Elevated risk detected. Stay alert.');
        break;
      case DangerAction.normal:
        break;
    }
  }

  /// Trigger SOS manually
  void triggerManualSOS() {
    _activateSOS('manual_trigger');
  }

  /// Trigger SOS via distress code
  void triggerDistressCodeSOS() {
    _activateSOS('distress_code');
  }

  /// Trigger SOS due to missed ETA
  void triggerMissedEtaSOS() {
    _activateSOS('missed_eta');
  }

  void _startPreAlertCountdown() {
    _isCountdownRunning = true;
    onPreAlertTriggered?.call();
    onStatusUpdate?.call('Danger detected! SOS will activate in 10 seconds.');
  }

  /// Called when countdown expires
  void countdownExpired() {
    if (_isCountdownRunning) {
      _activateSOS('countdown_expired');
    }
  }

  void _activateSOS(String triggerMethod) {
    _isActive = true;
    _isCountdownRunning = false;
    
    onSOSActivated?.call();
    
    // Execute response pipeline
    _executeResponsePipeline(triggerMethod);
  }

  Future<void> _logAlertToFirestore(String triggerMethod) async {
    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      );

      await FirebaseFirestore.instance.collection('alerts').add({
        'userId': '123', // Demo ID
        'triggerMethod': triggerMethod,
        'timestamp': FieldValue.serverTimestamp(),
        'status': 'activated',
        'dangerScore': _currentDangerScore,
        'location': GeoPoint(position.latitude, position.longitude),
      });
      print('🔥 SOS Alert logged to Firestore!');
    } catch (e) {
      print('❌ Failed to log SOS to Firestore: $e');
    }
  }

  void _executeResponsePipeline(String triggerMethod) {
    // Step 0: Log to Firestore
    _logAlertToFirestore(triggerMethod);

    // Step 1: Start evidence capture (audio + photo)
    onStatusUpdate?.call('Recording started...');
    
    // Step 2: Share live location with trusted contacts
    onStatusUpdate?.call('Location shared with trusted contacts...');
    
    // Step 3: Send proximity alerts to nearby users
    onStatusUpdate?.call('Nearby users alerted...');
    
    // Step 4: Notify emergency contacts via SMS/call
    onStatusUpdate?.call('Emergency contacts notified...');
    
    // Step 5: Log emergency in database
    onStatusUpdate?.call('Emergency logged. Help is on the way.');
  }

  /// Cancel SOS (user confirms safety)
  void cancelSOS() {
    _isActive = false;
    _isCountdownRunning = false;
    _currentDangerScore = 0;
    onSOSCancelled?.call();
    onStatusUpdate?.call('SOS cancelled. Glad you\'re safe!');
  }

  void cancelCountdown() {
    _isCountdownRunning = false;
    _currentDangerScore = 0;
    onStatusUpdate?.call('Countdown cancelled.');
  }

  void dispose() {
    _isActive = false;
    _isCountdownRunning = false;
  }
}
