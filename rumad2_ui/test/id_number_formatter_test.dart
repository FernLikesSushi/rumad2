import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rumad2_ui/util/id_number_formatter.dart';

void main() {
  final formatter = IdNumberFormatter();

  TextEditingValue type(String text) =>
      formatter.formatEditUpdate(TextEditingValue.empty, TextEditingValue(
        text: text,
      ));

  test('groups digits as xxx-xx-xxxx while typing', () {
    expect(type('1').text, '1');
    expect(type('1234').text, '123-4');
    expect(type('123456').text, '123-45-6');
    expect(type('123456789').text, '123-45-6789');
  });

  test('re-derives groupings from raw digits', () {
    // Typing across or deleting back across a dash never leaves stray ones,
    // and pasted junk or extra digits are dropped past the nine-digit cap.
    expect(type('12-3').text, '123');
    expect(type('12-').text, '12');
    expect(type('801-23-45678 99999').text, '801-23-4567');
  });

  test('keeps the caret at the end', () {
    final value = type('12345');
    expect(value.text, '123-45');
    expect(value.selection.baseOffset, value.text.length);
    expect(value.selection, const TextSelection.collapsed(offset: 6));
  });
}
