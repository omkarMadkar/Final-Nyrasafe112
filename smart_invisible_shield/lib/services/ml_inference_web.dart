import 'dart:developer';

/// Web fallback for MLInference (TFLite is not supported natively on web via tflite_flutter)
class MLInference {
  void updateSensitivity(double level) {
    log("AI Sensitivity updated (Web Mock): Level $level");
  }

  void setAmbientFloor(double floor) {
    log("AI Base noise floor set (Web Mock): $floor");
  }

  Future<void> loadModels() async {
    log("AI Model loading skipped on web.");
  }

  bool detectScreamOrPanic(List<double> rawAudioData) {
    // Basic volume detection as a web fallback
    if (rawAudioData.isEmpty) return false;
    double maxAmp = 0.0;
    for (var s in rawAudioData) {
      if (s.abs() > maxAmp) maxAmp = s.abs();
    }
    return maxAmp > 0.8; // Simple peak detection
  }

  Future<List<double>> extractVoiceEmbedding(List<double> rawAudioData) async {
    return List.filled(128, 0.0);
  }
}
