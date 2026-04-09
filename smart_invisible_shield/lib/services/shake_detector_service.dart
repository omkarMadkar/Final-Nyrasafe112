import 'dart:async';
import 'dart:math';
import 'package:sensors_plus/sensors_plus.dart';

/// Shake Detection Service
/// Monitors accelerometer data to detect violent shaking patterns
/// that may indicate distress (e.g., being grabbed, struggling).
class ShakeDetectorService {
  // Increased threshold to require a very hard, continuous shake
  static const double _shakeThreshold = 35.0; // m/s² threshold (significantly harder shake)
  static const int _shakeCountThreshold = 5;  // consecutive hard shakes required
  static const Duration _shakeWindow = Duration(milliseconds: 2000);

  final List<_ShakeEvent> _shakeEvents = [];
  Timer? _cleanupTimer;
  StreamSubscription<UserAccelerometerEvent>? _accelerometerSubscription;
  
  Function(double intensity)? onShakeDetected;
  Function()? onViolentShakeDetected;

  bool _isMonitoring = false;

  void startMonitoring() {
    if (_isMonitoring) return;
    _isMonitoring = true;
    _cleanupTimer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => _cleanupOldEvents(),
    );
    
    // Subscribe to sensor stream
    _accelerometerSubscription = userAccelerometerEventStream().listen((UserAccelerometerEvent event) {
      processAccelerometerData(event.x, event.y, event.z);
    });
  }

  void stopMonitoring() {
    _isMonitoring = false;
    _cleanupTimer?.cancel();
    _accelerometerSubscription?.cancel();
    _shakeEvents.clear();
  }

  /// Process accelerometer data
  /// [x], [y], [z] are acceleration values in m/s²
  void processAccelerometerData(double x, double y, double z) {
    if (!_isMonitoring) return;

    final magnitude = sqrt(x * x + y * y + z * z);
    
    if (magnitude > _shakeThreshold) {
      _shakeEvents.add(_ShakeEvent(
        magnitude: magnitude,
        timestamp: DateTime.now(),
      ));

      // Normalize to 0-1 range (15-50 m/s² → 0.0-1.0)
      final intensity = ((magnitude - _shakeThreshold) / 35.0).clamp(0.0, 1.0);
      onShakeDetected?.call(intensity);

      // Check for violent shake pattern
      final recentShakes = _shakeEvents.where((e) =>
          DateTime.now().difference(e.timestamp) < _shakeWindow).toList();

      if (recentShakes.length >= _shakeCountThreshold) {
        onViolentShakeDetected?.call();
        _shakeEvents.clear();
      }
    }
  }

  void _cleanupOldEvents() {
    _shakeEvents.removeWhere((e) =>
        DateTime.now().difference(e.timestamp) > const Duration(seconds: 5));
  }

  void dispose() {
    stopMonitoring();
  }
}

class _ShakeEvent {
  final double magnitude;
  final DateTime timestamp;

  _ShakeEvent({required this.magnitude, required this.timestamp});
}
