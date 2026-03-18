import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/location_model.dart';
import '../../models/mock_preset.dart';
import '../../providers/location_provider.dart';
import 'widgets/coordinate_input.dart';
import 'widgets/map_picker.dart';
import 'widgets/mock_toggle.dart';
import 'widgets/preset_list.dart';

class MockLocationScreen extends StatelessWidget {
  const MockLocationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mock Location'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Consumer<LocationProvider>(
        builder: (context, provider, _) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                MockToggle(
                  isMockMode: provider.isMockMode,
                  onToggle: () => provider.toggleMockMode(),
                ),
                const SizedBox(height: 16),
                if (provider.isMockMode) ...[
                  MapPicker(
                    initialLatitude:
                        provider.currentLocation?.latitude,
                    initialLongitude:
                        provider.currentLocation?.longitude,
                    onLocationPicked: (lat, lng) {
                      provider.mockService?.setMockLocation(
                        latitude: lat,
                        longitude: lng,
                      );
                      provider.fetchCurrentLocation();
                    },
                  ),
                  const SizedBox(height: 16),
                  CoordinateInput(
                    onSubmit: (lat, lng) {
                      provider.mockService?.setMockLocation(
                        latitude: lat,
                        longitude: lng,
                      );
                      provider.fetchCurrentLocation();
                    },
                  ),
                  const SizedBox(height: 16),
                  PresetList(
                    presets: MockPreset.defaults,
                    onPresetSelected: (preset) {
                      provider.mockService?.setMockLocation(
                        latitude: preset.latitude,
                        longitude: preset.longitude,
                      );
                      provider.fetchCurrentLocation();
                    },
                  ),
                  const SizedBox(height: 16),
                  _buildRouteSimulationCard(context, provider),
                ],
                const SizedBox(height: 24),
                _buildCurrentLocationCard(context, provider),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildRouteSimulationCard(
      BuildContext context, LocationProvider provider) {
    final mockService = provider.mockService;
    final isSimulating = mockService?.isSimulatingRoute ?? false;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Route Simulation',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              isSimulating ? 'Simulating...' : 'Not active',
              style: TextStyle(
                color: isSimulating ? Colors.green : Colors.grey,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                ElevatedButton.icon(
                  onPressed: isSimulating
                      ? null
                      : () {
                          _startDemoRoute(provider);
                        },
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Start Demo Route'),
                ),
                const SizedBox(width: 8),
                if (isSimulating)
                  ElevatedButton.icon(
                    onPressed: () {
                      mockService?.stopRouteSimulation();
                    },
                    icon: const Icon(Icons.stop),
                    label: const Text('Stop'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _startDemoRoute(LocationProvider provider) {
    final now = DateTime.now();
    final waypoints = [
      LocationModel(
          latitude: 40.7128, longitude: -74.0060, timestamp: now),
      LocationModel(
          latitude: 40.7138, longitude: -74.0050, timestamp: now),
      LocationModel(
          latitude: 40.7148, longitude: -74.0040, timestamp: now),
      LocationModel(
          latitude: 40.7158, longitude: -74.0030, timestamp: now),
    ];

    provider.mockService?.setRouteWaypoints(waypoints);
    provider.mockService?.setSpeed(5.0);
    provider.mockService?.startRouteSimulation();
    provider.startListening();
  }

  Widget _buildCurrentLocationCard(
      BuildContext context, LocationProvider provider) {
    final location = provider.currentLocation;
    final error = provider.error;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'Current Location',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const Spacer(),
                if (location?.isMocked ?? false)
                  Chip(
                    label: const Text('MOCKED'),
                    backgroundColor: Colors.orange.shade100,
                    labelStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            if (error != null)
              Text(error, style: const TextStyle(color: Colors.red)),
            if (location != null) ...[
              Text('Lat: ${location.latitude.toStringAsFixed(6)}'),
              Text('Lng: ${location.longitude.toStringAsFixed(6)}'),
              Text('Alt: ${location.altitude.toStringAsFixed(1)}m'),
              Text('Accuracy: ${location.accuracy.toStringAsFixed(1)}m'),
              Text('Time: ${location.timestamp.toLocal()}'),
            ],
            if (location == null && error == null)
              const Text(
                'No location data',
                style: TextStyle(color: Colors.grey),
              ),
          ],
        ),
      ),
    );
  }
}
