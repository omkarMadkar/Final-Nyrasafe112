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
      print('[CameraService] Initializing available cameras...');
      _cameras = await availableCameras();
      print('[CameraService] Found ${_cameras.length} cameras.');
    } catch (e) {
      print('[CameraService] ERROR fetching cameras: $e');
    }
  }

  /// Set up controller for a specific camera lens direction
  Future<void> _setupCamera(CameraLensDirection direction) async {
    if (_cameras.isEmpty) {
      print('[CameraService] ERROR: Camera list is empty.');
      throw Exception('No cameras available');
    }

    // Find the camera matching the direction
    CameraDescription? camera;
    try {
      camera = _cameras.firstWhere((c) => c.lensDirection == direction);
    } catch (_) {
      print('[CameraService] Lens direction $direction not specifically found, using first available.');
      camera = _cameras.first;
    }

    if (_controller != null) {
      await _controller!.dispose();
      _controller = null;
      // Delay release slightly so native camera hardware clears memory cleanly
      await Future.delayed(const Duration(milliseconds: 300));
    }

    print('[CameraService] Setting up controller for lens: ${camera.lensDirection}');
    _controller = CameraController(
      camera,
      ResolutionPreset.medium,
      enableAudio: false,
    );

    try {
      await _controller!.initialize();
      print('[CameraService] Controller initialized successfully.');
      // Allow sensor exposure and focus to stabilize before capture
      await Future.delayed(const Duration(milliseconds: 600));
      await _controller!.setFlashMode(FlashMode.off);
    } catch (e) {
      print('[CameraService] FAILED to initialize controller: $e');
      rethrow;
    }
  }

  /// Perform the SOS sequence capture
  Future<CameraCaptureResult> captureSOSSequence() async {
    await initialize();

    try {
      if (!await Gal.hasAccess(toAlbum: true)) {
        await Gal.requestAccess(toAlbum: true);
      }
    } catch (e) {
      print('[CameraService] Gallery permission setup error: $e');
    }

    String timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
    String? backImage;
    String? frontImage;

    try {
      print('[CameraService] Attempting REAR camera capture...');
      await _setupCamera(CameraLensDirection.back);
      if (isInitialized) {
        final XFile bFile = await _controller!.takePicture();
        backImage = await _saveFileLocally(bFile, timestamp, 'back');
        print('[CameraService] REAR picture taken: $backImage');
      }
    } catch (e) {
      print('[CameraService] REAR capture failed: $e');
    }

    try {
      await Future.delayed(const Duration(milliseconds: 700));

      print('[CameraService] Attempting FRONT camera capture...');
      await _setupCamera(CameraLensDirection.front);
      if (isInitialized) {
        final XFile fFile = await _controller!.takePicture();
        frontImage = await _saveFileLocally(fFile, timestamp, 'front');
        print('[CameraService] FRONT picture taken: $frontImage');
      }
    } catch (e) {
      print('[CameraService] FRONT capture failed: $e');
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
