import 'package:flutter/material.dart';

String? validatePages(String? text) {
  final value = int.tryParse(text?.trim() ?? '');
  return value == null || value < 0
      ? 'Enter a non-negative whole number'
      : null;
}

void main() => runApp(const MaterialApp(home: ReadingForm()));

class ReadingForm extends StatefulWidget {
  const ReadingForm({super.key});
  @override
  State<ReadingForm> createState() => _ReadingFormState();
}

class _ReadingFormState extends State<ReadingForm> {
  final _key = GlobalKey<FormState>();
  final _title = TextEditingController(), _pages = TextEditingController();
  @override
  void dispose() {
    _title.dispose();
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Reading note')),
    body: Form(
      key: _key,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextFormField(
            controller: _title,
            decoration: const InputDecoration(labelText: 'Title'),
            textInputAction: TextInputAction.next,
            validator: (v) => (v ?? '').trim().isEmpty ? 'Enter a title' : null,
          ),
          TextFormField(
            controller: _pages,
            decoration: const InputDecoration(labelText: 'Pages read'),
            keyboardType: TextInputType.number,
            validator: validatePages,
          ),
          FilledButton(
            onPressed: () {
              if (_key.currentState!.validate()) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      '${_title.text.trim()}: ${_pages.text.trim()} pages',
                    ),
                  ),
                );
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    ),
  );
}
