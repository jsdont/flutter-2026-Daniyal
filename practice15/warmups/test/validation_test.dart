import 'package:flutter_test/flutter_test.dart';
import 'package:interview_warmups/form/main.dart';

void main() => test('pages accepts zero or more whole pages', () {
  expect(validatePages('0'), isNull);
  expect(validatePages(' 19 '), isNull);
  for (final value in ['', '-1', '2.5', 'ten']) {
    expect(validatePages(value), isNotNull);
  }
});
