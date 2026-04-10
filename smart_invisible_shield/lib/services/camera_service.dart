import 'dart:io';
import 'package:camera/camera.dart';
import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart';
import 'package:gal/gal.dart';

class CameraCaptureResult {
  final String timestamp;
  final String? backImagePath;
  final String? frontImagePath;

  CameraCaptureResult({
    required this.timestamp,
    this.backImagePath,
    this.frontImagePath,
  });
}

class CameraService {
  CameraController? _controller;
  List<CameraDescription> _cameras = [];

  bool get isInitialized =>
      _controller != null && _controller!.value.isInitialized;

  /// Initializes the cameras. Call this once securely
  Future<void> initialize() async {
    try {
      _cameras = await availableCameras();
    } catch (e) {
      print('Error fetching cameras: $e');
    }
  }

  /// Set up controller for a specific camera lens direction
  Future<void> _setupCamera(CameraLensDirection direction) async {
    if (_cameras.isEmpty) {
      throw Exception('No cameras available');
    }

    // Find the camera matching the direction
    CameraDescription? camera;
    try {
      camera = _cameras.firstWhere((c) => c.lensDirection == direction);
    } catch (_) {
      // Fallback to the first available if exact match not found
      camera = _cameras.first;
    }

    if (_controller != null) {
      await _controller!.dispose();
    }

    // Set up with Medium resolution to make memory footprint smaller & capture faster
    _controller = CameraController(
      camera,
      ResolutionPreset.medium,
      enableAudio: false,
    );

    await _controller!.initialize();

    // Optional: Turn off flash for stealth mode
    await _controller!.setFlashMode(FlashMode.off);
  }

  /// Perform the SOS sequence capture
  Future<CameraCaptureResult> captureSOSSequence() async {
    await initialize();

    String timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
    String? backImage;
    String? frontImage;

    try {
      // Step 1: Capture with Back Camera
      await _setupCamera(CameraLensDirection.back);
      if (isInitialized) {
        final XFile bFile = await _controller!.takePicture();
        backImage = await _saveFileLocally(bFile, timestamp, 'back');
      }
    } catch (e) {
      print('Failed to capture rear camera: $e');
    }

    try {
      // Add a small delay as required
      await Future.delayed(const Duration(milliseconds: 700));

      // Step 2: Capture with Front Camera
      await _setupCamera(CameraLensDirection.front);
      if (isInitialized) {
        final XFile fFile = await _controller!.takePicture();
        frontImage = await _saveFileLocally(fFile, timestamp, 'front');
      }
    } catch (e) {
      print('Failed to capture front camera: $e');
    }

    // Cleanup
    await dispose();

    return CameraCaptureResult(
      timestamp: timestamp,
      backImagePath: backImage,
      frontImagePath: frontImage,
    );
  }

  Future<String> _saveFileLocally(
    XFile file,
    String timestamp,
    String type,
  ) async {
    final Directory appDir = await getApplicationDocumentsDirectory();
    final String hiddenDirPath = '${appDir.path}/sos_evidence';
    final hiddenDir = Directory(hiddenDirPath);

    if (!await hiddenDir.exists()) {
      await hiddenDir.create(recursive: true);
    }

    final String targetPath = '$hiddenDirPath/sos_${timestamp}_$type.jpg';
    await File(file.path).copy(targetPath);

    // Save clearly to the user's phone gallery
    try {
      if (await Gal.hasAccess(toAlbum: true) ||
          await Gal.requestAccess(toAlbum: true)) {
        await Gal.putImage(targetPath, album: 'NyraSafe Alerts');
      }
    } catch (e) {
      print('Gallery save error: $e');
    }

    return targetPath;
  }

  Future<void> dispose() async {
    if (_controller != null) {
      await _controller!.dispose();
      _controller = null;
    }
  }
}
