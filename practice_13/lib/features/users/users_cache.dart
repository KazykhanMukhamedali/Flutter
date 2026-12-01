import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import 'user.dart';

class UsersCache {
  Future<File> _file() async {
    final directory = await getApplicationDocumentsDirectory();
    return File('${directory.path}/users.json');
  }

  Future<void> save(List<User> users) async {
    final file = await _file();
    await file.writeAsString(jsonEncode(users.map((u) => u.toJson()).toList()));
  }

  Future<List<User>?> load() async {
    final file = await _file();
    if (!await file.exists()) return null;

    final data = jsonDecode(await file.readAsString()) as List;
    return data.map((e) => User.fromJson(e as Map<String, dynamic>)).toList();
  }
}
