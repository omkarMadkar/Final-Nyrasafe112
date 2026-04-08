enum AlertSeverity { critical, high, medium, low }
enum AlertType { harassment, suspicious, construction, lighting, theft, other }

class AlertModel {
  final String id;
  final String title;
  final String description;
  final AlertSeverity severity;
  final AlertType type;
  final String location;
  final String locationDetail;
  final double latitude;
  final double longitude;
  final double distanceKm;
  final DateTime timestamp;
  final String reportedBy;
  final bool isVerified;
  final bool isActive;
  final int womenAffected;
  final int views;
  final int comments;
  final int upvotes;

  AlertModel({
    required this.id,
    required this.title,
    required this.description,
    required this.severity,
    required this.type,
    required this.location,
    this.locationDetail = '',
    required this.latitude,
    required this.longitude,
    required this.distanceKm,
    required this.timestamp,
    this.reportedBy = 'Anonymous',
    this.isVerified = false,
    this.isActive = true,
    this.womenAffected = 0,
    this.views = 0,
    this.comments = 0,
    this.upvotes = 0,
  });

  String get timeAgo {
    final diff = DateTime.now().difference(timestamp);
    if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  String get distanceText {
    if (distanceKm < 1) return '${(distanceKm * 1000).toInt()} m away';
    return '${distanceKm.toStringAsFixed(1)} km away';
  }
}

class RouteModel {
  final String id;
  final String name;
  final String origin;
  final String destination;
  final double safetyRating;
  final DateTime lastUsed;
  final String time;
  final int useCount;

  RouteModel({
    required this.id,
    required this.name,
    required this.origin,
    required this.destination,
    required this.safetyRating,
    required this.lastUsed,
    this.time = '',
    this.useCount = 1,
  });

  String get formattedDate {
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${lastUsed.day} ${months[lastUsed.month - 1]} ${lastUsed.year} ${lastUsed.hour}:${lastUsed.minute.toString().padLeft(2, '0')} pm';
  }
}

class CommunityUpdate {
  final String id;
  final String username;
  final bool isVerified;
  final double rating;
  final String comment;
  final String location;
  final DateTime timestamp;
  final List<String> tags;
  final int upvotes;

  CommunityUpdate({
    required this.id,
    required this.username,
    this.isVerified = true,
    required this.rating,
    required this.comment,
    required this.location,
    required this.timestamp,
    this.tags = const [],
    this.upvotes = 0,
  });

  String get timeAgo {
    final diff = DateTime.now().difference(timestamp);
    if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}

class EmergencyModel {
  final String id;
  final String userId;
  final String type;
  final String triggerMethod;
  final double latitude;
  final double longitude;
  final String address;
  final DateTime timestamp;
  final String status;
  final int dangerScore;
  final List<String> respondersNotified;

  EmergencyModel({
    required this.id,
    required this.userId,
    required this.type,
    required this.triggerMethod,
    required this.latitude,
    required this.longitude,
    required this.address,
    required this.timestamp,
    this.status = 'active',
    this.dangerScore = 0,
    this.respondersNotified = const [],
  });
}

class EvidenceModel {
  final String id;
  final String type; // 'audio' or 'photo'
  final String filePath;
  final DateTime timestamp;
  final double latitude;
  final double longitude;
  final bool isEncrypted;
  final int fileSizeBytes;

  EvidenceModel({
    required this.id,
    required this.type,
    required this.filePath,
    required this.timestamp,
    required this.latitude,
    required this.longitude,
    this.isEncrypted = true,
    this.fileSizeBytes = 0,
  });

  String get formattedSize {
    if (fileSizeBytes < 1024) return '${fileSizeBytes}B';
    if (fileSizeBytes < 1024 * 1024) return '${(fileSizeBytes / 1024).toStringAsFixed(1)}KB';
    return '${(fileSizeBytes / (1024 * 1024)).toStringAsFixed(1)}MB';
  }
}
