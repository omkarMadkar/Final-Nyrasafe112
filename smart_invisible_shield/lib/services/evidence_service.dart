import 'dart:async';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../data/demo_data.dart';
import '../data/models/app_models.dart';
import '../data/models/evidence_item.dart';
import 'audio_capture_service.dart';
import 'camera_service.dart';
import 'encryption_service.dart';

class EvidenceService {
  static final EvidenceService _instance = EvidenceService._internal();
  factory EvidenceService() => _instance;
  EvidenceService._internal();

  final CameraService _cameraService = CameraService();
  final EncryptionService _encryptionService = EncryptionService();
  final AudioCaptureService _audioCaptureService = AudioCaptureService();
  bool _isCapturing = false;

  // Stream to broadcast image links once they are uploaded
  final StreamController<List<String>> _onEvidenceUploadedController =
      StreamController<List<String>>.broadcast();
  Stream<List<String>> get onEvidenceUploaded =>
      _onEvidenceUploadedController.stream;

  Future<void> triggerSOSCapture({
    required double latitude,
    required double longitude,
  }) async {
    if (_isCapturing) {
      print('[SOS-LOG] Capture already in progress; skipping duplicate trigger.');
      return;
    }

    _isCapturing = true;
    try {
      print('[SOS-LOG] 1. Starting SOS Capture Sequence...');

      // Start concurrent 35s audio capture immediately without blocking camera/SMS/PDF
      print('[SOS-LOG] Firing concurrent 35-sec Audio Capture...');
      _captureAndSaveAudio(lat: latitude, lng: longitude);

      // 1. Capture Back + Front Images Sequence
      CameraCaptureResult captureResult =
          await _cameraService.captureSOSSequence();
      
      print('[SOS-LOG] 2. Capture Result Received. Timestamp: ${captureResult.timestamp}');

      List<String> encryptedPaths = [];
      List<String> rawPaths = [];
      String uploadTimestamp =
          captureResult.timestamp.isEmpty
              ? DateTime.now().toIso8601String()
              : captureResult.timestamp;

      // 2. Encrypt Rear & Front Images for local Vault and record in persistent Vault list
      final List<String?> capturedPhotos = [
        captureResult.backImagePath,
        captureResult.frontImagePath,
      ];
      for (final photoPath in capturedPhotos) {
        if (photoPath == null) continue;
        rawPaths.add(photoPath);
        try {
          print('[SOS-LOG] Encrypting SOS Photo: $photoPath');
          final String encPath = await _encryptionService.encryptFile(photoPath);
          encryptedPaths.add(encPath);
          final int sizeBytes = await File(photoPath).length();
          await DemoData.addEvidenceItem(
            EvidenceModel(
              id: 'ev_photo_${DateTime.now().microsecondsSinceEpoch}',
              type: 'photo',
              filePath: encPath,
              timestamp: DateTime.now(),
              latitude: latitude,
              longitude: longitude,
              fileSizeBytes: sizeBytes,
            ),
          );
        } catch (e) {
          print('[SOS-LOG] Failed to encrypt/record photo $photoPath: $e');
        }
      }

      // 4. Generate PDF Proof IMMEDIATELY offline-first (never blocked by network/Firestore)
      await _generateAndSavePDFProof(
        lat: latitude,
        lng: longitude,
        rawPaths: rawPaths,
        timestamp: uploadTimestamp,
      );

      // 5. Log SOS metadata to Firestore (non-blocking if offline; queues locally for sync)
      if (Firebase.apps.isEmpty) {
        print('[SOS-LOG] !! Firebase not initialized. Evidence saved locally only.');
      } else {
        try {
          if (FirebaseAuth.instance.currentUser == null) {
            await FirebaseAuth.instance
                .signInAnonymously()
                .timeout(const Duration(seconds: 4));
          }

          final firestore = FirebaseFirestore.instance;
          final String docId = firestore.collection('sos_alerts').doc().id;
          final String? uid = FirebaseAuth.instance.currentUser?.uid;

          final EvidenceItem evidenceItem = EvidenceItem(
            id: docId,
            timestamp: DateTime.now(),
            latitude: latitude,
            longitude: longitude,
            filePaths: encryptedPaths,
            isUploaded: false,
          );

          final Map<String, dynamic> alertData = {
            ...evidenceItem.toMap(),
            if (uid != null) 'uid': uid,
            'storageMode': 'local_only',
          };

          print('[SOS-LOG] 5. Saving SOS record to Firestore (Collection: sos_alerts)...');
          await firestore
              .collection('sos_alerts')
              .doc(docId)
              .set(alertData)
              .timeout(const Duration(seconds: 3));
          print('[SOS-LOG] 6. Firestore record synced (uid: $uid).');
        } on TimeoutException {
          print('[SOS-LOG] Offline mode: Firestore write queued locally for sync when online.');
        } catch (e) {
          print('[SOS-LOG] !! Firestore save failed: $e');
        }
      }
    } catch (e) {
      print('[SOS-LOG] !!! CRITICAL FAILURE IN PIPELINE: $e');
    } finally {
      _isCapturing = false;
    }
  }

  /// Saves [bytes] to public Downloads (via MediaStore on Android) and encrypted into the persistent Vault.
  Future<void> _saveProofToDownloadsAndVault({
    required Uint8List bytes,
    required String fileName,
    required String evidenceType,
    required double lat,
    required double lng,
  }) async {
    const mediaChannel = MethodChannel('com.smartshield/media');
    final String mimeType =
        evidenceType == 'pdf' ? 'application/pdf' : 'audio/mp4';

    if (Platform.isAndroid) {
      try {
        final String? savedLocation = await mediaChannel.invokeMethod<String>(
          'saveToDownloads',
          {
            'fileName': fileName,
            'mimeType': mimeType,
            'bytes': bytes,
            'subFolder': 'NyraSafe',
          },
        );
        print('[SOS-LOG] Saved $evidenceType to Downloads: $savedLocation');
      } catch (e) {
        print('[SOS-LOG] MediaStore save failed ($e), falling back to app external dir');
        try {
          final Directory? fallbackDir = await getExternalStorageDirectory();
          if (fallbackDir != null) {
            final String fallbackPath = '${fallbackDir.path}/$fileName';
            await File(fallbackPath).writeAsBytes(bytes);
            print('[SOS-LOG] Saved $evidenceType fallback to $fallbackPath');
          }
        } catch (fallbackErr) {
          print('[SOS-LOG] Fallback save failed: $fallbackErr');
        }
      }
    } else {
      try {
        final Directory docsDir = await getApplicationDocumentsDirectory();
        await File('${docsDir.path}/$fileName').writeAsBytes(bytes);
      } catch (e) {
        print('[SOS-LOG] Failed to save $evidenceType to documents: $e');
      }
    }

    final Directory appDocsDir = await getApplicationDocumentsDirectory();
    final String vaultDir = '${appDocsDir.path}/vault';
    await Directory(vaultDir).create(recursive: true);

    final String vaultPath = '$vaultDir/vault_$fileName';
    await File(vaultPath).writeAsBytes(bytes);

    final String encPath = await _encryptionService.encryptFile(vaultPath);
    print('[SOS-LOG] Encrypted $evidenceType saved to Vault at $encPath');

    await DemoData.addEvidenceItem(
      EvidenceModel(
        id: 'ev_${evidenceType}_${DateTime.now().microsecondsSinceEpoch}',
        type: evidenceType,
        filePath: encPath,
        timestamp: DateTime.now(),
        latitude: lat,
        longitude: lng,
        fileSizeBytes: bytes.length,
      ),
    );
  }

  Future<void> _generateAndSavePDFProof({
    required double lat,
    required double lng,
    required List<String> rawPaths,
    required String timestamp,
  }) async {
    try {
      final pdf = pw.Document();
      final user = DemoData.currentUser;

      pw.MemoryImage? logoImage;
      try {
        final ByteData logoData = await rootBundle.load(
          'assets/images/WhatsApp Image 2026-04-09 at 12.31.22 PM.jpeg',
        );
        logoImage = pw.MemoryImage(logoData.buffer.asUint8List());
      } catch (e) {
        print('[SOS-LOG] Could not load PDF header logo: $e');
      }

      final List<pw.Widget> imageWidgets = [];
      for (final String path in rawPaths) {
        final File file = File(path);
        if (await file.exists()) {
          final Uint8List imageBytes = await file.readAsBytes();
          final pdfImage = pw.MemoryImage(imageBytes);
          imageWidgets.add(
            pw.Container(
              margin: const pw.EdgeInsets.all(5),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: PdfColors.grey300, width: 1),
                borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)),
              ),
              child: pw.Image(
                pdfImage,
                height: 180,
                width: 240,
                fit: pw.BoxFit.cover,
              ),
            ),
          );
        }
      }

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(32),
          header: (pw.Context context) {
            return pw.Container(
              alignment: pw.Alignment.centerRight,
              margin: const pw.EdgeInsets.only(bottom: 20),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Row(
                    children: [
                      if (logoImage != null) ...[
                        pw.Image(logoImage, width: 40, height: 40),
                        pw.SizedBox(width: 10),
                      ],
                      pw.Text(
                        'SMART INVISIBLE SHIELD',
                        style: pw.TextStyle(
                          fontWeight: pw.FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                  pw.Text(
                    'NyraSafe - SOS Evidence Proof',
                    style: pw.TextStyle(color: PdfColors.grey700, fontSize: 10),
                  ),
                ],
              ),
            );
          },
          footer: (pw.Context context) {
            return pw.Container(
              alignment: pw.Alignment.centerRight,
              margin: const pw.EdgeInsets.only(top: 20),
              child: pw.Text(
                'Page ${context.pageNumber} of ${context.pagesCount}',
                style: pw.TextStyle(color: PdfColors.grey700, fontSize: 10),
              ),
            );
          },
          build: (pw.Context context) {
            return [
              pw.Header(
                level: 0,
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(
                      'EMERGENCY INCIDENT REPORT',
                      style: pw.TextStyle(
                        fontSize: 24,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.red900,
                      ),
                    ),
                    pw.Text(
                      'CONFIDENTIAL',
                      style: pw.TextStyle(
                        fontSize: 12,
                        color: PdfColors.red700,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 20),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'User Details:',
                    style: pw.TextStyle(
                      fontSize: 14,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.Divider(color: PdfColors.grey300),
                  pw.Row(
                    children: [
                      pw.Expanded(child: pw.Text('Name: ${user.name}')),
                      pw.Expanded(child: pw.Text('Phone: ${user.phone}')),
                    ],
                  ),
                  pw.Text('Email: ${user.email}'),
                ],
              ),
              pw.SizedBox(height: 20),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'Incident Details:',
                    style: pw.TextStyle(
                      fontSize: 14,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.Divider(color: PdfColors.grey300),
                  pw.Text(
                    'Timestamp: ${DateTime.tryParse(timestamp)?.toLocal().toString() ?? timestamp}',
                  ),
                  pw.Text('Latitude: $lat'),
                  pw.Text('Longitude: $lng'),
                  pw.UrlLink(
                    child: pw.Text(
                      'Open in Google Maps',
                      style: pw.TextStyle(
                        color: PdfColors.blue,
                        decoration: pw.TextDecoration.underline,
                      ),
                    ),
                    destination:
                        'https://www.google.com/maps/search/?api=1&query=$lat,$lng',
                  ),
                ],
              ),
              pw.SizedBox(height: 30),
              pw.Text(
                'Visual Evidence:',
                style: pw.TextStyle(
                  fontSize: 14,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.Divider(color: PdfColors.grey300),
              pw.SizedBox(height: 10),
              imageWidgets.isNotEmpty
                  ? pw.Wrap(spacing: 10, runSpacing: 10, children: imageWidgets)
                  : pw.Text('No visual evidence captured during this trigger.'),
              pw.SizedBox(height: 24),
              pw.Container(
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(
                  color: PdfColors.grey100,
                  borderRadius: const pw.BorderRadius.all(
                    pw.Radius.circular(5),
                  ),
                ),
                child: pw.Text(
                  'This document was automatically generated by the Smart Invisible Shield application during an emergency SOS trigger. It contains unedited visual evidence and real-time location data captured at the moment of the incident. This proof is saved locally and encrypted in the app\'s Evidence Vault for legal purposes.',
                  style: pw.TextStyle(
                    fontSize: 9,
                    fontStyle: pw.FontStyle.italic,
                    color: PdfColors.grey800,
                  ),
                  textAlign: pw.TextAlign.justify,
                ),
              ),
            ];
          },
        ),
      );

      final String fileName =
          'SOS_Proof_${DateTime.now().millisecondsSinceEpoch}.pdf';
      final Uint8List pdfBytes = await pdf.save();

      await _saveProofToDownloadsAndVault(
        bytes: pdfBytes,
        fileName: fileName,
        evidenceType: 'pdf',
        lat: lat,
        lng: lng,
      );
    } catch (e) {
      print('[SOS-LOG] Error generating or saving PDF proof: $e');
    }
  }

  Future<void> _captureAndSaveAudio({
    required double lat,
    required double lng,
  }) async {
    try {
      final String? rawAudioPath = await _audioCaptureService.recordSOSAudio(
        durationSeconds: 35,
      );

      if (rawAudioPath == null || !await File(rawAudioPath).exists()) {
        print('[SOS-LOG] Audio capture failed or file does not exist');
        return;
      }

      final File rawAudioFile = File(rawAudioPath);
      final Uint8List audioBytes = await rawAudioFile.readAsBytes();
      if (audioBytes.length < 1024) {
        print('[SOS-LOG] Audio file too small (${audioBytes.length} bytes); skipping corrupt recording.');
        return;
      }
      final String fileName =
          'SOS_Audio_${DateTime.now().millisecondsSinceEpoch}.m4a';

      await _saveProofToDownloadsAndVault(
        bytes: audioBytes,
        fileName: fileName,
        evidenceType: 'audio',
        lat: lat,
        lng: lng,
      );

      await rawAudioFile.delete();
    } catch (e) {
      print('[SOS-LOG] Error capturing and saving audio: $e');
    }
  }

  void dispose() {
    _onEvidenceUploadedController.close();
  }
}
