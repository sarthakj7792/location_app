import 'package:flutter_test/flutter_test.dart';
import 'package:location_app/providers/location_provider.dart';
import 'package:location_app/services/mock_location_service.dart';

void main() {
  group('LocationProvider', () {
    late LocationProvider provider;

    setUp(() {
      provider = LocationProvider(useMock: true);
    });

    tearDown(() {
      provider.dispose();
    });

    test('should start in non-mock mode by default', () {
      final defaultProvider = LocationProvider();
      expect(defaultProvider.isMockMode, false);
      expect(defaultProvider.mockService, isNull);
      defaultProvider.dispose();
    });

    test('should start in mock mode when specified', () {
      expect(provider.isMockMode, true);
      expect(provider.mockService, isNotNull);
      expect(provider.mockService, isA<MockLocationService>());
    });

    test('should have null location initially', () {
      expect(provider.currentLocation, isNull);
      expect(provider.error, isNull);
    });

    test('toggleMockMode should switch between real and mock', () async {
      expect(provider.isMockMode, true);
      await provider.toggleMockMode();
      expect(provider.isMockMode, false);
      expect(provider.mockService, isNull);
      await provider.toggleMockMode();
      expect(provider.isMockMode, true);
      expect(provider.mockService, isNotNull);
    });

    test('toggleMockMode should clear current location', () async {
      provider.mockService!.setMockLocation(latitude: 10, longitude: 20);
      await provider.fetchCurrentLocation();
      expect(provider.currentLocation, isNotNull);

      await provider.toggleMockMode();
      expect(provider.currentLocation, isNull);
    });

    test('fetchCurrentLocation should update current location in mock mode',
        () async {
      provider.mockService!.setMockLocation(
        latitude: 40.7128,
        longitude: -74.0060,
      );

      await provider.fetchCurrentLocation();

      expect(provider.currentLocation, isNotNull);
      expect(provider.currentLocation!.latitude, 40.7128);
      expect(provider.currentLocation!.longitude, -74.0060);
      expect(provider.currentLocation!.isMocked, true);
    });

    test('fetchCurrentLocation should set error when no mock set', () async {
      await provider.fetchCurrentLocation();
      expect(provider.error, isNotNull);
    });

    test('startListening should receive stream updates', () async {
      provider.mockService!.setMockLocation(latitude: 1, longitude: 2);
      await provider.startListening();

      // Emit a new location
      provider.mockService!.setMockLocation(latitude: 3, longitude: 4);

      // Give stream time to propagate
      await Future<void>.delayed(const Duration(milliseconds: 100));

      expect(provider.currentLocation, isNotNull);
      expect(provider.currentLocation!.latitude, 3.0);
      expect(provider.currentLocation!.longitude, 4.0);
    });

    test('stopListening should stop receiving updates', () async {
      await provider.startListening();
      provider.mockService!.setMockLocation(latitude: 1, longitude: 2);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      final locationBeforeStop = provider.currentLocation;

      await provider.stopListening();

      provider.mockService!.setMockLocation(latitude: 99, longitude: 99);
      await Future<void>.delayed(const Duration(milliseconds: 100));

      // After stop, location should not have updated to the new coordinates
      expect(provider.currentLocation?.latitude, isNot(99.0));
      expect(provider.currentLocation, equals(locationBeforeStop));
    });

    test('notifies listeners on location change', () async {
      int notifyCount = 0;
      provider.addListener(() => notifyCount++);

      provider.mockService!.setMockLocation(latitude: 10, longitude: 20);
      await provider.fetchCurrentLocation();

      expect(notifyCount, greaterThan(0));
    });

    test('notifies listeners for every rapid stream update', () async {
      int notifyCount = 0;
      provider.addListener(() => notifyCount++);

      await provider.startListening();

      // Rapidly emit 5 locations
      for (int i = 0; i < 5; i++) {
        provider.mockService!.setMockLocation(
          latitude: i.toDouble(),
          longitude: i.toDouble(),
        );
      }

      await Future<void>.delayed(const Duration(milliseconds: 200));

      // Each stream event should trigger notifyListeners
      expect(notifyCount, greaterThanOrEqualTo(5));
      expect(provider.currentLocation!.latitude, 4.0);
    });

    test('updates location reactively when mock coords change', () async {
      await provider.startListening();

      provider.mockService!.setMockLocation(latitude: 10, longitude: 20);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(provider.currentLocation!.latitude, 10.0);

      provider.mockService!.setMockLocation(latitude: 30, longitude: 40);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(provider.currentLocation!.latitude, 30.0);

      provider.mockService!.setMockLocation(latitude: 50, longitude: 60);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(provider.currentLocation!.latitude, 50.0);
      expect(provider.currentLocation!.isMocked, true);
    });
  });
}
