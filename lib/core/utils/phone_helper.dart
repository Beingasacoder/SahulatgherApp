/// Phone number normalization and formatting helpers for Pakistan numbers.
class PhoneHelper {
  PhoneHelper._();

  /// Normalizes any Pakistani phone input into `03XXXXXXXXX` (11-digit local) format.
  ///
  /// Examples:
  /// - `+923001234567` -> `03001234567`
  /// - `923001234567` -> `03001234567`
  /// - `00923001234567` -> `03001234567`
  /// - `3001234567` -> `03001234567`
  /// - `0300-1234567` -> `03001234567`
  static String normalizePhone(String input) {
    final digits = input.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return '';

    if (digits.startsWith('0092') && digits.length >= 13) {
      return '0${digits.substring(4)}';
    }
    if (digits.startsWith('92') && digits.length >= 11) {
      return '0${digits.substring(2)}';
    }
    if (digits.startsWith('3') && digits.length == 10) {
      return '0$digits';
    }
    return digits;
  }

  /// Converts a phone input into `+923XXXXXXXXX` E.164 format when possible.
  static String toE164(String input) {
    final normalized = normalizePhone(input);
    if (normalized.isEmpty) return '';
    if (normalized.startsWith('0') && normalized.length >= 11) {
      return '+92${normalized.substring(1)}';
    }
    if (normalized.startsWith('92')) {
      return '+$normalized';
    }
    return '+92$normalized';
  }
}
