/// Danger Scoring Algorithm
/// Computes a 0-100 danger score from multiple sensor & contextual inputs.
/// 70+ = pre-alert countdown, 90+ = immediate silent SOS.
class DangerScoringService {
  // Weight configuration for each input signal
  static const double _shakeWeight = 0.30;
  static const double _audioWeight = 0.25;
  static const double _locationWeight = 0.20;
  static const double _timeWeight = 0.10;
  static const double _isolationWeight = 0.10;
  static const double _speedWeight = 0.05;

  /// Pre-alert threshold
  static const int preAlertThreshold = 70;
  
  /// Immediate SOS threshold
  static const int immediateSosThreshold = 90;

  /// Compute the composite danger score.
  /// 
  /// [shakeIntensity] - 0.0 to 1.0 (from accelerometer, violent shake = 1.0)
  /// [audioThreatScore] - 0.0 to 1.0 (from ML model, scream detected = 1.0)
  /// [locationRiskScore] - 0.0 to 1.0 (from incident density data)
  /// [timeRiskScore] - 0.0 to 1.0 (late night = 1.0, daytime = 0.0)
  /// [isolationScore] - 0.0 to 1.0 (no nearby users = 1.0)
  /// [speedAnomaly] - 0.0 to 1.0 (sudden speed change = 1.0)
  static int computeScore({
    double shakeIntensity = 0.0,
    double audioThreatScore = 0.0,
    double locationRiskScore = 0.0,
    double timeRiskScore = 0.0,
    double isolationScore = 0.0,
    double speedAnomaly = 0.0,
  }) {
    final raw = (shakeIntensity * _shakeWeight +
            audioThreatScore * _audioWeight +
            locationRiskScore * _locationWeight +
            timeRiskScore * _timeWeight +
            isolationScore * _isolationWeight +
            speedAnomaly * _speedWeight) *
        100;

    return raw.clamp(0, 100).round();
  }

  /// Determine the appropriate action based on the danger score.
  static DangerAction getAction(int score) {
    if (score >= immediateSosThreshold) {
      return DangerAction.immediateSos;
    } else if (score >= preAlertThreshold) {
      return DangerAction.preAlertCountdown;
    } else if (score >= 40) {
      return DangerAction.elevated;
    } else {
      return DangerAction.normal;
    }
  }

  /// Calculate time-of-day risk (higher risk late at night)
  static double calculateTimeRisk() {
    final hour = DateTime.now().hour;
    if (hour >= 22 || hour < 5) return 0.9;    // Late night
    if (hour >= 20 || hour < 6) return 0.6;    // Evening/early morning
    if (hour >= 18 || hour < 7) return 0.3;    // Dusk/dawn
    return 0.1;                                 // Daytime
  }

  /// Calculate isolation score based on nearby active users
  static double calculateIsolationScore(int nearbyUserCount) {
    if (nearbyUserCount >= 20) return 0.1;
    if (nearbyUserCount >= 10) return 0.3;
    if (nearbyUserCount >= 5) return 0.5;
    if (nearbyUserCount >= 1) return 0.7;
    return 1.0;
  }
}

enum DangerAction {
  normal,
  elevated,
  preAlertCountdown,
  immediateSos,
}
