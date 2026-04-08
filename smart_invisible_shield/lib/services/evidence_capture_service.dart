import 'dart:async';

/// Evidence Capture Service
/// Auto-captures background audio and photo evidence on SOS trigger.
/// All evidence is timestamped, geotagged, encrypted, and stored
/// in a tamper-proof vault on the device.
class EvidenceCaptureService {
  bool _isCapturing = false;
  
  Function(String filePath)? onEvidenceCaptured;
  Function(String status)? onStatusUpdate;

  bool get isCapturing => _isCapturing;

  /// Start evidence capture (triggered during SOS)
  Future<void> startCapture({
    required double latitude,
    required double longitude,
  }) async {
    _isCapturing = true;
    onStatusUpdate?.call('Evidence capture started');

    // Step 1: Start audio recording
    await _startAudioRecording(latitude, longitude);

    // Step 2: Capture photo evidence
    await _capturePhoto(latitude, longitude);
  }

  /// Stop evidence capture
  Future<void> stopCapture() async {
    _isCapturing = false;
    onStatusUpdate?.call('Evidence capture stopped');
  }

  Future<void> _startAudioRecording(double lat, double lng) async {
    // In production:
    // 1. Use flutter_sound to start recording
    // 2. Create file with timestamp: audio_YYYYMMDD_HHMMSS.enc
    // 3. Geotag with current coordinates
    // 4. Encrypt with AES-256 using flutter_secure_storage key
    // 5. Store in app's secure directory
    onStatusUpdate?.call('Audio recording active');
  }

  Future<void> _capturePhoto(double lat, double lng) async {
    // In production:
    // 1. Use camera plugin to capture photo (front or rear)
    // 2. Create file with timestamp: photo_YYYYMMDD_HHMMSS.enc
    // 3. Embed EXIF data (timestamp, GPS coordinates)
    // 4. Encrypt with AES-256
    // 5. Store in secure vault directory
    onStatusUpdate?.call('Photo evidence captured');
  }

  void dispose() {
    stopCapture();
  }
}

/// Encryption Service
/// Provides AES-256 encryption for evidence vault
class EncryptionService {
  /// Encrypt file at the given path
  Future<String> encryptFile(String inputPath) async {
    // In production:
    // 1. Read file bytes
    // 2. Generate random IV
    // 3. Encrypt with AES-256-CBC using key from flutter_secure_storage
    // 4. Write encrypted bytes + IV to .enc file
    // 5. Delete original file
    return '$inputPath.enc';
  }

  /// Decrypt file at the given path (requires PIN verification)
  Future<String> decryptFile(String encryptedPath, String pin) async {
    // In production:
    // 1. Verify PIN against stored hash
    // 2. Read encrypted bytes + IV
    // 3. Decrypt with AES-256-CBC
    // 4. Write decrypted bytes to temp file
    return encryptedPath.replaceAll('.enc', '');
  }

  /// Verify vault access PIN
  bool verifyPin(String pin) {
    // In production: compare hash of pin with stored hash
    return pin == '1234'; // Demo PIN
  }
}
