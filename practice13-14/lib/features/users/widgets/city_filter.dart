import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../settings/settings_model.dart';

class CityFilter extends StatelessWidget {
  const CityFilter({super.key, required this.cities, required this.selected});
  final Set<String> cities;
  final String? selected;
  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsModel?>();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: DropdownButton<String>(
        isExpanded: true,
        value: selected ?? '',
        items: [
          const DropdownMenuItem(value: '', child: Text('All cities')),
          for (final city in cities.where((e) => e.isNotEmpty).toList()..sort())
            DropdownMenuItem(value: city, child: Text(city)),
        ],
        onChanged: settings == null || settings.saving
            ? null
            : (value) async {
                try {
                  await settings.setCity(value == '' ? null : value);
                } on Exception {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Could not save the filter'),
                      ),
                    );
                  }
                }
              },
      ),
    );
  }
}
