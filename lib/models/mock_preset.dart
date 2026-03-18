import 'package:equatable/equatable.dart';

class MockPreset extends Equatable {
  final String id;
  final String name;
  final double latitude;
  final double longitude;
  final String description;

  const MockPreset({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    this.description = '',
  });

  MockPreset copyWith({
    String? id,
    String? name,
    double? latitude,
    double? longitude,
    String? description,
  }) {
    return MockPreset(
      id: id ?? this.id,
      name: name ?? this.name,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      description: description ?? this.description,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'latitude': latitude,
      'longitude': longitude,
      'description': description,
    };
  }

  factory MockPreset.fromJson(Map<String, dynamic> json) {
    return MockPreset(
      id: json['id'] as String,
      name: json['name'] as String,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      description: json['description'] as String? ?? '',
    );
  }

  static const List<MockPreset> defaults = [
    MockPreset(
      id: 'ats_bouquet',
      name: 'ATS Bouquet',
      latitude: 28.5101855,
      longitude: 77.3806378,
      description: 'Sector 132, Noida',
    ),
    MockPreset(
      id: 'new_york',
      name: 'New York',
      latitude: 40.7128,
      longitude: -74.0060,
      description: 'Times Square, NYC',
    ),
    MockPreset(
      id: 'london',
      name: 'London',
      latitude: 51.5074,
      longitude: -0.1278,
      description: 'Big Ben, London',
    ),
    MockPreset(
      id: 'tokyo',
      name: 'Tokyo',
      latitude: 35.6762,
      longitude: 139.6503,
      description: 'Shibuya, Tokyo',
    ),
    MockPreset(
      id: 'sydney',
      name: 'Sydney',
      latitude: -33.8688,
      longitude: 151.2093,
      description: 'Opera House, Sydney',
    ),
  ];

  @override
  List<Object?> get props => [id, name, latitude, longitude, description];
}
