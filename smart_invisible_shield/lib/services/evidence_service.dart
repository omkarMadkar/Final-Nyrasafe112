import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_core/firebase_core.dart';
import '../data/models/evidence_item.dart';
import 'camera_service.dart';
import 'encryption_service.dart';

class EvidenceService {
  final CameraService _cameraService = CameraService();
  final EncryptionService _encryptionService = EncryptionService();

  /// Trigger evidence capture and upload process safely
  Future<void> triggerSOSCapture({
    required double latitude,
    required double longitude,
  }) async {
    try {
      // 1. Capture Back + Front Images Sequence
      CameraCaptureResult captureResult =
          await _cameraService.captureSOSSequence();

      List<String> encryptedPaths = [];
      String uploadTimestamp =
          captureResult.timestamp.isEmpty
              ? DateTime.now().toIso8601String()
              : captureResult.timestamp;

      // 2. Encrypt Back Image
      if (captureResult.backImagePath != null) {
        String encBack = await _encryptionService.encryptFile(
          captureResult.backImagePath!,
        );
        encryptedPaths.add(encBack);
      }

      // 3. Encrypt Front Image
      if (captureResult.frontImagePath != null) {
        String encFront = await _encryptionService.encryptFile(
          captureResult.frontImagePath!,
        );
        encryptedPaths.add(encFront);
      }

      // If Firebase isn't initialized, we gracefully skip Firestore and Storage calls
      // but keep the files saved and encrypted on the device.
      if (Firebase.apps.isEmpty) {
        print(
          'Firebase is not initialized. Evidence encrypted and saved locally.',
        );
        return;
      }

      final firestore = FirebaseFirestore.instance;
      final storage = FirebaseStorage.instance;

      // 4. Save metadata to Firestore
      String docId = firestore.collection('evidence').doc().id;
      bool isUploaded = false;
      List<String> uploadedUrls = [];

      try {
        // 5. Upload Encrypted Files to Firebase Storage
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
        }
        isUploaded = true;
      } catch (e) {
        print('Upload to Firebase Storage failed: $e');
        // Handle gracefully, offline syncing can be done later
      }

      // Finalize item mapping
      EvidenceItem evidenceItem = EvidenceItem(
        id: docId,
        timestamp: DateTime.now(),
        latitude: latitude,
        longitude: longitude,
        filePaths: isUploaded ? uploadedUrls : encryptedPaths,
        isUploaded: isUploaded,
      );

      await firestore
          .collection('evidence')
          .doc(docId)
          .set(evidenceItem.toMap());
    } catch (e) {
      print('Error in SOS Capture Evidence sequence: $e');
    }
  }
}
