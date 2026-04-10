import 'dart:async';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_core/firebase_core.dart';
import '../data/models/evidence_item.dart';
import 'camera_service.dart';
import 'encryption_service.dart';

class EvidenceService {
  static final EvidenceService _instance = EvidenceService._internal();
  factory EvidenceService() => _instance;
  EvidenceService._internal();

  final CameraService _cameraService = CameraService();
  final EncryptionService _encryptionService = EncryptionService();

  // Stream to broadcast image links once they are uploaded
  final StreamController<List<String>> _onEvidenceUploadedController =
      StreamController<List<String>>.broadcast();
  Stream<List<String>> get onEvidenceUploaded =>
      _onEvidenceUploadedController.stream;

  Future<void> triggerSOSCapture({
    required double latitude,
    required double longitude,
  }) async {
    try {
      print('[SOS-LOG] 1. Starting SOS Capture Sequence...');
      
      // 1. Capture Back + Front Images Sequence
      CameraCaptureResult captureResult =
          await _cameraService.captureSOSSequence();
      
      print('[SOS-LOG] 2. Capture Result Received. Timestamp: ${captureResult.timestamp}');

      List<String> encryptedPaths = [];
      String uploadTimestamp =
          captureResult.timestamp.isEmpty
              ? DateTime.now().toIso8601String()
              : captureResult.timestamp;

      // 2. Encrypt Back Image
      if (captureResult.backImagePath != null) {
        print('[SOS-LOG] 3. Encrypting Rear Photo: ${captureResult.backImagePath}');
        String encBack = await _encryptionService.encryptFile(
          captureResult.backImagePath!,
        );
        encryptedPaths.add(encBack);
      } else {
        print('[SOS-LOG] ! WARNING: Rear photo path is null!');
      }

      // 3. Encrypt Front Image
      if (captureResult.frontImagePath != null) {
        print('[SOS-LOG] 4. Encrypting Front Photo: ${captureResult.frontImagePath}');
        String encFront = await _encryptionService.encryptFile(
          captureResult.frontImagePath!,
        );
        encryptedPaths.add(encFront);
      } else {
        print('[SOS-LOG] ! WARNING: Front photo path is null!');
      }

      if (Firebase.apps.isEmpty) {
        print('[SOS-LOG] !! ERROR: Firebase not initialized. Stopping.');
        return;
      }

      final firestore = FirebaseFirestore.instance;
      final storage = FirebaseStorage.instance;

      String docId = firestore.collection('sos_alerts').doc().id;
      bool isUploaded = false;
      List<String> uploadedUrls = [];

      try {
        print('[SOS-LOG] 5. Uploading ${encryptedPaths.length} files to Storage...');
        // 4. Upload Encrypted Files to Firebase Storage
        for (String path in encryptedPaths) {
          File encFile = File(path);
          String fileName = path.split('/').last;

          Reference ref = storage.ref().child(
            'sos_evidence/$uploadTimestamp/$fileName',
          );
          UploadTask uploadTask = ref.putFile(encFile);

          TaskSnapshot snapshot = await uploadTask;
          String downloadUrl = await snapshot.ref.getDownloadURL();
          uploadedUrls.add(downloadUrl);
          print('[SOS-LOG] -> File Uploaded: $downloadUrl');
        }
        // Only mark as successful if we actually had something to upload and it finished.
        isUploaded = uploadedUrls.isNotEmpty;
      } catch (e) {
        print('[SOS-LOG] !! STORAGE UPLOAD FAILED: $e');
        isUploaded = false;
      }

      // 5. Save metadata to Firestore
      EvidenceItem evidenceItem = EvidenceItem(
        id: docId,
        timestamp: DateTime.now(),
        latitude: latitude,
        longitude: longitude,
        filePaths: isUploaded ? uploadedUrls : encryptedPaths,
        isUploaded: isUploaded,
      );

      print('[SOS-LOG] 6. Saving record to Firestore (Collection: sos_alerts)...');
      await firestore
          .collection('sos_alerts')
          .doc(docId)
          .set(evidenceItem.toMap());
      print('[SOS-LOG] 7. Firestore record saved successfully.');

      // 6. Broadcast the links so the app can send them via SMS
      if (isUploaded && uploadedUrls.isNotEmpty) {
        print('[SOS-LOG] 8. Broadcasting ${uploadedUrls.length} links to listeners...');
        _onEvidenceUploadedController.add(uploadedUrls);
      } else {
        print('[SOS-LOG] ! No URLs were broadcasted (isUploaded: $isUploaded, count: ${uploadedUrls.length})');
      }
    } catch (e) {
      print('[SOS-LOG] !!! CRITICAL FAILURE IN PIPELINE: $e');
    }
  }

  void dispose() {
    _onEvidenceUploadedController.close();
  }
}
