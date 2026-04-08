import 'dart:async';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

/// Location Service
/// Handles GPS tracking, 24h location history, ETA monitoring,
/// and isolation detection.
class LocationService {
  static final LocationService _instance = LocationService._internal();
  factory LocationService() => _instance;
  LocationService._internal();

  bool _isTracking = false;
  double _currentLat = 0.0;
  double _currentLng = 0.0;
  String _currentAddress = 'Locating...';
  
  final List<LocationEntry> _locationHistory = [];
  Timer? _headingHomeTimer;
  DateTime? _etaDeadline;
  
  // Suppress unused warning since we just use it implicitly right now
  DateTime? get etaDeadline => _etaDeadline;
  StreamSubscription<Position>? _positionStream;

  Function(double lat, double lng)? onLocationUpdate;
  Function(String address)? onAddressUpdate;
  Function()? onEtaMissed;

  bool get isTracking => _isTracking;
  double get currentLat => _currentLat;
  double get currentLng => _currentLng;
  String get currentAddress => _currentAddress;
  List<LocationEntry> get history => List.unmodifiable(_locationHistory);

  /// Init and check permissions
  Future<void> initLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return;
    }
    
    if (permission == LocationPermission.deniedForever) return;

    Position pos = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
    _updatePositionAndAddress(pos);
  }

  /// Start location tracking
  Future<void> startTracking() async {
    if (_isTracking) return;
    _isTracking = true;
    
    LocationSettings locationSettings = const LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 10,
    );

    _positionStream = Geolocator.getPositionStream(locationSettings: locationSettings).listen((Position position) {
      _updatePositionAndAddress(position);
      _addHistoryEntry();
    });
  }

  Future<void> _updatePositionAndAddress(Position pos) async {
    _currentLat = pos.latitude;
    _currentLng = pos.longitude;
    onLocationUpdate?.call(_currentLat, _currentLng);
    
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(pos.latitude, pos.longitude);
      if (placemarks.isNotEmpty) {
        Placemark place = placemarks.first;
        _currentAddress = "${place.subLocality}, ${place.locality} (Lat: ${_currentLat.toStringAsFixed(4)}, Lng: ${_currentLng.toStringAsFixed(4)})";
        if (_currentAddress.startsWith(', ')) {
            _currentAddress = "${place.locality} (Lat: ${_currentLat.toStringAsFixed(4)}, Lng: ${_currentLng.toStringAsFixed(4)})";
        }
        onAddressUpdate?.call(_currentAddress);
      }
    } catch (e) {
      _currentAddress = "Lat: ${_currentLat.toStringAsFixed(4)}, Lng: ${_currentLng.toStringAsFixed(4)}";
      onAddressUpdate?.call(_currentAddress);
    }
  }

  /// Stop location tracking
  void stopTracking() {
    _isTracking = false;
    _headingHomeTimer?.cancel();
    _positionStream?.cancel();
  }

  /// Store current location in 24h history
  void _addHistoryEntry() {
    _locationHistory.add(LocationEntry(
      latitude: _currentLat,
      longitude: _currentLng,
      address: _currentAddress,
      timestamp: DateTime.now(),
    ));

    // Prune entries older than 24h
    final cutoff = DateTime.now().subtract(const Duration(hours: 24));
    _locationHistory.removeWhere((e) => e.timestamp.isBefore(cutoff));
  }

  /// Start "Heading Home" auto-monitoring
  /// If user doesn't check in before ETA, trigger SOS
  void startHeadingHome({
    required String destination,
    required Duration eta,
  }) {
    _etaDeadline = DateTime.now().add(eta);
    _headingHomeTimer = Timer(eta, () {
      onEtaMissed?.call();
    });
  }

  /// Cancel heading home monitoring
  void cancelHeadingHome() {
    _headingHomeTimer?.cancel();
    _etaDeadline = null;
  }

  /// User check-in (resets ETA timer)
  void checkIn() {
    cancelHeadingHome();
  }

  /// Calculate nearby user count (for isolation scoring)
  int getNearbyUserCount() {
    // In production: query Firestore for users in a geo-radius
    return 12; // Demo value
  }

  void dispose() {
    stopTracking();
  }
}

class LocationEntry {
  final double latitude;
  final double longitude;
  final String address;
  final DateTime timestamp;

  LocationEntry({
    required this.latitude,
    required this.longitude,
    required this.address,
    required this.timestamp,
  });
}
