import 'package:flutter_test/flutter_test.dart';
import 'package:wosafe/sos.dart';

void main() {
  test('numbersFrom keeps numbers and skips contacts without one', () {
    expect(
      numbersFrom(['Mom***+919876543210', 'NoPhone***', 'Dad*** 9876500000 ']),
      ['+919876543210', '9876500000'],
    );
  });

  test('normalizePhone uses India rules, never another country code', () {
    expect(normalizePhone('098765 43210'), '+919876543210');
    expect(normalizePhone('98765-43210'), '+919876543210');
    expect(normalizePhone('919876543210'), '+919876543210');
    expect(normalizePhone('+44 20 7946 0958'), '+442079460958');
    expect(normalizePhone('100'), '100');
  });
}
