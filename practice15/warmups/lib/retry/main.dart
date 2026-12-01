import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

enum View { loading, error, empty, data }

enum Reply { books, failure, empty }

class FakeRepository {
  Reply next = Reply.books;
  Future<List<String>> fetch() async {
    final reply = next;
    if (reply == Reply.failure) next = Reply.books;
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return switch (reply) {
      Reply.books => ['The Hobbit', 'Earthsea'],
      Reply.empty => [],
      Reply.failure => throw StateError('Offline'),
    };
  }
}

class ListModel extends ChangeNotifier {
  ListModel(this.repo);
  final FakeRepository repo;
  View view = View.empty;
  List<String> items = [];
  Future<void> load() async {
    if (view == View.loading) return;
    view = View.loading;
    notifyListeners();
    try {
      items = await repo.fetch();
      view = items.isEmpty ? View.empty : View.data;
    } on StateError {
      view = View.error;
    }
    notifyListeners();
  }
}

void main() => runApp(
  ChangeNotifierProvider(
    create: (_) => ListModel(FakeRepository())..load(),
    child: const MaterialApp(home: RetryPage()),
  ),
);

class RetryPage extends StatelessWidget {
  const RetryPage({super.key});
  @override
  Widget build(BuildContext context) {
    final model = context.watch<ListModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('A list that can fail')),
      body: Column(
        children: [
          Wrap(
            children: [
              for (final reply in Reply.values)
                TextButton(
                  onPressed: model.view == View.loading
                      ? null
                      : () {
                          model.repo.next = reply;
                          model.load();
                        },
                  child: Text(reply.name),
                ),
            ],
          ),
          Expanded(
            child: switch (model.view) {
              View.loading => const Center(child: CircularProgressIndicator()),
              View.error => Center(
                child: FilledButton(
                  onPressed: model.load,
                  child: const Text('Retry'),
                ),
              ),
              View.empty => const Center(child: Text('No books yet')),
              View.data => ListView(
                children: [
                  for (final item in model.items) ListTile(title: Text(item)),
                ],
              ),
            },
          ),
        ],
      ),
    );
  }
}
