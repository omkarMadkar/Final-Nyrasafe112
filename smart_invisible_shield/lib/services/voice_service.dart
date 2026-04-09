import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:convert';
import 'dart:typed_data';
import 'dart:math' as math;
import 'package:http/http.dart' as http;
import 'ml_inference.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:record/record.dart'; // Handles mic bit-streams
import 'package:path_provider/path_provider.dart';
import 'voice_storage.dart';

class VoiceDefenseService {
  static final VoiceDefenseService _instance = VoiceDefenseService._internal();
  factory VoiceDefenseService() => _instance;
  VoiceDefenseService._internal();

  final MLInference mlInference = MLInference();
  bool _isBackgroundMonitoring = false;
  final bool _isFeatureHardDisabled = true; // Permanent kill switch for now
  final AudioRecorder _audioRecorder = AudioRecorder();
  int _consecutiveDetections = 0; // For temporal smoothing

  // Add a callback so the Main UI can show the SOS dialog
  Function(String reason)? onVoiceSOSDetected;

  static const String _backendBaseUrl = 'http://YOUR_SERVER_IP:3000'; // Define backend URL
  static const String _userId = '123'; // Demo User ID
  
  // YAMNet Buffer Logic (16kHz mono)
  final List<double> _audioBuffer = [];

  /// --- 1. USER VOICE ENROLLMENT (10 SECONDS) ---
  /// Called manually from the Profile/Settings screen to record baseline voice
  Future<void> enrollUserVoice() async {
    if (_isFeatureHardDisabled) return; // Hard drop
    if (kIsWeb) {
      print("[Voice Enrollment] Feature not supported on web.");
      return;
    }
    if (await _audioRecorder.hasPermission()) {
      print("🎤 [Voice Enrollment] Starting 10-second voice registration...");

      // Pause continuous YAMNet listening to free the microphone
      bool wasListening = _isBackgroundMonitoring;
      if (wasListening) await stopDefense();

      // Setup file path for permanent storage
      final directory = await getApplicationDocumentsDirectory();
      final embeddingPath = '${directory.path}/voice_embedding.json';

      // We'll capture raw audio buffers for 10 seconds to generate a TRUE biometric profile
      List<double> enrolledAudioBuffer = [];
      try {
        final enrollStream = await _audioRecorder.startStream(const RecordConfig(
          encoder: AudioEncoder.pcm16bits,
          sampleRate: 16000,
          numChannels: 1,
        ));

        var enrollSub = enrollStream.listen((v) {
          ByteData data = ByteData.sublistView(v);
          for (int i = 0; i < data.lengthInBytes - 1; i += 2) {
            enrolledAudioBuffer.add(data.getInt16(i, Endian.little) / 32768.0);
          }
        });

        // Wait strictly for 10 seconds to gather enough speaker biometric data
        await Future.delayed(const Duration(seconds: 10));

        // Stop and save
        await enrollSub.cancel();
        await _audioRecorder.stop();
        print("✅ [Voice Enrollment] 10-Second audio captured! Generating Acoustic Fingerprint...");

        List<double> finalEmbedding = await mlInference.extractVoiceEmbedding(enrolledAudioBuffer);

        // Save embedding locally for on-device verification
        await VoiceStorage.saveEmbedding(embeddingPath, finalEmbedding);
        print("💾 [Voice Enrollment] Voice embedding saved locally for on-device verification.");

        // (Optional) Upload extracted Biometric Voice Embedding to Node.js/Firestore
        try {
          print("☁️ [Voice Enrollment] Uploading baseline voice profile to server...");
          final response = await http.post(
            Uri.parse('$_backendBaseUrl/api/voice/register'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'userId': _userId,
              'voiceEmbedding': finalEmbedding,
            }),
          );

          if (response.statusCode == 200) {
            print("✅ [Voice Enrollment] Voice uniquely registered to User $_userId in Firestore.");
          }
        } catch (e) {
          print("❌ [Voice Enrollment] Server Sync Failed: $e");
        }
      } catch (e) {
        print("❌ [Voice Enrollment] Failed to capture audio: $e");
      }

      // Resume protective background monitoring automatically
      if (wasListening) await initializeContinuousDefense();
    }
  }

  /// --- 2. BACKGROUND 24/7 THREAT DETECTION ---
  /// Start AI Background Audio Watcher
  Future<void> initializeContinuousDefense() async {
    if (_isFeatureHardDisabled) {
      print("🚫 [VoiceDefense] Service is HARD DISABLED. Returning.");
      return;
    }
    // 1. Initialize ML Model (YAMNet) in memory
    await mlInference.loadModels();

    // 1b. Load initial sensitivity from SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    double sensitivity = prefs.getDouble('voice_sensitivity') ?? 0.5;
    mlInference.updateSensitivity(sensitivity);

    if (await _audioRecorder.hasPermission()) {
      print("🎙️ [VoiceDefense] Mic Permission GRANTED. Spinning up Audio Stream...");
      // 2. Start continuous PCM 16-bit 16kHz buffer streaming
      try {
        final stream = await _audioRecorder.startStream(const RecordConfig(
          encoder: AudioEncoder.pcm16bits,
          sampleRate: 16000,
          numChannels: 1,
        ));

        _isBackgroundMonitoring = true;
        stream.listen((v) {
          _processPCMChunk(v); // Convert byte chunk to float32
        }, onError: (err) {
          print("❌ [VoiceDefense] Audio Stream Error: $err");
        });
        
        print("✅ [VoiceDefense] Foreground/Background Audio Monitor Started.");
      } catch (e) {
        print("❌ [VoiceDefense] Failed to start audio stream: $e");
      }
    } else {
        print("❌ [VoiceDefense] Microphone Permission Denied.");
    }
  }

  /// Update AI sensitivity (0.0 = strict, 1.0 = lenient)
  void updateSensitivity(double level) {
    mlInference.updateSensitivity(level);
  }

  /// Calibrate for current ambient noise (Samples 3 seconds)
  Future<void> calibrateEnvironment() async {
    print("🔇 [VoiceDefense] Calibrating for ambient noise floor...");
    List<double> ambientSamples = [];
    
    // Use a temporary stream or just capture a short burst
    try {
      final sub = (await _audioRecorder.startStream(const RecordConfig(
        encoder: AudioEncoder.pcm16bits,
        sampleRate: 16000,
        numChannels: 1,
      ))).listen((v) {
        ByteData data = ByteData.sublistView(v);
        for (int i = 0; i < data.lengthInBytes - 1; i += 2) {
          ambientSamples.add(data.getInt16(i, Endian.little) / 32768.0);
        }
      });
      
      await Future.delayed(const Duration(seconds: 3));
      await sub.cancel();
      await _audioRecorder.stop();
      
      if (ambientSamples.isNotEmpty) {
        double maxAmbient = 0.0;
        for (var s in ambientSamples) if (s.abs() > maxAmbient) maxAmbient = s.abs();
        mlInference.setAmbientFloor(maxAmbient);
        print("✅ [VoiceDefense] Calibration complete. Noise Floor: $maxAmbient");
      }
    } catch (e) {
      print("❌ [VoiceDefense] Calibration failed: $e");
    }
    
    // Resume monitoring if it was supposed to be on
    if (_isBackgroundMonitoring) {
       await initializeContinuousDefense();
    }
  }

  /// Stop audio monitoring completely.
  Future<void> stopDefense() async {
    _isBackgroundMonitoring = false;
    await _audioRecorder.stop();
  }

  /// Parses 16-bit PCM bytes to Normalized floats matching YAMNet's expected inputs (-1.0 to 1.0)
  void _processPCMChunk(Uint8List bytes) async {
    if (!_isBackgroundMonitoring) return;

    // Safely parse raw PCM stream without breaking memory alignments
    ByteData byteData = ByteData.sublistView(bytes);
    double chunkMaxAmp = 0.0;

    for (int i = 0; i < byteData.lengthInBytes - 1; i += 2) {
      if (i + 1 >= byteData.lengthInBytes) break;
      int sample = byteData.getInt16(i, Endian.little);
      double floatSample = sample / 32768.0;
      _audioBuffer.add(floatSample);
      if (floatSample.abs() > chunkMaxAmp) chunkMaxAmp = floatSample.abs();
    }

    // 1. Amplitude check before adding to buffer
    if (chunkMaxAmp < 0.10) {
       _audioBuffer.clear(); // Clear potentially noisy stale buffer
       return;
    }

    // YAMNet requires a chunk of exactly 0.975s = ~15600 samples at 16kHz
    if (_audioBuffer.length >= 15600) {
      // Copy out exactly 15600 floats
      List<double> rawAudioData = _audioBuffer.sublist(0, 15600);

      // Clear the front of the buffer to slide the window forward
      _audioBuffer.removeRange(0, 8000);

      // ---- A. RUN YAMNET CLASSIFICATION ---- //
      bool isScream = mlInference.detectScreamOrPanic(rawAudioData);

      if (isScream) {
        print("🚨 [VoiceDefense] Scream Detected! Checking acoustic fingerprint against enrolled user (on-device)...");
        final liveEmbedding = await mlInference.extractVoiceEmbedding(rawAudioData);

        // Load enrolled embedding from local file
        List<double>? enrolledEmbedding;
        try {
          final directory = await getApplicationDocumentsDirectory();
          final embeddingPath = '${directory.path}/voice_embedding.json';
          enrolledEmbedding = await VoiceStorage.loadEmbedding(embeddingPath);
        } catch (e) {
          print("❌ [VoiceDefense] Failed to load enrolled embedding: $e");
        }

        bool isMatch = false;
        if (enrolledEmbedding != null) {
          double similarity = _cosineSimilarity(liveEmbedding, enrolledEmbedding);
          print("🔬 [VoiceDefense] Cosine similarity to enrolled user: $similarity");
          
          // Near-Perfect strictness (0.94) for Triple-Lock Biometric matching
          if (similarity > 0.94) {
            isMatch = true;
          }
        } else {
          print("⚠️ [VoiceDefense] No enrolled embedding found. Skipping local verification.");
        }

        if (isMatch) {
          _consecutiveDetections++;
          print("👤 [VoiceDefense] Match found! Persistence count: $_consecutiveDetections/3");
          
          if (_consecutiveDetections >= 3) {
             print("👤 [VoiceDefense] Triple Match + Persistence! Dispatching Global SOS!");
             await _triggerSOSProtocol("Danger voice positively matched to Enrolled User with high persistence.");
             _consecutiveDetections = 0; // Reset after trigger
          }
        } else {
          _consecutiveDetections = 0; // Reset on non-match
          print("🚫 [VoiceDefense] Danger voice detected, but Cosine Similarity proved it wasn't the user. Ignoring.");
        }
      } else {
        _consecutiveDetections = 0; // Reset on no-scream
      }
    }
  }

  /// Cosine similarity between two vectors
  double _cosineSimilarity(List<double> a, List<double> b) {
    if (a.length != b.length) return 0.0;
    double dot = 0.0;
    double normA = 0.0;
    double normB = 0.0;
    for (int i = 0; i < a.length; i++) {
      dot += a[i] * b[i];
      normA += a[i] * a[i];
      normB += b[i] * b[i];
    }
    if (normA == 0 || normB == 0) return 0.0;
    return dot / (math.sqrt(normA) * math.sqrt(normB));
  }

  /// Pings Node.js Server to Validate Speaker Vectors securely
  // Future<bool> _verifyVoiceRemotely(List<double> embedding) async {
  //   try {
  //     final response = await http.post(
  //       Uri.parse('$_backendBaseUrl/api/voice/verify'),
  //       headers: {'Content-Type': 'application/json'},
  //       body: jsonEncode({
  //         'userId': _userId,
  //         'incomingEmbedding': embedding,
  //       }),
  //     ).timeout(const Duration(seconds: 3));
  //
  //     if (response.statusCode == 200) {
  //       final data = jsonDecode(response.body);
  //       return data['match'] == true; // Cosine similarity check passed remotely
  //     }
  //   } catch (e) {
  //     print('🌐 [VoiceDefense/Node.js] Remote Verification Error: $e');
  //     print('⚠️ [Strict Biometric System] Backend is unreachable. DENYING SOS because we cannot verify it is user $_userId!');
  //     return false; // Changed from true to false: Must strictly match to trigger SOS
  //   }
  //   return false;
  // }

  DateTime _lastTriggerTime = DateTime.fromMillisecondsSinceEpoch(0);

  /// Fire global SOS to the Node Server
  Future<void> _triggerSOSProtocol(String reason) async {
    // Cooldown of 3 seconds to prevent rapid-fire loop spamming, 
    // but low enough to instantly re-trigger if the user cancels the dialog and screams again.
    if (DateTime.now().difference(_lastTriggerTime).inSeconds < 3) return;
    _lastTriggerTime = DateTime.now();

    print('🚨 FATAL SOS TRIGGERED BY AUDIO: $reason');
    // We intentionally keep _isBackgroundMonitoring = true now, so it NEVER stops listening!
    
    // 1. Trigger local user interface IMMEIDATELY (don't wait for GPS!)
    onVoiceSOSDetected?.call(reason);

    // 2. Grab GPS & Ping Backend in the background so it NEVER freezes the audio loop
    Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.low,
        timeLimit: Duration(seconds: 5),
      ),
    ).then((position) {
      // 2a. Log to Firestore
      FirebaseFirestore.instance.collection('alerts').add({
        'userId': _userId,
        'triggerMethod': 'voice_detection',
        'triggerReason': reason,
        'timestamp': FieldValue.serverTimestamp(),
        'status': 'activated',
        'location': GeoPoint(position.latitude, position.longitude),
      });

      // 2b. Ping Node.js Backend
      http.post(
        Uri.parse('$_backendBaseUrl/api/sos/trigger'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'userId': _userId,
          'triggerReason': reason,
          'location': { 'lat': position.latitude, 'lng': position.longitude },
        }),
      ).catchError((e) {
        print('SOS Backend Ping Failed: $e');
        return http.Response('SOS Backend Ping Failed', 500);
      });
    }).catchError((e) {
      print('Location Fetch Failed: $e');
      return null;
    });
  }
}
