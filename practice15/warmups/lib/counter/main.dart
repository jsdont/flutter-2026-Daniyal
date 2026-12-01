import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class Counter extends ChangeNotifier {
  int value = 0;
  void increment() {
    value++;
    notifyListeners();
  }
}

void main() => runApp(
  ChangeNotifierProvider(
    create: (_) => Counter(),
    child: const MaterialApp(home: CounterPage()),
  ),
);

class CounterPage extends StatelessWidget {
  const CounterPage({super.key, this.second = false});
  final bool second;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(second ? 'Second counter' : 'First counter')),
    body: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('${context.watch<Counter>().value}'),
          FilledButton(
            onPressed: () => context.read<Counter>().increment(),
            child: const Text('Add one'),
          ),
          if (!second)
            TextButton(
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
