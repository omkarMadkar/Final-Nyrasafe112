import 'dart:io';
import 'package:encrypt/encrypt.dart' as encrypt;

/// Encryption Service
/// Provides AES-256 encryption for evidence vault
class EncryptionService {
  // In production, this key should be securely stored (e.g., using flutter_secure_storage)
  // Generating a deterministic 32-byte key for demo purposes.
  static final _key = encrypt.Key.fromUtf8('my32lengthsupersecretnooneknows1');
  static final _iv = encrypt.IV.fromLength(16);

  /// Encrypt file at the given path
  Future<String> encryptFile(String inputPath) async {
    final file = File(inputPath);
    if (!await file.exists()) {
      throw Exception('File to encrypt does not exist at $inputPath');
    }

    final bytes = await file.readAsBytes();
    final encrypter = encrypt.Encrypter(
      encrypt.AES(_key, mode: encrypt.AESMode.cbc),
    );

    // Encrypt the bytes
    final encrypted = encrypter.encryptBytes(bytes, iv: _iv);

    final encryptedPath = '$inputPath.enc';
    final encryptedFile = File(encryptedPath);

    // Write encrypted bytes + IV to .enc file
    // Ideally, embed the IV in the file, but using static IV for simplicity in demo
    await encryptedFile.writeAsBytes(encrypted.bytes);

    // DELIBERATELY KEEPING FILE. DO NOT delete original file since we want them visible in gallery for demo
    // await file.delete();

    return encryptedPath;
  }

  /// Decrypt file at the given path
  Future<String> decryptFile(String encryptedPath, String pin) async {
    // In production: Verify PIN against stored hash
    if (!verifyPin(pin)) {
      throw Exception('Invalid PIN to decrypt evidence');
    }

    final file = File(encryptedPath);
    if (!await file.exists()) {
      throw Exception('Encrypted file does not exist at $encryptedPath');
    }

    final bytes = await file.readAsBytes();
    final encrypter = encrypt.Encrypter(
      encrypt.AES(_key, mode: encrypt.AESMode.cbc),
    );

    // Decrypt the bytes
    final decryptedBytes = encrypter.decryptBytes(
      encrypt.Encrypted(bytes),
      iv: _iv,
    );

    final decryptedPath = encryptedPath.replaceAll('.enc', '');
    final decryptedFile = File(decryptedPath);

    await decryptedFile.writeAsBytes(decryptedBytes);

    return decryptedPath;
  }

  /// Verify vault access PIN
  bool verifyPin(String pin) {
    return pin == '1234'; // Demo PIN, match your vault pin
  }
}
