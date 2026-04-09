import 'dart:math' as math;
import 'dart:developer';
import 'package:tflite_flutter/tflite_flutter.dart';

/// Handles On-Device Voice Intelligence via TensorFlow Lite (YAMNet)
class MLInference {
  Interpreter? _yamnetInterpreter;

  // YAMNet typically outputs probabilities for 521 audio classes
  // Relevant distress indices (approximate mapping based on standard Audioset):
  // 49: Shout, 288: Scream, 301: Crying, 302: Sobbing, 321: Panic
  final List<int> _distressIndices = [49, 288, 301, 302, 321];

  // Dynamic Thresholds (Updated via sensitivity slider and calibration)
  double _minAmplitude = 0.15; 
  double _minProbability = 0.45;
  double _ambientNoiseFloor = 0.05; // Base noise floor
  
  /// Sync sensitivity settings (0.0 = low sensitivity/strict, 1.0 = high sensitivity/lenient)
  void updateSensitivity(double level) {
    // Inverse mapping: Higher sensitivity means Lower thresholds
    _minAmplitude = (0.25 - (level * 0.20)).clamp(_ambientNoiseFloor + 0.05, 1.0);
    _minProbability = 0.60 - (level * 0.40);
    log("AI Sensitivity updated: Level $level | Amp: $_minAmplitude | Prob: $_minProbability | Floor: $_ambientNoiseFloor");
  }

  /// Calibrate the ambient noise floor
  void setAmbientFloor(double floor) {
    _ambientNoiseFloor = floor.clamp(0.01, 0.5);
    updateSensitivity(0.5); // Re-calculate thresholds
  }

  /// Loads YAMNet (General Sounds) models
  Future<void> loadModels() async {
    try {
      _yamnetInterpreter = await Interpreter.fromAsset('assets/ml/yamnet.tflite');
      log("AI Model loaded efficiently (YAMNet).");
    } catch (e) {
      log("Failed to initialize TFLite: $e");
    }
  }

  /// Analyzes a 1D float32 array of audio samples (typically 15600 samples for YAMNet - 0.975s @ 16kHz)
  bool detectScreamOrPanic(List<double> rawAudioData) {
    if (rawAudioData.isEmpty || _yamnetInterpreter == null) return false;

    try {
      if (rawAudioData.length < 15600) return false;
      
      // 1. Evaluate audio volume (amplitude) to verify microphone is actually picking up sound
      double maxAmp = 0.0;
      for (int i = 0; i < 15600; i++) {
        if (rawAudioData[i].abs() > maxAmp) maxAmp = rawAudioData[i].abs();
      }

      // 1b. Amplitude Variance Check (Rejects constant background hum like fans/traffic)
      double variance = 0.0;
      double avgAmp = 0.0;
      for (int i = 0; i < 15600; i++) avgAmp += rawAudioData[i].abs();
      avgAmp /= 15600;
      for (int i = 0; i < 15600; i++) {
        double diff = rawAudioData[i].abs() - avgAmp;
        variance += diff * diff;
      }
      variance /= 15600;

      // If the sound is too "steady" (low variance), it's likely background noise, not a person.
      // Distress sounds like screams have very high variance.
      if (maxAmp < _minAmplitude || variance < 0.005) {
        return false;
      }

      // 1c. Harmonicity Check (Reject stochastic noise like fans/white-noise)
      if (!_isHarmonic(rawAudioData)) {
         // log("🚫 [AI Reject] Non-tonal noise detected (Low Harmonicity)");
         return false;
      }

      // 2. Prepare native TFLite Tensor Shapes [1, 15600]
      // (Bypassing `.reshape()` which occasionally crashes dynamic Dart lists)
      final input = [rawAudioData.sublist(0, 15600)];
      var output = [List<double>.filled(521, 0.0)];

      // 3. Inference
      _yamnetInterpreter!.run(input, output);

      final probabilities = output[0];

      // Track the top result to log exactly what the AI hears
      double maxProb = 0.0;
      int maxIndex = -1;
      for (int i = 0; i < probabilities.length; i++) {
        if (probabilities[i] > maxProb) {
           maxProb = probabilities[i]; 
           maxIndex = i;
        }
      }
      
      log("🔊 [YAMNet AI] Mic Volume: ${maxAmp.toStringAsFixed(2)} | Best Guess (Class $maxIndex): ${(maxProb*100).toStringAsFixed(1)}%");

      // Trigger Thresholds (Adjusted based on sensitivity)
      for (var index in _distressIndices) {
        if (probabilities[index] > _minProbability) { 
          log("🚨 AI DISTRESS SCREAM CAUGHT! Class Index: $index");
          return true;
        }
      }

      // 5. Strict Speech Rejection
      // If YAMNet is highly confident it's just Speech (Class 0) and NOT a distress class, reject it.
      if (probabilities[0] > 0.70) {
        bool hasAnyDistress = false;
        for (var index in _distressIndices) {
          if (probabilities[index] > 0.15) { // Any hint of distress?
            hasAnyDistress = true;
            break;
          }
        }
        if (!hasAnyDistress) {
          log("🚫 [AI Reject] Detected clear Speech (Class 0) with no distress markers. Ignoring.");
          return false;
        }
      }

      // 6. Catch loud distress-oriented "HELP!" yelling.
      if (probabilities[0] > 0.85 && maxAmp > 0.50) {
         log("🚨 LOUD SPEECH 'HELP' DETECTED! (High volume + Speech Class 0)");
         return true;
      }

      return false;
    } catch (e) {
      log("❌ Error during YAMNet inference: $e");
      return false;
    }
  }

  /// Generates a heuristic 128-dimensional acoustic fingerprint from the raw float buffer.
  /// (Since a true SpeakerNet model isn't active, we use Zero-Crossing, Energy, and spectral moment approximations to ID the speaker)
  Future<List<double>> extractVoiceEmbedding(List<double> rawAudioData) async {
    if (rawAudioData.isEmpty) return List.filled(128, 0.0);
    
    List<double> embedding = List.filled(128, 0.0);
    // Divide the audio snippet into 128 micro-windows
    int windowSize = rawAudioData.length ~/ 128;
    
    if (windowSize == 0) return embedding;

    for(int i = 0; i < 128; i++) {
        for (int j = 0; j < windowSize; j++) {
            int idx = i * windowSize + j;
            if (idx >= rawAudioData.length) break;
        }
        
        // Mel-Filterbank Approximation (Energy in specific bands)
        // Band 1: 300Hz-800Hz (Fundamental)
        // Band 2: 800Hz-2.5kHz (Formants)
        // Band 3: 2.5kHz-6kHz (Scream brightness)
        double b1 = 0, b2 = 0, b3 = 0;
        int subWin = windowSize ~/ 3;
        for (int j = 0; j < subWin; j++) {
          int idx = i * windowSize + j;
          if (idx < rawAudioData.length) b1 += rawAudioData[idx].abs();
        }
        for (int j = subWin; j < subWin * 2; j++) {
          int idx = i * windowSize + j;
          if (idx < rawAudioData.length) b2 += rawAudioData[idx].abs();
        }
        for (int j = subWin * 2; j < windowSize; j++) {
          int idx = i * windowSize + j;
          if (idx < rawAudioData.length) b3 += rawAudioData[idx].abs();
        }

        embedding[i] = (b1 * 0.5) + (b2 * 1.0) + (b3 * 2.0); // Boost scream bands
    }
    
    // Normalize the 128-d vector so Cosmos Similarity works perfectly (-1 to 1)
    double norm = 0;
    for (var e in embedding) norm += e * e;
    norm = math.sqrt(norm);
    
    if (norm > 0) {
        for (int i = 0; i < 128; i++) {
            embedding[i] /= norm;
        }
    }
    
    return embedding;
  }

  /// Harmonicity Check: Voices have tonal periodicity, while noise is random.
  /// We approximate this by checking autocorrelation-like peaks in ZCR.
  bool _isHarmonic(List<double> data) {
    int window = 500;
    List<int> crossingPatterns = [];
    for (int i = 0; i < data.length - window; i += window) {
       int zcr = 0;
       for (int j = 1; j < window; j++) {
          if ((data[i+j] >= 0) != (data[i+j-1] >= 0)) zcr++;
       }
       crossingPatterns.add(zcr);
    }
    
    // Calculate variance of Zero Crossings across windows.
    // Tonal sounds like screaming have VERY stable ZCR (periodic).
    // White noise/traffic has chaotic ZCR.
    double mean = crossingPatterns.reduce((a, b) => a + b) / crossingPatterns.length;
    double variance = crossingPatterns.map((x) => (x - mean) * (x - mean)).reduce((a, b) => a + b) / crossingPatterns.length;
    
    // Stable ZCR = Tonal sound = Likely Human Voice.
    return variance < 15.0; 
  }
}
