import 'package:url_launcher/url_launcher.dart';
import '../data/demo_data.dart';
import 'location_service.dart';

/// Opens the device email client pre-addressed to all trusted contacts with saved emails.
Future<bool> launchSOSEmailAlert() async {
  final List<String> emails = DemoData.currentUser.trustedContacts
      .map((c) => c.email.trim())
      .where((e) => e.isNotEmpty)
      .toList();
  if (emails.isEmpty) return false;

  final loc = LocationService();
  final String address = loc.currentAddress == 'Locating...'
      ? 'Lat: ${loc.currentLat.toStringAsFixed(4)}, Lng: ${loc.currentLng.toStringAsFixed(4)}'
      : loc.currentAddress;

  final Uri mailUri = Uri(
    scheme: 'mailto',
    path: emails.join(','),
    queryParameters: {
      'subject': 'NyraSafe SOS Emergency Alert',
      'body':
          'EMERGENCY! I need immediate help.\n\n'
          'Location: $address\n'
          'Google Maps: https://maps.google.com/?q=${loc.currentLat},${loc.currentLng}',
    },
  );

  return launchUrl(mailUri, mode: LaunchMode.externalApplication);
}
