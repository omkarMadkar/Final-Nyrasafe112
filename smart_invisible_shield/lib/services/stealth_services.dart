/// Distress Code Service
/// Monitors text input for a secret phrase to silently trigger SOS.
/// The user types the phrase in a search bar and SOS is triggered
/// without any visual indication to potential attackers.
class DistressCodeService {
  String _distressCode = 'help me now';
  
  Function()? onDistressCodeDetected;

  String get distressCode => _distressCode;

  /// Update the distress code
  void setDistressCode(String code) {
    _distressCode = code.toLowerCase().trim();
  }

  /// Check if input text contains the distress code
  bool checkInput(String input) {
    if (input.toLowerCase().trim().contains(_distressCode)) {
      onDistressCodeDetected?.call();
      return true;
    }
    return false;
  }
}

/// Fake Call Service
/// Triggers a simulated incoming call with delay and vibration
class FakeCallService {
  Function()? onFakeCallTriggered;

  /// Schedule a fake call after the specified delay
  Future<void> scheduleFakeCall({
    Duration delay = const Duration(seconds: 5),
    String callerName = 'Mom',
  }) async {
    await Future.delayed(delay);
    onFakeCallTriggered?.call();
  }

  /// Trigger immediate fake call
  void triggerImmediateFakeCall() {
    onFakeCallTriggered?.call();
  }
}

/// Bluetooth Mesh Service (Dead Zone Protocol)
/// When internet is lost, broadcast SOS via Bluetooth Low Energy
/// to nearby SafeCircle users who can relay the alert.
class BluetoothMeshService {
  bool _isBroadcasting = false;
  bool _isScanning = false;
  
  Function(String deviceId, String message)? onSOSRelayReceived;
  Function(String status)? onStatusUpdate;

  bool get isBroadcasting => _isBroadcasting;
  bool get isScanning => _isScanning;

  /// Start broadcasting SOS beacon
  Future<void> startBroadcast({
    required String userId,
    required double latitude,
    required double longitude,
  }) async {
    _isBroadcasting = true;
    // In production:
    // 1. Use flutter_blue_plus to start BLE advertising
    // 2. Encode SOS payload: userId, lat, lng, timestamp
    // 3. Use characteristic UUID specific to SafeCircle app
    onStatusUpdate?.call('BLE SOS beacon broadcasting');
  }

  /// Start scanning for nearby SOS beacons
  Future<void> startScanning() async {
    _isScanning = true;
    // In production:
    // 1. Use flutter_blue_plus to scan for SafeCircle service UUID
    // 2. Decode SOS payload from discovered devices
    // 3. Relay to backend if internet available
    onStatusUpdate?.call('Scanning for nearby SOS beacons');
  }

  void stopBroadcast() {
    _isBroadcasting = false;
  }

  void stopScanning() {
    _isScanning = false;
  }

  void dispose() {
    stopBroadcast();
    stopScanning();
  }
}
