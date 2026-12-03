import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() => runApp(
  ChangeNotifierProvider(
    create: (_) => Counter(),
    child: const MaterialApp(home: CounterPage()),
  ),
);

class Counter extends ChangeNotifier {
  int count = 0;
  void increment() {
    count++;
    notifyListeners();
  }
}

class CounterPage extends StatelessWidget {
  const CounterPage({super.key, this.second = false});
  final bool second;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(second ? 'Second screen' : 'Counter')),
    body: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '${context.watch<Counter>().count}',
            style: const TextStyle(fontSize: 48),
          ),
          ElevatedButton(
            onPressed: () => context.read<Counter>().increment(),
            child: const Text('Increment'),
          ),
          if (!second)
            ElevatedButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => const CounterPage(second: true),
                ),
              ),
              child: const Text('Second screen'),
            ),
        ],
      ),
    ),
  );
}
