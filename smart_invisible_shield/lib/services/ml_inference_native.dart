import 'dart:math' as math;
import 'dart:developer';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:flutter/foundation.dart';

/// Handles On-Device Voice Intelligence via TensorFlow Lite (YAMNet)
class MLInference {
  Interpreter? _yamnetInterpreter;

  final List<int> _distressIndices = [49, 288, 301, 302, 321];
  double _minAmplitude = 0.15; 
  double _minProbability = 0.45;
  double _ambientNoiseFloor = 0.05;
  
  void updateSensitivity(double level) {
    _minAmplitude = (0.25 - (level * 0.20)).clamp(_ambientNoiseFloor + 0.05, 1.0);
    _minProbability = 0.60 - (level * 0.40);
    log("AI Sensitivity updated: Level $level | Amp: $_minAmplitude | Prob: $_minProbability | Floor: $_ambientNoiseFloor");
  }

  void setAmbientFloor(double floor) {
    _ambientNoiseFloor = floor.clamp(0.01, 0.5);
    updateSensitivity(0.5);
  }

  Future<void> loadModels() async {
    if (kIsWeb) return; 
    try {
      _yamnetInterpreter = await Interpreter.fromAsset('assets/ml/yamnet.tflite');
      log("AI Model loaded efficiently (YAMNet).");
    } catch (e) {
      log("Failed to initialize TFLite: $e");
    }
  }

  bool detectScreamOrPanic(List<double> rawAudioData) {
    if (rawAudioData.isEmpty || _yamnetInterpreter == null) return false;
    try {
      if (rawAudioData.length < 15600) return false;
      double maxAmp = 0.0;
      for (int i = 0; i < 15600; i++) {
        if (rawAudioData[i].abs() > maxAmp) maxAmp = rawAudioData[i].abs();
      }
      double variance = 0.0;
      double avgAmp = 0.0;
      for (int i = 0; i < 15600; i++) {
        avgAmp += rawAudioData[i].abs();
      }
      avgAmp /= 15600;
      for (int i = 0; i < 15600; i++) {
        double diff = rawAudioData[i].abs() - avgAmp;
        variance += diff * diff;
      }
      variance /= 15600;

      if (maxAmp < _minAmplitude || variance < 0.005) return false;
      if (!_isHarmonic(rawAudioData)) return false;

      final input = [rawAudioData.sublist(0, 15600)];
      var output = [List<double>.filled(521, 0.0)];
      _yamnetInterpreter!.run(input, output);
      final probabilities = output[0];

      for (var index in _distressIndices) {
        if (probabilities[index] > _minProbability) return true;
      }
      if (probabilities[0] > 0.85 && maxAmp > 0.50) return true;

      return false;
    } catch (e) {
      log("❌ Error during YAMNet inference: $e");
      return false;
    }
  }

  Future<List<double>> extractVoiceEmbedding(List<double> rawAudioData) async {
    if (rawAudioData.isEmpty) return List.filled(128, 0.0);
    List<double> embedding = List.filled(128, 0.0);
    int windowSize = rawAudioData.length ~/ 128;
    if (windowSize == 0) return embedding;

    for(int i = 0; i < 128; i++) {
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
        embedding[i] = (b1 * 0.5) + (b2 * 1.0) + (b3 * 2.0);
    }
    double norm = 0;
    for (var e in embedding) {
      norm += e * e;
    }
    norm = math.sqrt(norm);
    if (norm > 0) {
        for (int i = 0; i < 128; i++) {
          embedding[i] /= norm;
        }
    }
    return embedding;
  }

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
    double mean = crossingPatterns.reduce((a, b) => a + b) / crossingPatterns.length;
    double variance = crossingPatterns.map((x) => (x - mean) * (x - mean)).reduce((a, b) => a + b) / crossingPatterns.length;
    return variance < 15.0; 
  }
}
