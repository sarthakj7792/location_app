import '../models/location_model.dart';

abstract class LocationService {
  Future<LocationModel> getCurrentLocation();
  Stream<LocationModel> getLocationStream();
  Future<bool> isLocationEnabled();
  Future<bool> requestPermission();
  void dispose();
}
