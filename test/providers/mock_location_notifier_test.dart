import 'package:flutter_test/flutter_test.dart';
import 'package:location_app/models/location_model.dart';
import 'package:location_app/providers/mock_location_notifier.dart';
import 'package:location_app/services/mock_location_service.dart';

void main() {
  group('MockLocationNotifier', () {
    late MockLocationService service;
    late MockLocationNotifier notifier;

    setUp(() {
      service = MockLocationService();
      notifier = MockLocationNotifier(service);
    });

    tearDown(() {
      notifier.dispose();
    });

    group('initial state', () {
      test('should start in idle state', () {
        expect(notifier.state, MockLocationState.idle);
        expect(notifier.isMocking, false);
        expect(notifier.mockLocation, isNull);
      });
    });

    group('setMock', () {
      test('should transition from idle to active', () {
        notifier.setMock(latitude: 40.7128, longitude: -74.0060);

        expect(notifier.state, MockLocationState.active);
        expect(notifier.isMocking, true);
      });

      test('should store mock coordinates', () {
        notifier.setMock(latitude: 35.6762, longitude: 139.6503);

        expect(notifier.mockLocation, isNotNull);
        expect(notifier.mockLocation!.latitude, 35.6762);
        expect(notifier.mockLocation!.longitude, 139.6503);
        expect(notifier.mockLocation!.isMocked, true);
      });

      test('should forward to underlying service', () async {
        notifier.setMock(latitude: 51.5074, longitude: -0.1278);

        final serviceLoc = await service.getCurrentLocation();
        expect(serviceLoc.latitude, 51.5074);
        expect(serviceLoc.longitude, -0.1278);
      });

      test('should notify listeners', () {
        int notifyCount = 0;
        notifier.addListener(() => notifyCount++);

        notifier.setMock(latitude: 10, longitude: 20);

        expect(notifyCount, 1);
      });

      test('should update coords when called again', () {
        notifier.setMock(latitude: 10, longitude: 20);
        notifier.setMock(latitude: 30, longitude: 40);

        expect(notifier.mockLocation!.latitude, 30);
        expect(notifier.mockLocation!.longitude, 40);
        expect(notifier.state, MockLocationState.active);
      });

      test('should notify on each update', () {
        int notifyCount = 0;
        notifier.addListener(() => notifyCount++);

        notifier.setMock(latitude: 10, longitude: 20);
        notifier.setMock(latitude: 30, longitude: 40);
        notifier.setMock(latitude: 50, longitude: 60);

        expect(notifyCount, 3);
      });

      test('should pass altitude and accuracy to service', () async {
        notifier.setMock(
          latitude: 10,
          longitude: 20,
          altitude: 100.0,
          accuracy: 3.0,
        );

        final loc = await service.getCurrentLocation();
        expect(loc.altitude, 100.0);
        expect(loc.accuracy, 3.0);
      });
    });

    group('clearMock', () {
      test('should transition from active to idle', () {
        notifier.setMock(latitude: 10, longitude: 20);
        expect(notifier.state, MockLocationState.active);

        notifier.clearMock();

        expect(notifier.state, MockLocationState.idle);
        expect(notifier.isMocking, false);
      });

      test('should clear mock location', () {
        notifier.setMock(latitude: 10, longitude: 20);
        notifier.clearMock();

        expect(notifier.mockLocation, isNull);
      });

      test('should clear underlying service location', () {
        notifier.setMock(latitude: 10, longitude: 20);
        notifier.clearMock();

        expect(service.currentLocation, isNull);
      });

      test('should notify listeners', () {
        notifier.setMock(latitude: 10, longitude: 20);

        int notifyCount = 0;
        notifier.addListener(() => notifyCount++);

        notifier.clearMock();

        expect(notifyCount, 1);
      });

      test('should be safe to call when already idle', () {
        // Should not throw
        notifier.clearMock();

        expect(notifier.state, MockLocationState.idle);
        expect(notifier.mockLocation, isNull);
      });

      test('should stop simulation if running', () {
        final waypoints = [
          LocationModel(
              latitude: 0, longitude: 0, timestamp: DateTime.now()),
          LocationModel(
              latitude: 1, longitude: 1, timestamp: DateTime.now()),
        ];
        notifier.startSimulation(waypoints);
        expect(notifier.state, MockLocationState.simulating);

        notifier.clearMock();

        expect(notifier.state, MockLocationState.idle);
        expect(service.isSimulatingRoute, false);
      });
    });

    group('startSimulation', () {
      test('should transition to simulating state', () {
        final waypoints = [
          LocationModel(
              latitude: 0, longitude: 0, timestamp: DateTime.now()),
          LocationModel(
              latitude: 1, longitude: 1, timestamp: DateTime.now()),
        ];

        notifier.startSimulation(waypoints);

        expect(notifier.state, MockLocationState.simulating);
        expect(notifier.isMocking, true);
        expect(service.isSimulatingRoute, true);
      });

      test('should notify listeners', () {
        int notifyCount = 0;
        notifier.addListener(() => notifyCount++);

        final waypoints = [
          LocationModel(
              latitude: 0, longitude: 0, timestamp: DateTime.now()),
          LocationModel(
              latitude: 1, longitude: 1, timestamp: DateTime.now()),
        ];
        notifier.startSimulation(waypoints);

        expect(notifyCount, 1);
      });

      test('should not start with fewer than 2 waypoints', () {
        final waypoints = [
          LocationModel(
              latitude: 0, longitude: 0, timestamp: DateTime.now()),
        ];
        notifier.startSimulation(waypoints);

        expect(notifier.state, MockLocationState.idle);
        expect(service.isSimulatingRoute, false);
      });
    });

    group('stopSimulation', () {
      test('should transition from simulating to active', () {
        final waypoints = [
          LocationModel(
              latitude: 0, longitude: 0, timestamp: DateTime.now()),
          LocationModel(
              latitude: 1, longitude: 1, timestamp: DateTime.now()),
        ];
        notifier.startSimulation(waypoints);

        notifier.stopSimulation();

        expect(notifier.state, MockLocationState.active);
        expect(service.isSimulatingRoute, false);
      });

      test('should notify listeners', () {
        final waypoints = [
          LocationModel(
              latitude: 0, longitude: 0, timestamp: DateTime.now()),
          LocationModel(
              latitude: 1, longitude: 1, timestamp: DateTime.now()),
        ];
        notifier.startSimulation(waypoints);

        int notifyCount = 0;
        notifier.addListener(() => notifyCount++);

        notifier.stopSimulation();

        expect(notifyCount, 1);
      });

      test('should be safe to call when not simulating', () {
        notifier.stopSimulation();
        expect(notifier.state, MockLocationState.idle);
      });
    });

    group('state transition sequence', () {
      test('idle -> active -> simulating -> active -> idle', () {
        final states = <MockLocationState>[];
        notifier.addListener(() => states.add(notifier.state));

        // idle -> active
        notifier.setMock(latitude: 10, longitude: 20);
        expect(states.last, MockLocationState.active);

        // active -> simulating
        final waypoints = [
          LocationModel(
              latitude: 0, longitude: 0, timestamp: DateTime.now()),
          LocationModel(
              latitude: 1, longitude: 1, timestamp: DateTime.now()),
        ];
        notifier.startSimulation(waypoints);
        expect(states.last, MockLocationState.simulating);

        // simulating -> active
        notifier.stopSimulation();
        expect(states.last, MockLocationState.active);

        // active -> idle
        notifier.clearMock();
        expect(states.last, MockLocationState.idle);

        expect(states, [
          MockLocationState.active,
          MockLocationState.simulating,
          MockLocationState.active,
          MockLocationState.idle,
        ]);
      });
    });
  });
}
