import 'package:flutter/material.dart';

import '../../../models/mock_preset.dart';

class PresetList extends StatelessWidget {
  final List<MockPreset> presets;
  final void Function(MockPreset preset) onPresetSelected;

  const PresetList({
    super.key,
    required this.presets,
    required this.onPresetSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Preset Locations',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            ...presets.map(
              (preset) => ListTile(
                leading: const Icon(Icons.place),
                title: Text(preset.name),
                subtitle: Text(preset.description),
                trailing: Text(
                  '${preset.latitude.toStringAsFixed(2)}, ${preset.longitude.toStringAsFixed(2)}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                onTap: () {
                  onPresetSelected(preset);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Location set to ${preset.name}'),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
