import 'package:flutter_test/flutter_test.dart';
import 'package:counter_app/main.dart';

void main() {
  test('counter increments', () {
    final c = Counter();
    c.increment();
    expect(c.count, 1);
    c.dispose();
  });
}
