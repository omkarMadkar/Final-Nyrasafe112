import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'models/app_models.dart';
import 'models/user_model.dart';

class DemoData {
  // This acts as our global session state holding the logged in user
  static UserModel? _loggedInUser;

  static List<TrustedContact> trustedContacts = [
    TrustedContact(
      id: 'tc_001',
      name: 'Omkar Madkar',
      phone: '+91 9096699656',
      verified: true,
      relationship: 'Emergency Contact',
    ),
  ];

  // Global setter and getter
  static set currentUser(UserModel? user) => _loggedInUser = user;

  static UserModel get currentUser =>
      _loggedInUser ??
      UserModel(
        uid: 'user_001',
        name: 'RIya Sharma',
        phone: '+880 1234567890',
        email: 'riya_sharma@gmail.com',
        createdAt: DateTime.now(),
        settings: UserSettings(),
        trustedContacts: trustedContacts,
      );

  static List<AlertModel> get alerts => [
    AlertModel(
      id: 'alert_001',
      title: 'Harassment Reported',
      description:
          'Multiple women reported verbal harassment near the tea stall. Group of 3-4 men making inappropriate comments. Avoid this area if possible.',
      severity: AlertSeverity.critical,
      type: AlertType.harassment,
      location: 'Mirpur Road, near City College',
      locationDetail: 'Mirpur • Dhaka',
      latitude: 23.7535,
      longitude: 90.3866,
      distanceKm: 0.3,
      timestamp: DateTime.now().subtract(const Duration(minutes: 12)),
      reportedBy: 'Fatima K.',
      isVerified: true,
      isActive: true,
      womenAffected: 8,
      views: 156,
      comments: 12,
      upvotes: 34,
    ),
    AlertModel(
      id: 'alert_002',
      title: 'Suspicious Activity',
      description:
          'A man has been following women near the bus stop for the past hour. He appears to be between 25-30 years old, wearing a dark jacket.',
      severity: AlertSeverity.high,
      type: AlertType.suspicious,
      location: 'Banani Bus Stop',
      locationDetail: 'Banani • Dhaka',
      latitude: 23.7938,
      longitude: 90.4010,
      distanceKm: 0.8,
      timestamp: DateTime.now().subtract(const Duration(minutes: 25)),
      reportedBy: 'Nusrat R.',
      isVerified: true,
      isActive: true,
      womenAffected: 3,
      views: 89,
      comments: 7,
      upvotes: 18,
    ),
    AlertModel(
      id: 'alert_003',
      title: 'Road Construction',
      description:
          'Major road construction blocking the usual pedestrian pathway. Use alternate routes via Mirpur Road.',
      severity: AlertSeverity.medium,
      type: AlertType.construction,
      location: 'Dhanmondi 27',
      locationDetail: 'Dhanmondi • Dhaka',
      latitude: 23.7465,
      longitude: 90.3780,
      distanceKm: 0.5,
      timestamp: DateTime.now().subtract(const Duration(hours: 2)),
      reportedBy: 'City Alert',
      isVerified: true,
      isActive: true,
      womenAffected: 0,
      views: 234,
      comments: 15,
      upvotes: 45,
    ),
    AlertModel(
      id: 'alert_004',
      title: 'Poor Street Lighting',
      description:
          'Multiple streetlights not working on this stretch. Very dark after 7 PM. Avoid walking alone.',
      severity: AlertSeverity.medium,
      type: AlertType.lighting,
      location: 'Gulshan Avenue',
      locationDetail: 'Gulshan • Dhaka',
      latitude: 23.7932,
      longitude: 90.4147,
      distanceKm: 1.2,
      timestamp: DateTime.now().subtract(const Duration(hours: 5)),
      reportedBy: 'Meera S.',
      isVerified: false,
      isActive: true,
      womenAffected: 12,
      views: 167,
      comments: 23,
      upvotes: 56,
    ),
    AlertModel(
      id: 'alert_005',
      title: 'Phone Snatching Reported',
      description:
          'Two incidents of phone snatching reported near the market area. Perpetrators on a motorcycle.',
      severity: AlertSeverity.high,
      type: AlertType.theft,
      location: 'New Market Area',
      locationDetail: 'Dhanmondi • Dhaka',
      latitude: 23.7333,
      longitude: 90.3854,
      distanceKm: 1.5,
      timestamp: DateTime.now().subtract(const Duration(hours: 1)),
      reportedBy: 'Police Alert',
      isVerified: true,
      isActive: true,
      womenAffected: 2,
      views: 312,
      comments: 28,
      upvotes: 78,
    ),
    AlertModel(
      id: 'alert_006',
      title: 'Eve Teasing Near School',
      description:
          'Group of boys harassing school girls near the main gate. Reported to local authorities.',
      severity: AlertSeverity.critical,
      type: AlertType.harassment,
      location: 'Uttara Sector 7',
      locationDetail: 'Uttara • Dhaka',
      latitude: 23.8759,
      longitude: 90.3795,
      distanceKm: 5.2,
      timestamp: DateTime.now().subtract(const Duration(hours: 3)),
      reportedBy: 'Ayesha T.',
      isVerified: true,
      isActive: true,
      womenAffected: 5,
      views: 445,
      comments: 34,
      upvotes: 92,
    ),
    AlertModel(
      id: 'alert_007',
      title: 'Stray Dogs Aggressive',
      description:
          'Pack of stray dogs being aggressive near the park entrance. Avoid after dark.',
      severity: AlertSeverity.low,
      type: AlertType.other,
      location: 'Ramna Park',
      locationDetail: 'Ramna • Dhaka',
      latitude: 23.7371,
      longitude: 90.3985,
      distanceKm: 2.1,
      timestamp: DateTime.now().subtract(const Duration(hours: 8)),
      reportedBy: 'Park Security',
      isVerified: true,
      isActive: false,
      womenAffected: 0,
      views: 88,
      comments: 5,
      upvotes: 12,
    ),
    AlertModel(
      id: 'alert_008',
      title: 'Drunk Individuals',
      description:
          'Group of intoxicated men causing disturbance near the restaurant area.',
      severity: AlertSeverity.high,
      type: AlertType.suspicious,
      location: 'Gulshan 2 Circle',
      locationDetail: 'Gulshan • Dhaka',
      latitude: 23.7950,
      longitude: 90.4142,
      distanceKm: 1.8,
      timestamp: DateTime.now().subtract(const Duration(minutes: 45)),
      reportedBy: 'Zara M.',
      isVerified: false,
      isActive: true,
      womenAffected: 0,
      views: 67,
      comments: 4,
      upvotes: 15,
    ),
  ];

  static Set<String> likedUpdateIds = {};
  
  static final ValueNotifier<int> updatesNotifier = ValueNotifier(0);
  static final ValueNotifier<int> evidenceNotifier = ValueNotifier(0);
  static final ValueNotifier<int> contactsNotifier = ValueNotifier(0);

  static Future<void> loadUpdates() async {
    final prefs = await SharedPreferences.getInstance();
    final String? updatesJson = prefs.getString('community_updates');
    if (updatesJson != null) {
      try {
        final List<dynamic> decodedList = jsonDecode(updatesJson);
        communityUpdates = decodedList.map((item) => CommunityUpdate.fromJson(item)).toList();
      } catch (e) {
        // Fallback to default if decoding fails
      }
    }
    final List<String>? liked = prefs.getStringList('liked_updates');
    if (liked != null) {
      likedUpdateIds = liked.toSet();
    }
  }

  static Future<void> saveUpdates() async {
    final prefs = await SharedPreferences.getInstance();
    final String encodedList = jsonEncode(communityUpdates.map((u) => u.toJson()).toList());
    await prefs.setString('community_updates', encodedList);
    await prefs.setStringList('liked_updates', likedUpdateIds.toList());
    updatesNotifier.value++; // Notify listeners
  }

  static Future<void> loadEvidence() async {
    final prefs = await SharedPreferences.getInstance();
    final String? evidenceJson = prefs.getString('vault_evidence');
    if (evidenceJson != null) {
      try {
        final List<dynamic> decodedList = jsonDecode(evidenceJson);
        evidence = decodedList
            .map((item) => EvidenceModel.fromJson(item as Map<String, dynamic>))
            .toList();
      } catch (e) {
        // Fallback to default demo list if decoding fails
      }
    }
    evidenceNotifier.value++;
  }

  static Future<void> addEvidenceItem(EvidenceModel item) async {
    evidence.insert(0, item);
    evidenceNotifier.value++;
    final prefs = await SharedPreferences.getInstance();
    final String encodedList = jsonEncode(evidence.map((e) => e.toJson()).toList());
    await prefs.setString('vault_evidence', encodedList);
  }

  static Future<void> loadTrustedContacts() async {
    final prefs = await SharedPreferences.getInstance();
    final String? contactsJson = prefs.getString('trusted_contacts');
    if (contactsJson != null) {
      try {
        final List<dynamic> decoded = jsonDecode(contactsJson);
        trustedContacts = decoded
            .map((item) => TrustedContact.fromJson(item as Map<String, dynamic>))
            .toList();
      } catch (e) {
        // Keep default list if decoding fails
      }
    }
    contactsNotifier.value++;
  }

  static Future<void> saveTrustedContacts() async {
    contactsNotifier.value++;
    final prefs = await SharedPreferences.getInstance();
    final String encoded = jsonEncode(trustedContacts.map((c) => c.toJson()).toList());
    await prefs.setString('trusted_contacts', encoded);
  }

  static Future<void> addTrustedContact(TrustedContact contact) async {
    trustedContacts.add(contact);
    await saveTrustedContacts();
  }

  static Future<void> updateTrustedContact(TrustedContact updated) async {
    final int idx = trustedContacts.indexWhere((c) => c.id == updated.id);
    if (idx != -1) {
      trustedContacts[idx] = updated;
      await saveTrustedContacts();
    }
  }

  static Future<void> removeTrustedContact(String id) async {
    trustedContacts.removeWhere((c) => c.id == id);
    await saveTrustedContacts();
  }

  static List<RouteModel> get routes => [
    RouteModel(
      id: 'route_001',
      name: 'Home to Work',
      origin: 'Dhanmondi 15',
      destination: 'Motijheel',
      safetyRating: 4.5,
      lastUsed: DateTime(2024, 5, 15, 18, 0),
      time: '6:00 pm',
    ),
    RouteModel(
      id: 'route_002',
      name: 'Home to University',
      origin: 'Dhanmondi 15',
      destination: 'Gulshan 2',
      safetyRating: 4.5,
      lastUsed: DateTime(2024, 5, 15, 18, 0),
      time: '6:00 pm',
    ),
    RouteModel(
      id: 'route_003',
      name: 'University to Home',
      origin: 'Dhanmondi 15',
      destination: 'Gulshan 2',
      safetyRating: 4.5,
      lastUsed: DateTime(2024, 5, 15, 18, 0),
      time: '6:00 pm',
    ),
  ];

  static List<CommunityUpdate> communityUpdates = [
    CommunityUpdate(
      id: 'cu_001',
      username: 'Priya M.',
      isVerified: true,
      rating: 5.0,
      comment: 'Well lit path, Security guards are alert checking IDs. Felt very safe walking here at 9 PM.',
      location: 'Magarpatta City',
      latitude: 18.5146,
      longitude: 73.9322,
      safetyStatus: 'Safe',
      timestamp: DateTime.now().subtract(const Duration(minutes: 15)),
      tags: ['Very Safe', 'Guarded'],
      upvotes: 45,
    ),
    CommunityUpdate(
      id: 'cu_002',
      username: 'Snehal K.',
      isVerified: true,
      rating: 4.0,
      comment: 'Lots of families and people around. Just normal park vibes today.',
      location: 'Aditi Garden',
      latitude: 18.5140,
      longitude: 73.9315,
      safetyStatus: 'Normal',
      timestamp: DateTime.now().subtract(const Duration(hours: 2)),
      tags: ['Well-lit', 'Quiet'],
      upvotes: 28,
    ),
    CommunityUpdate(
      id: 'cu_003',
      username: 'Riya S.',
      isVerified: true,
      rating: 1.5,
      comment: 'Avoid the backside alley near the college. Streetlights are dead and there is a group loitering.',
      location: 'AISSMS COE (Backlane)',
      latitude: 18.5311,
      longitude: 73.8656,
      safetyStatus: 'Danger',
      timestamp: DateTime.now().subtract(const Duration(hours: 5)),
      tags: ['Poorly-lit', 'Isolated'],
      upvotes: 82,
    ),
    CommunityUpdate(
      id: 'cu_004',
      username: 'Neha',
      isVerified: false,
      rating: 3.0,
      comment: 'Wait times near the RTO office are long, and it feels overcrowded and a bit suspicious today.',
      location: 'RTO Office',
      latitude: 18.5300,
      longitude: 73.8640,
      safetyStatus: 'Danger',
      timestamp: DateTime.now().subtract(const Duration(hours: 5)),
      tags: ['Crowded', 'Alert'],
      upvotes: 15,
    ),
  ];

  static List<EvidenceModel> evidence = [
    EvidenceModel(
      id: 'ev_001',
      type: 'audio',
      filePath: '/vault/audio_20240515_180000.enc',
      timestamp: DateTime(2024, 5, 15, 18, 0),
      latitude: 23.7535,
      longitude: 90.3866,
      fileSizeBytes: 2456000,
    ),
    EvidenceModel(
      id: 'ev_002',
      type: 'photo',
      filePath: '/vault/photo_20240515_180005.enc',
      timestamp: DateTime(2024, 5, 15, 18, 0, 5),
      latitude: 23.7535,
      longitude: 90.3866,
      fileSizeBytes: 1834000,
    ),
    EvidenceModel(
      id: 'ev_003',
      type: 'audio',
      filePath: '/vault/audio_20240510_220000.enc',
      timestamp: DateTime(2024, 5, 10, 22, 0),
      latitude: 23.7938,
      longitude: 90.4010,
      fileSizeBytes: 5120000,
    ),
  ];
}
