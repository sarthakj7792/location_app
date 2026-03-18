import 'package:flutter/foundation.dart';

import '../models/location_model.dart';
import '../services/mock_location_service.dart';

enum MockLocationState { idle, active, simulating }

class MockLocationNotifier extends ChangeNotifier {
  final MockLocationService _service;
  MockLocationState _state = MockLocationState.idle;
  LocationModel? _mockLocation;

  MockLocationNotifier(this._service);

  MockLocationState get state => _state;
  LocationModel? get mockLocation => _mockLocation;
  bool get isMocking => _state != MockLocationState.idle;
  MockLocationService get service => _service;

  void setMock({
    required double latitude,
    required double longitude,
    double altitude = 0.0,
    double accuracy = 5.0,
  }) {
    _service.setMockLocation(
      latitude: latitude,
      longitude: longitude,
      altitude: altitude,
      accuracy: accuracy,
    );
    _mockLocation = _service.currentLocation;
    _state = MockLocationState.active;
    notifyListeners();
  }

  void clearMock() {
    _service.clearMockLocation();
    _mockLocation = null;
    _state = MockLocationState.idle;
    notifyListeners();
  }

  void startSimulation(List<LocationModel> waypoints, {double speed = 1.4}) {
    _service.setRouteWaypoints(waypoints);
    _service.setSpeed(speed);
    _service.startRouteSimulation();

    if (!_service.isSimulatingRoute) {
      // Didn't start (e.g., fewer than 2 waypoints)
      return;
    }

    _mockLocation = _service.currentLocation;
    _state = MockLocationState.simulating;
    notifyListeners();
  }

  void stopSimulation() {
    _service.stopRouteSimulation();
    if (_state == MockLocationState.simulating) {
      _mockLocation = _service.currentLocation;
      _state = MockLocationState.active;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _service.dispose();
    super.dispose();
  }
}
