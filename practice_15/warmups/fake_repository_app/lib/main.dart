import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

abstract class Repository {
  Future<List<String>> fetch();
}

class FakeRepository implements Repository {
  bool fail = false;
  bool empty = false;
  @override
  Future<List<String>> fetch() async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (fail) throw StateError('Fake network error');
    return empty ? [] : ['Alice', 'Bob', 'Charlie'];
  }
}

enum Status { loading, error, empty, data }

class UsersModel extends ChangeNotifier {
  UsersModel(this.repository);
  final Repository repository;
  Status status = Status.loading;
  List<String> users = [];
  bool _disposed = false;
  Future<void> load() async {
    if (_disposed) return;
    status = Status.loading;
    notifyListeners();
    try {
      users = await repository.fetch();
      status = users.isEmpty ? Status.empty : Status.data;
    } catch (_) {
      status = Status.error;
    }
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

void main() {
  final repo = FakeRepository();
  runApp(
    ChangeNotifierProvider(
      create: (_) => UsersModel(repo)..load(),
      child: MaterialApp(home: UsersPage(repo: repo)),
    ),
  );
}

class UsersPage extends StatelessWidget {
  const UsersPage({super.key, required this.repo});
  final FakeRepository repo;
  @override
  Widget build(BuildContext context) {
    final model = context.watch<UsersModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Fake repository')),
      body: Column(
        children: [
          Wrap(
            spacing: 8,
            children: [
              ElevatedButton(
                onPressed: model.status == Status.loading
                    ? null
                    : () {
                        repo.fail = false;
                        repo.empty = false;
                        model.load();
                      },
                child: const Text('Data'),
              ),
              ElevatedButton(
                onPressed: model.status == Status.loading
                    ? null
                    : () {
                        repo.fail = true;
                        model.load();
                      },
                child: const Text('Fail'),
              ),
              ElevatedButton(
                onPressed: model.status == Status.loading
                    ? null
                    : () {
                        repo.fail = false;
                        repo.empty = true;
                        model.load();
                      },
                child: const Text('Empty'),
              ),
            ],
          ),
          Expanded(
            child: switch (model.status) {
              Status.loading => const Center(
                child: CircularProgressIndicator(),
              ),
              Status.error => Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Network error'),
                    ElevatedButton(
                      onPressed: () {
                        repo.fail = false;
                        model.load();
                      },
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
              Status.empty => const Center(child: Text('No users')),
              Status.data => ListView(
                children: [
                  for (final user in model.users) ListTile(title: Text(user)),
                ],
              ),
            },
          ),
        ],
      ),
    );
  }
}
