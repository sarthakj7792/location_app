import 'package:flutter/material.dart';

class MockToggle extends StatelessWidget {
  final bool isMockMode;
  final VoidCallback onToggle;

  const MockToggle({
    super.key,
    required this.isMockMode,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: isMockMode ? Colors.orange.shade50 : null,
      child: SwitchListTile(
        title: const Text('Mock Location Mode'),
        subtitle: Text(
          isMockMode
              ? 'Using fake location data'
              : 'Using real GPS location',
        ),
        value: isMockMode,
        onChanged: (_) => onToggle(),
        secondary: Icon(
          isMockMode ? Icons.location_off : Icons.location_on,
          color: isMockMode ? Colors.orange : Colors.green,
        ),
      ),
    );
  }
}
