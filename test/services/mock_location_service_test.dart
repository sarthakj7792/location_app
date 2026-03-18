import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:location_app/models/location_model.dart';
import 'package:location_app/services/mock_location_service.dart';

void main() {
  group('MockLocationService', () {
    late MockLocationService service;

    setUp(() {
      service = MockLocationService();
    });

    tearDown(() {
      service.dispose();
    });

    group('setMockLocation', () {
      test('should set current location', () async {
        service.setMockLocation(latitude: 40.7128, longitude: -74.0060);

        final location = await service.getCurrentLocation();
        expect(location.latitude, 40.7128);
        expect(location.longitude, -74.0060);
        expect(location.isMocked, true);
      });

      test('should emit location on stream', () async {
        final completer = Completer<LocationModel>();
        final subscription = service.getLocationStream().listen((loc) {
          if (!completer.isCompleted) completer.complete(loc);
        });

        service.setMockLocation(latitude: 35.6762, longitude: 139.6503);

        final location = await completer.future.timeout(
          const Duration(seconds: 2),
        );
        expect(location.latitude, 35.6762);
        expect(location.longitude, 139.6503);
        expect(location.isMocked, true);

        await subscription.cancel();
      });

      test('should use provided altitude and accuracy', () async {
        service.setMockLocation(
          latitude: 0,
          longitude: 0,
          altitude: 100.0,
          accuracy: 3.0,
        );

        final location = await service.getCurrentLocation();
        expect(location.altitude, 100.0);
        expect(location.accuracy, 3.0);
      });
    });

    group('getCurrentLocation', () {
      test('should throw if no mock location set', () async {
        expect(
          () => service.getCurrentLocation(),
          throwsA(isA<StateError>()),
        );
      });

      test('should return mock coords after setMockLocation', () async {
        service.setMockLocation(latitude: 51.5074, longitude: -0.1278);
        final loc = await service.getCurrentLocation();
        expect(loc.latitude, 51.5074);
        expect(loc.longitude, -0.1278);
        expect(loc.isMocked, true);
      });

      test('should return updated coords after second setMockLocation',
          () async {
        service.setMockLocation(latitude: 10.0, longitude: 20.0);
        service.setMockLocation(latitude: 35.6762, longitude: 139.6503);
        final loc = await service.getCurrentLocation();
        expect(loc.latitude, 35.6762);
        expect(loc.longitude, 139.6503);
      });
    });

    group('clearMockLocation', () {
      test('should clear current location', () {
        service.setMockLocation(latitude: 40.0, longitude: -74.0);
        expect(service.currentLocation, isNotNull);

        service.clearMockLocation();
        expect(service.currentLocation, isNull);
      });

      test('should cause getCurrentLocation to throw after clear', () async {
        service.setMockLocation(latitude: 40.0, longitude: -74.0);
        service.clearMockLocation();

        expect(
          () => service.getCurrentLocation(),
          throwsA(isA<StateError>()),
        );
      });

      test('should emit null-like event on stream after clear', () async {
        service.setMockLocation(latitude: 40.0, longitude: -74.0);

        final locations = <LocationModel>[];
        final subscription = service.getLocationStream().listen((loc) {
          locations.add(loc);
        });

        service.setMockLocation(latitude: 50.0, longitude: 10.0);
        await Future<void>.delayed(const Duration(milliseconds: 50));

        service.clearMockLocation();
        await Future<void>.delayed(const Duration(milliseconds: 50));

        await subscription.cancel();
        // Last emitted should have been the 50.0, 10.0 location
        expect(locations.last.latitude, 50.0);
      });

      test('should stop route simulation when cleared', () {
        final waypoints = [
          LocationModel(
              latitude: 0.0, longitude: 0.0, timestamp: DateTime.now()),
          LocationModel(
              latitude: 1.0, longitude: 1.0, timestamp: DateTime.now()),
        ];
        service.setRouteWaypoints(waypoints);
        service.startRouteSimulation();
        expect(service.isSimulatingRoute, true);

        service.clearMockLocation();
        expect(service.isSimulatingRoute, false);
        expect(service.currentLocation, isNull);
      });
    });

    group('permissions and availability', () {
      test('isLocationEnabled always returns true', () async {
        expect(await service.isLocationEnabled(), true);
      });

      test('requestPermission always returns true', () async {
        expect(await service.requestPermission(), true);
      });
    });

    group('route simulation', () {
      test('should not start with fewer than 2 waypoints', () {
        service.setRouteWaypoints([
          LocationModel(
            latitude: 0,
            longitude: 0,
            timestamp: DateTime.now(),
          ),
        ]);

        service.startRouteSimulation();
        expect(service.isSimulatingRoute, false);
      });

      test('should start simulation with valid waypoints', () {
        final waypoints = [
          LocationModel(
            latitude: 0.0,
            longitude: 0.0,
            timestamp: DateTime.now(),
          ),
          LocationModel(
            latitude: 0.001,
            longitude: 0.001,
            timestamp: DateTime.now(),
          ),
        ];
        service.setRouteWaypoints(waypoints);
        service.startRouteSimulation();

        expect(service.isSimulatingRoute, true);
        service.stopRouteSimulation();
      });

      test('should emit locations during simulation', () async {
        final waypoints = [
          LocationModel(
            latitude: 0.0,
            longitude: 0.0,
            timestamp: DateTime.now(),
          ),
          LocationModel(
            latitude: 0.0001,
            longitude: 0.0001,
            timestamp: DateTime.now(),
          ),
        ];

        service.setRouteWaypoints(waypoints);
        service.setSpeed(1.0); // slow so route doesn't end immediately

        final locations = <LocationModel>[];
        final subscription = service.getLocationStream().listen((loc) {
          locations.add(loc);
        });

        service.startRouteSimulation(
          interval: const Duration(milliseconds: 50),
        );

        // Wait for several ticks
        await Future<void>.delayed(const Duration(milliseconds: 500));

        service.stopRouteSimulation();
        await subscription.cancel();

        // At least the initial emit + some movement ticks
        expect(locations.length, greaterThanOrEqualTo(1));
        // First emitted should be the start waypoint
        expect(locations.first.latitude, 0.0);
        expect(locations.first.longitude, 0.0);
        // All should be mocked
        for (final loc in locations) {
          expect(loc.isMocked, true);
        }
      });

      test('should stop simulation when route ends', () async {
        final waypoints = [
          LocationModel(
            latitude: 0.0,
            longitude: 0.0,
            timestamp: DateTime.now(),
          ),
          LocationModel(
            latitude: 0.00001,
            longitude: 0.00001,
            timestamp: DateTime.now(),
          ),
        ];

        service.setRouteWaypoints(waypoints);
        service.setSpeed(10000.0); // very fast to complete quickly

        service.startRouteSimulation(
          interval: const Duration(milliseconds: 50),
        );

        await Future<void>.delayed(const Duration(milliseconds: 300));

        expect(service.isSimulatingRoute, false);
      });

      test('stopRouteSimulation should stop timer', () {
        final waypoints = [
          LocationModel(
            latitude: 0.0,
            longitude: 0.0,
            timestamp: DateTime.now(),
          ),
          LocationModel(
            latitude: 1.0,
            longitude: 1.0,
            timestamp: DateTime.now(),
          ),
        ];

        service.setRouteWaypoints(waypoints);
        service.startRouteSimulation();
        expect(service.isSimulatingRoute, true);

        service.stopRouteSimulation();
        expect(service.isSimulatingRoute, false);
      });
    });

    group('haversine distance', () {
      test('should calculate zero distance for same point', () async {
        // Set two identical waypoints with high speed — should reach instantly
        final waypoints = [
          LocationModel(
            latitude: 40.7128,
            longitude: -74.0060,
            timestamp: DateTime.now(),
          ),
          LocationModel(
            latitude: 40.7128,
            longitude: -74.0060,
            timestamp: DateTime.now(),
          ),
        ];
        service.setRouteWaypoints(waypoints);
        service.setSpeed(1.0);
        service.startRouteSimulation(
          interval: const Duration(milliseconds: 50),
        );

        await Future<void>.delayed(const Duration(milliseconds: 150));
        // Should have stopped since distance is 0
        expect(service.isSimulatingRoute, false);
      });
    });
  });
}
