import 'package:flutter_test/flutter_test.dart';
import 'package:practice_14/features/users/user.dart';

void main() {
  test('Geo JSON round trip', () {
    const original = Geo(lat: 43.25, lng: 76.95);
    final restored = Geo.fromJson(original.toJson());

    expect(restored.lat, original.lat);
    expect(restored.lng, original.lng);
  });
}
