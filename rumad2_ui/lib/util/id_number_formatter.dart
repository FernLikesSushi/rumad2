import 'package:flutter/services.dart';

/// Formats a student ID as it is typed: nine digits rendered `123-45-6789`.
/// Shared by every student-ID field (the login screen and the enroll
/// dialog) so they format alike; readers strip the dashes back off with
/// `text.replaceAll(RegExp(r'\D'), '')`.
class IdNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final allDigits = newValue.text.replaceAll(RegExp(r'\D'), '');
    final digits = allDigits.substring(0, allDigits.length.clamp(0, 9));
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i == 3 || i == 5) buffer.write('-');
      buffer.write(digits[i]);
    }
    final formatted = buffer.toString();
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
