import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../../services/evidence_service.dart';

class SOSCameraCaptureScreen extends StatefulWidget {
  final double latitude;
  final double longitude;

  const SOSCameraCaptureScreen({
    super.key,
    required this.latitude,
    required this.longitude,
  });

  @override
  State<SOSCameraCaptureScreen> createState() => _SOSCameraCaptureScreenState();
}

class _SOSCameraCaptureScreenState extends State<SOSCameraCaptureScreen> {
  final EvidenceService _evidenceService = EvidenceService();
  bool _isCapturing = true;

  @override
  void initState() {
    super.initState();
    _startCaptureSequence();
  }

  Future<void> _startCaptureSequence() async {
    // Safely request permissions
    Map<Permission, PermissionStatus> statuses =
        await [
          Permission.camera,
          Permission.microphone,
          Permission.storage,
          Permission.photos,
          Permission.sms,
        ].request();

    if (statuses[Permission.camera]!.isGranted) {
      // Proceed to capture evidence securely with no preview
      // We don't await here so the 7 seconds countdown starts immediately
      _evidenceService.triggerSOSCapture(
        latitude: widget.latitude,
        longitude: widget.longitude,
      );
    } else {
      // Handle camera properly if denied
      if (statuses[Permission.camera]!.isPermanentlyDenied) {
        openAppSettings();
      }
    }

    // Wait for explicitly 7 seconds as requested before closing the stealth screen
    await Future.delayed(const Duration(seconds: 7));

    // Once finished, pop the secret screen securely to return to normal UI
    if (mounted) {
      // Add a small vibration or success indicator
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Photos captured & saved to Gallery.'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 3),
        ),
      );

      setState(() {
        _isCapturing = false;
      });
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    // Pure black screen to mimic device off / unnoticeable
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child:
            _isCapturing
                ? const Text(
                  'Capturing Evidence...',
                  style: TextStyle(
                    color: Colors.white24, // Very dim
                    fontSize: 10,
                  ),
                )
                : const SizedBox.shrink(),
      ),
    );
  }
}
