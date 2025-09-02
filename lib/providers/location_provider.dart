import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:permission_handler/permission_handler.dart';

class LocationProvider with ChangeNotifier {
  Position? _currentPosition;
  String? _currentAddress;
  bool _isLoading = false;
  String? _error;
  bool _hasLocationPermission = false;
  bool _isLocationServiceEnabled = false;

  Position? get currentPosition => _currentPosition;
  String? get currentAddress => _currentAddress;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasLocationPermission => _hasLocationPermission;
  bool get isLocationServiceEnabled => _isLocationServiceEnabled;

  LocationProvider() {
    _initializeLocation();
  }

  Future<void> _initializeLocation() async {
    await checkLocationPermission();
    await checkLocationService();
    if (_hasLocationPermission && _isLocationServiceEnabled) {
      await getCurrentLocation();
    }
  }

  Future<void> checkLocationPermission() async {
    try {
      final status = await Permission.location.status;
      _hasLocationPermission = status.isGranted;

      if (status.isDenied) {
        final result = await Permission.location.request();
        _hasLocationPermission = result.isGranted;
      }

      notifyListeners();
    } catch (e) {
      _error = 'Error checking location permission: $e';
      notifyListeners();
    }
  }

  Future<void> checkLocationService() async {
    try {
      _isLocationServiceEnabled = await Geolocator.isLocationServiceEnabled();
      notifyListeners();
    } catch (e) {
      _error = 'Error checking location service: $e';
      notifyListeners();
    }
  }

  Future<void> getCurrentLocation() async {
    if (!_hasLocationPermission) {
      await checkLocationPermission();
      if (!_hasLocationPermission) {
        _error = 'Location permission not granted';
        notifyListeners();
        return;
      }
    }

    if (!_isLocationServiceEnabled) {
      await checkLocationService();
      if (!_isLocationServiceEnabled) {
        _error = 'Location service is disabled';
        notifyListeners();
        return;
      }
    }

    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );

      _currentPosition = position;
      await _getAddressFromCoordinates(position.latitude, position.longitude);
    } catch (e) {
      _error = 'Error getting current location: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _getAddressFromCoordinates(
      double latitude, double longitude) async {
    try {
      final placemarks = await placemarkFromCoordinates(latitude, longitude);
      if (placemarks.isNotEmpty) {
        final placemark = placemarks.first;
        _currentAddress = [
          placemark.locality,
          placemark.administrativeArea,
          placemark.country,
        ].where((element) => element != null && element.isNotEmpty).join(', ');
      }
    } catch (e) {
      // Address lookup failed, but we still have coordinates
      _currentAddress = 'Unknown location';
    }
  }

  Future<void> requestLocationPermission() async {
    try {
      final result = await Permission.location.request();
      _hasLocationPermission = result.isGranted;

      if (_hasLocationPermission) {
        await getCurrentLocation();
      } else {
        _error = 'Location permission denied';
      }

      notifyListeners();
    } catch (e) {
      _error = 'Error requesting location permission: $e';
      notifyListeners();
    }
  }

  Future<void> openLocationSettings() async {
    try {
      await openAppSettings();
    } catch (e) {
      _error = 'Error opening app settings: $e';
      notifyListeners();
    }
  }

  Future<void> openLocationServiceSettings() async {
    try {
      await Geolocator.openLocationSettings();
    } catch (e) {
      _error = 'Error opening location settings: $e';
      notifyListeners();
    }
  }

  double? getDistanceTo(double targetLatitude, double targetLongitude) {
    if (_currentPosition == null) return null;

    return Geolocator.distanceBetween(
      _currentPosition!.latitude,
      _currentPosition!.longitude,
      targetLatitude,
      targetLongitude,
    );
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    super.dispose();
  }
}
