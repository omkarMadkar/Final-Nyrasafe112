class UserModel {
  final String uid;
  final String name;
  final String phone;
  final String email;
  final String? photoUrl;
  final DateTime createdAt;
  final UserSettings settings;
  final List<TrustedContact> trustedContacts;

  UserModel({
    required this.uid,
    required this.name,
    required this.phone,
    required this.email,
    this.photoUrl,
    required this.createdAt,
    required this.settings,
    this.trustedContacts = const [],
  });
}

class UserSettings {
  final String distressCode;
  final bool darkMode;
  final bool locationSharing;
  final bool backgroundMonitoring;
  final bool shakeDetection;
  final bool voiceDetection;

  UserSettings({
    this.distressCode = 'help me now',
    this.darkMode = false,
    this.locationSharing = true,
    this.backgroundMonitoring = true,
    this.shakeDetection = true,
    this.voiceDetection = true,
  });
}

class TrustedContact {
  final String id;
  final String name;
  final String phone;
  final bool verified;
  final String? photoUrl;
  final String relationship;

  TrustedContact({
    required this.id,
    required this.name,
    required this.phone,
    this.verified = false,
    this.photoUrl,
    this.relationship = 'Friend',
  });
}
