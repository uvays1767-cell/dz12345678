extension StringX on String {
  bool get isBlank => trim().isEmpty;

  /// "mens-shirts" -> "Mens shirts"
  String get capitalized {
    final text = replaceAll('-', ' ').trim();
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1);
  }
}
