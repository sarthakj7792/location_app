import 'dart:async';
import 'dart:math';

import '../models/location_model.dart';
import 'location_service.dart';

class MockLocationService implements LocationService {
  LocationModel? _currentLocation;
  final StreamController<LocationModel> _locationController =
      StreamController<LocationModel>.broadcast();
  Timer? _movementTimer;
  List<LocationModel> _routeWaypoints = [];
  int _currentWaypointIndex = 0;
  double _speedMetersPerSecond = 1.4; // walking speed ~5km/h

  LocationModel? get currentLocation => _currentLocation;
  bool get isSimulatingRoute => _movementTimer?.isActive ?? false;

  void setMockLocation({
    required double latitude,
    required double longitude,
    double altitude = 0.0,
    double accuracy = 5.0,
  }) {
    _currentLocation = LocationModel(
      latitude: latitude,
      longitude: longitude,
      altitude: altitude,
      accuracy: accuracy,
      timestamp: DateTime.now(),
      isMocked: true,
    );
    _locationController.add(_currentLocation!);
  }

  void clearMockLocation() {
    stopRouteSimulation();
    _currentLocation = null;
  }

  void setRouteWaypoints(List<LocationModel> waypoints) {
    _routeWaypoints = List.unmodifiable(waypoints);
    _currentWaypointIndex = 0;
  }

  void setSpeed(double metersPerSecond) {
    _speedMetersPerSecond = metersPerSecond;
  }

  void startRouteSimulation({Duration interval = const Duration(seconds: 1)}) {
    if (_routeWaypoints.length < 2) return;
    stopRouteSimulation();

    _currentWaypointIndex = 0;
    _currentLocation = _routeWaypoints[0].copyWith(
      timestamp: DateTime.now(),
      isMocked: true,
    );
    _locationController.add(_currentLocation!);

    _movementTimer = Timer.periodic(interval, (_) {
      _advanceAlongRoute(interval);
    });
  }

  void stopRouteSimulation() {
    _movementTimer?.cancel();
    _movementTimer = null;
  }

  void _advanceAlongRoute(Duration interval) {
    if (_currentLocation == null ||
        _currentWaypointIndex >= _routeWaypoints.length - 1) {
      stopRouteSimulation();
      return;
    }

    final current = _currentLocation!;
    final target = _routeWaypoints[_currentWaypointIndex + 1];

    final distanceToTarget = _haversineDistance(
      current.latitude,
      current.longitude,
      target.latitude,
      target.longitude,
    );

    final distanceToMove =
        _speedMetersPerSecond * interval.inMilliseconds / 1000;

    if (distanceToMove >= distanceToTarget) {
      _currentWaypointIndex++;
      _currentLocation = target.copyWith(
        timestamp: DateTime.now(),
        isMocked: true,
      );
    } else {
      final fraction = distanceToMove / distanceToTarget;
      final newLat =
          current.latitude + (target.latitude - current.latitude) * fraction;
      final newLng =
          current.longitude + (target.longitude - current.longitude) * fraction;
      _currentLocation = LocationModel(
        latitude: newLat,
        longitude: newLng,
        altitude: current.altitude,
        accuracy: current.accuracy,
        timestamp: DateTime.now(),
        isMocked: true,
      );
    }

    _locationController.add(_currentLocation!);
  }

  static double _haversineDistance(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const earthRadius = 6371000.0; // meters
    final dLat = _toRadians(lat2 - lat1);
    final dLon = _toRadians(lon2 - lon1);
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRadians(lat1)) *
            cos(_toRadians(lat2)) *
            sin(dLon / 2) *
            sin(dLon / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return earthRadius * c;
  }

  static double _toRadians(double degrees) => degrees * pi / 180;

  @override
  Future<LocationModel> getCurrentLocation() async {
    if (_currentLocation == null) {
      throw StateError('No mock location set. Call setMockLocation() first.');
    }
    return _currentLocation!;
  }

  @override
  Stream<LocationModel> getLocationStream() => _locationController.stream;

  @override
  Future<bool> isLocationEnabled() async => true;

  @override
  Future<bool> requestPermission() async => true;

  @override
  void dispose() {
    stopRouteSimulation();
    _locationController.close();
  }
}
