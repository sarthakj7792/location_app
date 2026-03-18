import 'location_service.dart';
import 'mock_location_service.dart';
import 'real_location_service.dart';

class LocationServiceFactory {
  static LocationService create({required bool useMock}) {
    return useMock ? MockLocationService() : RealLocationService();
  }
}
