import '../../core/constants/app_constants.dart';

/// Memberi SARAN kategori dari nama toko & item. Pengguna tetap bisa mengubahnya.
class CategorySuggester {
  static String? suggest(String merchant, List<String> itemNames) {
    final text = '$merchant ${itemNames.join(' ')}'.toLowerCase();
    String? best;
    var bestScore = 0;
    AppConstants.categoryKeywords.forEach((category, keywords) {
      final score = keywords.where((k) => text.contains(k)).length;
      if (score > bestScore) {
        best = category;
        bestScore = score;
      }
    });
    return best;
  }
}
