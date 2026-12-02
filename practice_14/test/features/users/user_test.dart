import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:practice_14/features/users/user.dart';

const userJson =
    '{"id":1,"name":"Leanne Graham","username":"Bret","email":"Sincere@april.biz","address":{"street":"Kulas Light","suite":"Apt. 556","city":"Gwenborough","zipcode":"92998-3874","geo":{"lat":"-37.3159","lng":"81.1496"}},"phone":"1-770-736-8031 x56442","website":"hildegard.org","company":{"name":"Romaguera-Crona","catchPhrase":"Multi-layered client-server neural-net","bs":"harness real-time e-markets"}}';
void main() {
  test('valid user', () {
    final u = User.fromJson(jsonDecode(userJson) as Map<String, dynamic>);
    expect(u.name, 'Leanne Graham');
    expect(u.address.city, 'Gwenborough');
    expect(u.address.geo.lat, -37.3159);
  });
  test('wrong id type', () {
    final data = jsonDecode(userJson) as Map<String, dynamic>;
    data['id'] = '1';
    expect(() => User.fromJson(data), throwsA(isA<TypeError>()));
  });
  test('numeric latitude violates contract', () {
    expect(
      () => Geo.fromJson({'lat': -37.3159, 'lng': '81.1496'}),
      throwsA(isA<TypeError>()),
    );
  });
}
