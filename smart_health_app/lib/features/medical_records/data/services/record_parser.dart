class RecordParser {
  String parseCategory(String text) {
    final lowerText = text.toLowerCase();

    if (lowerText.contains('prescription') ||
        lowerText.contains('medicine') ||
        lowerText.contains('medication')) {
      return 'Prescription';
    }

    if (lowerText.contains('blood test') ||
        lowerText.contains('laboratory') ||
        lowerText.contains('lab result')) {
      return 'Lab Result';
    }

    if (lowerText.contains('x-ray') ||
        lowerText.contains('radiology') ||
        lowerText.contains('scan')) {
      return 'Radiology';
    }

    return 'Other';
  }

  String? parseDate(String text) {
    final datePattern = RegExp(r'\b(\d{1,2}[/-]\d{1,2}[/-]\d{2,4})\b');

    final match = datePattern.firstMatch(text);

    return match?.group(1);
  }

  String? parseDoctor(String text) {
    final doctorPattern = RegExp(
      r'(?:Dr\.?|Doctor)\s+([A-Z][a-z]+(?:\s+[A-Z][a-z]+)*)',
      caseSensitive: false,
    );

    final match = doctorPattern.firstMatch(text);

    return match?.group(1);
  }

  double? parseAmount(String text) {
    final amountPattern = RegExp(
      r'(?:EGP|LE|USD|\$|€|£)\s*([\d,]+(?:\.\d{1,2})?)'
      r'|([\d,]+(?:\.\d{1,2})?)\s*(?:EGP|LE|USD)',
      caseSensitive: false,
    );

    final match = amountPattern.firstMatch(text);

    final amountText = match?.group(1) ?? match?.group(2);

    if (amountText == null) return null;

    return double.tryParse(amountText.replaceAll(',', ''));
  }

  Map<String, dynamic> parse(String text) {
    return {
      'category': parseCategory(text),
      'date': parseDate(text),
      'doctor': parseDoctor(text),
      'amount': parseAmount(text),
    };
  }
}
