import 'package:flutter_test/flutter_test.dart';
import 'package:location_app/models/location_model.dart';

void main() {
  group('LocationModel', () {
    final timestamp = DateTime(2026, 3, 19, 12, 0, 0);
    final location = LocationModel(
      latitude: 40.7128,
      longitude: -74.0060,
      altitude: 10.0,
      accuracy: 5.0,
      timestamp: timestamp,
      isMocked: false,
    );

    test('should create with required parameters', () {
      final loc = LocationModel(
        latitude: 0.0,
        longitude: 0.0,
        timestamp: timestamp,
      );
      expect(loc.latitude, 0.0);
      expect(loc.longitude, 0.0);
      expect(loc.altitude, 0.0);
      expect(loc.accuracy, 0.0);
      expect(loc.isMocked, false);
    });

    test('should support equality via Equatable', () {
      final location2 = LocationModel(
        latitude: 40.7128,
        longitude: -74.0060,
        altitude: 10.0,
        accuracy: 5.0,
        timestamp: timestamp,
        isMocked: false,
      );
      expect(location, equals(location2));
    });

    test('should detect inequality when fields differ', () {
      final different = location.copyWith(latitude: 35.0);
      expect(location, isNot(equals(different)));
    });

    test('copyWith should return new instance with updated fields', () {
      final updated = location.copyWith(
        latitude: 35.6762,
        isMocked: true,
      );
      expect(updated.latitude, 35.6762);
      expect(updated.longitude, -74.0060); // unchanged
      expect(updated.isMocked, true);
      expect(updated.timestamp, timestamp); // unchanged
    });

    test('toJson should serialize all fields', () {
      final json = location.toJson();
      expect(json['latitude'], 40.7128);
      expect(json['longitude'], -74.0060);
      expect(json['altitude'], 10.0);
      expect(json['accuracy'], 5.0);
      expect(json['isMocked'], false);
      expect(json['timestamp'], timestamp.toIso8601String());
    });

    test('fromJson should deserialize all fields', () {
      final json = location.toJson();
      final deserialized = LocationModel.fromJson(json);
      expect(deserialized, equals(location));
    });

    test('fromJson should handle missing optional fields', () {
      final json = {
        'latitude': 10.0,
        'longitude': 20.0,
        'timestamp': timestamp.toIso8601String(),
      };
      final loc = LocationModel.fromJson(json);
      expect(loc.altitude, 0.0);
      expect(loc.accuracy, 0.0);
      expect(loc.isMocked, false);
    });

    test('fromJson should handle integer values', () {
      final json = {
        'latitude': 10,
        'longitude': 20,
        'timestamp': timestamp.toIso8601String(),
      };
      final loc = LocationModel.fromJson(json);
      expect(loc.latitude, 10.0);
      expect(loc.longitude, 20.0);
    });
  });
}
