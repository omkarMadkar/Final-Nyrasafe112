class VoiceStorage {
  static Future<void> saveEmbedding(String path, List<double> embedding) async {
    // No-op on web (can be implemented with localStorage/IndexedDB if needed)
  }

  static Future<List<double>?> loadEmbedding(String path) async {
    return null;
  }
}
