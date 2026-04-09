import 'dart:io';
import 'dart:convert';

class VoiceStorage {
  static Future<void> saveEmbedding(String path, List<double> embedding) async {
    final file = File(path);
    await file.writeAsString(jsonEncode(embedding));
  }

  static Future<List<double>?> loadEmbedding(String path) async {
    try {
      final file = File(path);
      if (await file.exists()) {
        final content = await file.readAsString();
        return (jsonDecode(content) as List).map((e) => (e as num).toDouble()).toList();
      }
    } catch (_) {}
    return null;
  }
}
