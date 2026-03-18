import 'package:flutter_test/flutter_test.dart';
import 'package:location_app/models/mock_preset.dart';

void main() {
  group('MockPreset', () {
    const preset = MockPreset(
      id: 'test_1',
      name: 'Test Location',
      latitude: 40.7128,
      longitude: -74.0060,
      description: 'A test location',
    );

    test('should create with required parameters', () {
      const p = MockPreset(
        id: 'id',
        name: 'name',
        latitude: 0,
        longitude: 0,
      );
      expect(p.description, '');
    });

    test('should support equality', () {
      const preset2 = MockPreset(
        id: 'test_1',
        name: 'Test Location',
        latitude: 40.7128,
        longitude: -74.0060,
        description: 'A test location',
      );
      expect(preset, equals(preset2));
    });

    test('copyWith should return new instance', () {
      final updated = preset.copyWith(name: 'Updated');
      expect(updated.name, 'Updated');
      expect(updated.id, 'test_1'); // unchanged
    });

    test('toJson/fromJson roundtrip', () {
      final json = preset.toJson();
      final deserialized = MockPreset.fromJson(json);
      expect(deserialized, equals(preset));
    });

    test('defaults should contain preset locations', () {
      expect(MockPreset.defaults.length, greaterThanOrEqualTo(3));
      expect(
        MockPreset.defaults.any((p) => p.name == 'ATS Bouquet'),
        isTrue,
      );
      expect(
        MockPreset.defaults.any((p) => p.name == 'New York'),
        isTrue,
      );
      expect(
        MockPreset.defaults.any((p) => p.name == 'Tokyo'),
        isTrue,
      );
    });
  });
}
