import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

class AudioCaptureService {
  final AudioRecorder _audioRecorder = AudioRecorder();
  bool _isRecording = false;

  /// Start recording and automatically stop after [durationSeconds].
  /// Returns the temporary file path of the recording.
  Future<String?> recordSOSAudio({int durationSeconds = 35}) async {
    if (_isRecording) {
      print('🎤 [AudioCapture] Recording already in progress; skipping duplicate.');
      return null;
    }

    _isRecording = true;
    try {
      if (await _audioRecorder.isRecording()) {
        print('🎤 [AudioCapture] Native recorder busy; skipping duplicate.');
        return null;
      }

      bool hasMic = await Permission.microphone.isGranted;
      if (!hasMic) {
        hasMic = (await Permission.microphone.request()).isGranted;
      }

      if (hasMic) {
        final directory = await getTemporaryDirectory();
        final filePath = '${directory.path}/sos_raw_audio_${DateTime.now().millisecondsSinceEpoch}.m4a';

        // Using standard aacLc which plays widely across platforms
        await _audioRecorder.start(
          const RecordConfig(
            encoder: AudioEncoder.aacLc,
            bitRate: 128000,
            sampleRate: 44100,
            numChannels: 1,
          ),
          path: filePath,
        );

        print('🎤 [AudioCapture] Recording started for $durationSeconds seconds...');

        // Wait for durationSeconds asynchronously
        await Future.delayed(Duration(seconds: durationSeconds));

        // Stop the recording and let native MediaMuxer finalize headers
        final savedPath = await _audioRecorder.stop();
        await Future.delayed(const Duration(milliseconds: 250));
        print('✅ [AudioCapture] Recording finished cleanly at: $savedPath');

        return savedPath;
      } else {
        print('❌ [AudioCapture] Microphone permission denied');
        return null;
      }
    } catch (e) {
      print('❌ [AudioCapture] Error capturing audio: $e');
      return null;
    } finally {
      _isRecording = false;
    }
  }
}
