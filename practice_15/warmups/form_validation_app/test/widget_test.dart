import 'package:flutter_test/flutter_test.dart';
import 'package:form_validation_app/main.dart';

void main() {
  test('validation rules', () {
    expect(validateName('A'), isNotNull);
    expect(validateName('Alice'), isNull);
    expect(validateEmail('bad'), isNotNull);
    expect(validateEmail('a@example.com'), isNull);
  });
}
