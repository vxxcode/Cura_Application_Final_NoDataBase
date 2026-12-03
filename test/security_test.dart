import 'package:flutter_test/flutter_test.dart';
import 'package:cura/util.dart';

void main() {
  test('password hashes are salted and verify correctly', () {
    final a = hashPassword('Demo@1234', iterations: 1000);
    final b = hashPassword('Demo@1234', iterations: 1000);
    expect(a == b, false); // different salts
    expect(verifyPassword('Demo@1234', a), true);
    expect(verifyPassword('demo@1234', a), false);
    expect(verifyPassword('anything', 'not-a-hash'), false);
  });

  test('password policy', () {
    expect(passwordIssue('short1A'), isNotNull);
    expect(passwordIssue('alllowercase1'), isNotNull);
    expect(passwordIssue('ALLUPPERCASE1'), isNotNull);
    expect(passwordIssue('NoNumbersHere'), isNotNull);
    expect(passwordIssue('Good@Pass1'), isNull);
  });

  test('phone numbers are normalised', () {
    expect(normalizePhone('0917 123 4567'), '09171234567');
    expect(normalizePhone('+639171234567'), '09171234567');
    expect(normalizePhone('12345'), isNull);
  });

  test('sanitize strips control characters', () {
    expect(sanitize('  hi\u0000   there\n'), 'hi there');
  });
}
