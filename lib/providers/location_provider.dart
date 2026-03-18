import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/location_model.dart';
import '../services/location_service.dart';
import '../services/location_service_factory.dart';
import '../services/mock_location_service.dart';

class LocationProvider extends ChangeNotifier {
  LocationService _service;
  LocationModel? _currentLocation;
  bool _isMockMode;
  StreamSubscription<LocationModel>? _subscription;
  String? _error;

  LocationProvider({bool useMock = false})
      : _isMockMode = useMock,
        _service = LocationServiceFactory.create(useMock: useMock);

  LocationModel? get currentLocation => _currentLocation;
  bool get isMockMode => _isMockMode;
  String? get error => _error;

  MockLocationService? get mockService => _service is MockLocationService
      ? _service as MockLocationService
      : null;

  Future<void> toggleMockMode() async {
    await _subscription?.cancel();
    _subscription = null;
    _service.dispose();

    _isMockMode = !_isMockMode;
    _service = LocationServiceFactory.create(useMock: _isMockMode);
    _currentLocation = null;
    _error = null;
    notifyListeners();
  }

  Future<void> startListening() async {
    // Cancel existing subscription to prevent leaks
    await _subscription?.cancel();
    _subscription = null;

    _error = null;
    try {
      final hasPermission = await _service.requestPermission();
      if (!hasPermission) {
        _error = 'Location permission denied';
        notifyListeners();
        return;
      }

      final enabled = await _service.isLocationEnabled();
      if (!enabled) {
        _error = 'Location services disabled';
        notifyListeners();
        return;
      }

      _subscription = _service.getLocationStream().listen(
        (location) {
          _currentLocation = location;
          _error = null;
          notifyListeners();
        },
        onError: (Object e) {
          _error = 'Location error occurred';
          notifyListeners();
        },
      );
    } catch (e) {
      _error = 'Failed to start location tracking';
      notifyListeners();
    }
  }

  Future<void> fetchCurrentLocation() async {
    _error = null;
    try {
      _currentLocation = await _service.getCurrentLocation();
      notifyListeners();
    } catch (e) {
      _error = 'Unable to get current location';
      notifyListeners();
    }
  }

  Future<void> stopListening() async {
    await _subscription?.cancel();
    _subscription = null;
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _service.dispose();
    super.dispose();
  }
}
