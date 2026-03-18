import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../../models/location_model.dart';
import '../../providers/location_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final MapController _mapController = MapController();
  bool _followLocation = true;
  bool _mapReady = false;
  late final LocationProvider _provider;

  @override
  void initState() {
    super.initState();
    _provider = context.read<LocationProvider>();
    _provider.addListener(_onLocationChanged);
    _provider.startListening();
  }

  void _onLocationChanged() {
    if (!mounted || !_mapReady || !_followLocation) return;
    final location = _provider.currentLocation;
    if (location == null) return;

    _mapController.move(
      LatLng(location.latitude, location.longitude),
      _mapController.camera.zoom,
    );
  }

  @override
  void dispose() {
    _provider.removeListener(_onLocationChanged);
    _provider.stopListening();
    _mapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Location App'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          Consumer<LocationProvider>(
            builder: (context, provider, _) {
              if (provider.isMockMode) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Chip(
                    avatar: const Icon(Icons.warning, size: 16),
                    label: const Text('MOCK'),
                    backgroundColor: Colors.orange.shade100,
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      body: Consumer<LocationProvider>(
        builder: (context, provider, _) {
          final location = provider.currentLocation;
          final error = provider.error;
          final center = location != null
              ? LatLng(location.latitude, location.longitude)
              : const LatLng(0, 0);

          return Stack(
            children: [
              FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCenter: center,
                  initialZoom: location != null ? 15.0 : 2.0,
                  onMapReady: () {
                    _mapReady = true;
                    if (location != null && _followLocation) {
                      _mapController.move(
                        LatLng(location.latitude, location.longitude),
                        15.0,
                      );
                    }
                  },
                  onPositionChanged: (position, hasGesture) {
                    if (hasGesture) {
                      setState(() => _followLocation = false);
                    }
                  },
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.example.location_app',
                  ),
                  if (location != null)
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: center,
                          width: 40,
                          height: 40,
                          child: Icon(
                            Icons.location_pin,
                            size: 40,
                            color: location.isMocked
                                ? Colors.orange
                                : Colors.blue,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: _buildInfoBar(context, provider, error, location),
              ),
              if (!_followLocation && location != null)
                Positioned(
                  right: 16,
                  bottom: 100,
                  child: FloatingActionButton.small(
                    onPressed: () {
                      setState(() => _followLocation = true);
                      _mapController.move(
                        LatLng(location.latitude, location.longitude),
                        _mapController.camera.zoom,
                      );
                    },
                    child: const Icon(Icons.my_location),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildInfoBar(BuildContext context, LocationProvider provider,
      String? error, LocationModel? location) {
    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface.withAlpha(230),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(25),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (error != null)
            Text(error,
                style: TextStyle(color: Colors.red.shade700, fontSize: 13)),
          if (location != null) ...[
            Row(
              children: [
                Icon(
                  provider.isMockMode
                      ? Icons.location_off
                      : Icons.location_on,
                  size: 18,
                  color: provider.isMockMode ? Colors.orange : Colors.blue,
                ),
                const SizedBox(width: 8),
                Text(
                  '${location.latitude.toStringAsFixed(6)}, '
                  '${location.longitude.toStringAsFixed(6)}',
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 14),
                ),
                const Spacer(),
                Text(
                  '${location.accuracy.toStringAsFixed(0)}m',
                  style: TextStyle(
                      color: Colors.grey.shade600, fontSize: 12),
                ),
                if (location.isMocked) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade100,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text(
                      'MOCKED',
                      style: TextStyle(
                          fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ],
            ),
          ],
          if (location == null && error == null)
            const Text('Waiting for location...',
                style: TextStyle(color: Colors.grey, fontSize: 13)),
        ],
      ),
    );
  }
}
