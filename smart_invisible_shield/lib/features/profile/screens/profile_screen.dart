import 'dart:io';
import 'package:flutter/material.dart';
import 'package:open_filex/open_filex.dart';
import 'package:share_plus/share_plus.dart';
import 'package:smart_invisible_shield/core/theme/app_colors.dart';
import 'package:smart_invisible_shield/core/theme/app_typography.dart';
import 'package:smart_invisible_shield/core/theme/app_spacing.dart';
import 'package:smart_invisible_shield/core/widgets/safety_card.dart';
import 'package:smart_invisible_shield/data/demo_data.dart';
import 'package:smart_invisible_shield/data/models/user_model.dart';
import 'package:smart_invisible_shield/services/encryption_service.dart';
import 'package:smart_invisible_shield/services/sos_email_helper.dart';
import 'audio_player_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      body: SafeArea(
        child: ValueListenableBuilder<int>(
          valueListenable: DemoData.contactsNotifier,
          builder: (context, _, __) {
            final user = DemoData.currentUser;
            final contactCount = user.trustedContacts.length;
            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.screenHorizontal),
              child: Column(
                children: [
                  const SizedBox(height: AppSpacing.xxl),
                  _buildProfileHeader(user.name),
                  const SizedBox(height: AppSpacing.xxl),
                  _buildSafetyScoreCard(),
                  const SizedBox(height: AppSpacing.xxl),
                  _buildMenuSection('Safety Features', [
                    _MenuItem(
                        Icons.people_rounded,
                        'Trusted Contacts',
                        '$contactCount ${contactCount == 1 ? 'contact' : 'contacts'}',
                        color: AppColors.primaryGreen,
                        onTap: () => _navigateToContacts(context)),
                _MenuItem(Icons.lock_rounded, 'Evidence Vault',
                    'Secure encrypted storage',
                    color: AppColors.routeBlue,
                    onTap: () => _navigateToVault(context)),
                _MenuItem(Icons.phone_rounded, 'Fake Call',
                    'Simulate incoming call',
                    color: AppColors.communityPurple,
                    onTap: () => _navigateToFakeCall(context)),
                _MenuItem(Icons.code_rounded, 'Distress Code',
                    'Silent SOS trigger phrase',
                    color: AppColors.warningOrange),
              ]),
              const SizedBox(height: AppSpacing.lg),
              _buildMenuSection('Preferences', [
                _MenuItem(Icons.shield_rounded, 'Safety Settings',
                    'Monitoring & detection',
                    color: AppColors.primaryGreen,
                    onTap: () => _navigateToSettings(context)),
                _MenuItem(Icons.notifications_rounded, 'Notifications',
                    'Alert preferences',
                    color: AppColors.criticalRed),
                _MenuItem(Icons.dark_mode_rounded, 'Appearance',
                    'Theme & display',
                    color: AppColors.textPrimary),
                _MenuItem(Icons.language_rounded, 'Language',
                    'English (US)',
                    color: AppColors.routeBlue),
              ]),
              const SizedBox(height: AppSpacing.lg),
              _buildMenuSection('Support', [
                _MenuItem(Icons.help_outline_rounded, 'Help Center',
                    'FAQ & guides',
                    color: AppColors.primaryGreen),
                _MenuItem(Icons.privacy_tip_rounded, 'Privacy Policy',
                    'Data & security',
                    color: AppColors.textSecondary),
                _MenuItem(Icons.info_outline_rounded, 'About',
                    'Version 1.0.0',
                    color: AppColors.textSecondary),
              ]),
              const SizedBox(height: AppSpacing.xxl),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton(
                  onPressed: () {},
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.criticalRed),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Sign Out',
                    style: AppTypography.buttonText.copyWith(
                      color: AppColors.criticalRed,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.huge),
            ],
          ),
        );
          },
        ),
      ),
    );
  }

  Widget _buildProfileHeader(String name) {
    return Column(
      children: [
        Container(
          width: 90,
          height: 90,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [
                AppColors.primaryGreen,
                AppColors.primaryGreenLight,
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryGreen.withOpacity(0.3),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Center(
            child: Text(
              name[0],
              style: AppTypography.headlineLarge.copyWith(
                color: Colors.white,
                fontSize: 36,
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          name,
          style: AppTypography.headlineSmall.copyWith(
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Member since 2024',
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textTertiary,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.primaryGreenSurface,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.verified,
                  color: AppColors.primaryGreen, size: 16),
              const SizedBox(width: 6),
              Text(
                'Verified Member',
                style: AppTypography.labelMedium.copyWith(
                  color: AppColors.primaryGreen,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSafetyScoreCard() {
    return SafetyCard(
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [
                  AppColors.primaryGreen,
                  AppColors.primaryGreenLight,
                ],
              ),
            ),
            child: Center(
              child: Text(
                '92',
                style: AppTypography.headlineSmall.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Safety Score',
                  style: AppTypography.titleMedium.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  'Based on your activity & check-ins',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: 0.92,
                    minHeight: 6,
                    backgroundColor: AppColors.primaryGreen.withOpacity(0.15),
                    valueColor:
                        const AlwaysStoppedAnimation(AppColors.primaryGreen),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuSection(String title, List<_MenuItem> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Text(
            title,
            style: AppTypography.titleMedium.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        SafetyCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: items.asMap().entries.map((entry) {
              final item = entry.value;
              final isLast = entry.key == items.length - 1;
              return Column(
                children: [
                  InkWell(
                    onTap: item.onTap,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14),
                      child: Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: item.color.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child:
                                Icon(item.icon, color: item.color, size: 20),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.title,
                                  style: AppTypography.titleSmall.copyWith(
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                Text(
                                  item.subtitle,
                                  style: AppTypography.caption.copyWith(
                                    color: AppColors.textTertiary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right_rounded,
                              color: AppColors.textTertiary, size: 22),
                        ],
                      ),
                    ),
                  ),
                  if (!isLast) const Divider(height: 1, indent: 66),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  void _navigateToContacts(BuildContext context) {
    Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => const TrustedContactsScreen()));
  }

  void _navigateToVault(BuildContext context) {
    Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => const VaultPinScreen()));
  }

  void _navigateToFakeCall(BuildContext context) {
    Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => const FakeCallScreen()));
  }

  void _navigateToSettings(BuildContext context) {
    Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => const SettingsScreen()));
  }
}

class _MenuItem {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback? onTap;

  _MenuItem(this.icon, this.title, this.subtitle,
      {this.color = AppColors.textPrimary, this.onTap});
}

// ============================
// Trusted Contacts Screen
// ============================
class TrustedContactsScreen extends StatefulWidget {
  const TrustedContactsScreen({super.key});

  @override
  State<TrustedContactsScreen> createState() => _TrustedContactsScreenState();
}

class _TrustedContactsScreenState extends State<TrustedContactsScreen> {
  static const List<String> _relationships = [
    'Emergency Contact',
    'Family',
    'Friend',
    'Partner',
    'Colleague',
  ];

  void _showContactFormSheet({TrustedContact? existing}) {
    final nameController = TextEditingController(text: existing?.name ?? '');
    final phoneController = TextEditingController(text: existing?.phone ?? '');
    final emailController = TextEditingController(text: existing?.email ?? '');
    String selectedRelationship =
        existing != null && _relationships.contains(existing.relationship)
            ? existing.relationship
            : _relationships.first;
    String? errorText;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
            top: 24,
            left: 24,
            right: 24,
          ),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.divider,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  existing == null ? 'Add Trusted Contact' : 'Edit Contact',
                  style: AppTypography.headlineSmall.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'SOS SMS alerts go to the phone number. Add Gmail/Email to compose SOS emails too.',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: nameController,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(
                    labelText: 'Full Name',
                    hintText: 'e.g., Aai, Dad, Riya',
                    prefixIcon: const Icon(Icons.person_outline,
                        color: AppColors.primaryGreen),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    labelText: 'Phone Number',
                    hintText: 'e.g., +91 9096699656',
                    prefixIcon: const Icon(Icons.phone_outlined,
                        color: AppColors.primaryGreen),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: 'Gmail / Email ID (Optional)',
                    hintText: 'e.g., name@gmail.com',
                    prefixIcon: const Icon(Icons.email_outlined,
                        color: AppColors.primaryGreen),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text('Relationship', style: AppTypography.titleSmall),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _relationships.map((rel) {
                    final isSelected = selectedRelationship == rel;
                    return ChoiceChip(
                      label: Text(rel),
                      selected: isSelected,
                      selectedColor: AppColors.primaryGreenSurface,
                      labelStyle: AppTypography.labelMedium.copyWith(
                        color: isSelected
                            ? AppColors.primaryGreenDark
                            : AppColors.textSecondary,
                        fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.w500,
                      ),
                      onSelected: (_) {
                        setModalState(() => selectedRelationship = rel);
                      },
                    );
                  }).toList(),
                ),
                if (errorText != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    errorText!,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.criticalRed,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: () async {
                      final String name = nameController.text.trim();
                      final String rawPhone = phoneController.text.trim();
                      final String rawEmail = emailController.text.trim();
                      final String digitsOnly =
                          rawPhone.replaceAll(RegExp(r'[^\d]'), '');

                      if (name.isEmpty) {
                        setModalState(
                            () => errorText = 'Please enter the contact name.');
                        return;
                      }
                      if (digitsOnly.length < 10) {
                        setModalState(() => errorText =
                            'Please enter a valid 10+ digit phone number.');
                        return;
                      }
                      if (rawEmail.isNotEmpty &&
                          (!rawEmail.contains('@') || !rawEmail.contains('.'))) {
                        setModalState(() =>
                            errorText = 'Please enter a valid email address.');
                        return;
                      }

                      final contact = TrustedContact(
                        id: existing?.id ??
                            'tc_${DateTime.now().microsecondsSinceEpoch}',
                        name: name,
                        phone: rawPhone,
                        email: rawEmail,
                        verified: true,
                        relationship: selectedRelationship,
                      );

                      if (existing == null) {
                        await DemoData.addTrustedContact(contact);
                      } else {
                        await DemoData.updateTrustedContact(contact);
                      }

                      if (ctx.mounted) Navigator.pop(ctx);
                      if (mounted) {
                        ScaffoldMessenger.of(this.context).showSnackBar(
                          SnackBar(
                            content: Text(existing == null
                                ? '${contact.name} added to Trusted Contacts.'
                                : '${contact.name} updated.'),
                            backgroundColor: AppColors.primaryGreen,
                          ),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryGreen,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      existing == null ? 'Save Contact' : 'Update Contact',
                      style: AppTypography.buttonText.copyWith(
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _sendSOSEmailToContacts() async {
    try {
      final bool launched = await launchSOSEmailAlert();
      if (!launched && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No email IDs saved yet. Edit a contact to add an email.'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not open email app: $e')),
        );
      }
    }
  }

  Future<void> _confirmDeleteContact(TrustedContact contact) async {
    final bool isLast = DemoData.currentUser.trustedContacts.length <= 1;
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Remove Contact?'),
        content: Text(
          isLast
              ? '${contact.name} is your only SOS contact. If you remove them, no SMS alerts will be sent until you add another contact.'
              : 'Remove ${contact.name} (${contact.phone}) from your SOS trusted contacts?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx, true),
            child: const Text(
              'Remove',
              style: TextStyle(color: AppColors.criticalRed),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await DemoData.removeTrustedContact(contact.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${contact.name} removed.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      appBar: AppBar(
        title: Text('Trusted Contacts',
            style: AppTypography.headlineSmall
                .copyWith(color: AppColors.textPrimary)),
        backgroundColor: AppColors.backgroundPrimary,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_add_alt_1_rounded,
                color: AppColors.primaryGreen),
            tooltip: 'Add Trusted Contact',
            onPressed: () => _showContactFormSheet(),
          ),
        ],
      ),
      body: ValueListenableBuilder<int>(
        valueListenable: DemoData.contactsNotifier,
        builder: (context, _, __) {
          final contacts = DemoData.currentUser.trustedContacts;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SafetyCard(
                  backgroundColor: AppColors.primaryGreenSurface,
                  borderSide: BorderSide(
                      color: AppColors.primaryGreen.withOpacity(0.3)),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline,
                          color: AppColors.primaryGreen, size: 20),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Trusted contacts receive SMS alerts with your live GPS location during SOS emergencies.',
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.primaryGreenDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                if (contacts.isEmpty)
                  SafetyCard(
                    child: Row(
                      children: [
                        const Icon(Icons.warning_amber_rounded,
                            color: AppColors.warningOrange),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'No trusted contacts added yet. Tap below to add at least one phone number for SOS SMS alerts.',
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  ...contacts.map((c) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: SafetyCard(
                          onTap: () => _showContactFormSheet(existing: c),
                          child: Row(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: c.verified
                                      ? AppColors.primaryGreenSurface
                                      : AppColors.backgroundPrimary,
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: Text(
                                    c.name.isNotEmpty
                                        ? c.name[0].toUpperCase()
                                        : '?',
                                    style: AppTypography.titleMedium.copyWith(
                                      color: c.verified
                                          ? AppColors.primaryGreen
                                          : AppColors.textTertiary,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Flexible(
                                          child: Text(
                                            c.name,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: AppTypography.titleSmall
                                                .copyWith(
                                              color: AppColors.textPrimary,
                                            ),
                                          ),
                                        ),
                                        if (c.verified) ...[
                                          const SizedBox(width: 6),
                                          const Icon(Icons.verified,
                                              color: AppColors.primaryGreen,
                                              size: 14),
                                        ],
                                      ],
                                    ),
                                    Text(
                                      '${c.relationship} • ${c.phone}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTypography.caption.copyWith(
                                        color: AppColors.textTertiary,
                                      ),
                                    ),
                                    if (c.email.isNotEmpty)
                                      Text(
                                        c.email,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTypography.caption.copyWith(
                                          color: AppColors.routeBlue,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.edit_outlined,
                                    color: AppColors.textSecondary, size: 20),
                                tooltip: 'Edit',
                                onPressed: () =>
                                    _showContactFormSheet(existing: c),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline_rounded,
                                    color: AppColors.criticalRed, size: 20),
                                tooltip: 'Remove',
                                onPressed: () => _confirmDeleteContact(c),
                              ),
                            ],
                          ),
                        ),
                      )),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: OutlinedButton.icon(
                    onPressed: () => _showContactFormSheet(),
                    icon: const Icon(Icons.add_rounded,
                        color: AppColors.primaryGreen),
                    label: Text(
                      'Add Trusted Contact',
                      style: AppTypography.buttonText.copyWith(
                        color: AppColors.primaryGreen,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.primaryGreen),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                if (contacts.any((c) => c.email.trim().isNotEmpty)) ...[
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton.icon(
                      onPressed: _sendSOSEmailToContacts,
                      icon: const Icon(Icons.email_outlined,
                          color: Colors.white),
                      label: Text(
                        'Email SOS Alert to Saved Emails',
                        style: AppTypography.buttonText.copyWith(
                          color: Colors.white,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.routeBlue,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

// ============================
// Settings Screen
// ============================
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _backgroundMonitoring = true;
  bool _shakeDetection = true;
  bool _locationSharing = true;
  bool _autoEvidence = true;
  bool _bluetoothMesh = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    // Voice settings removed
  }

  // ... methods removed ...

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      appBar: AppBar(
        title: Text('Safety Settings',
            style: AppTypography.headlineSmall
                .copyWith(color: AppColors.textPrimary)),
        backgroundColor: AppColors.backgroundPrimary,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionTitle('Detection'),
            _toggleItem(
              Icons.vibration_rounded,
              'Shake Detection',
              'Detect violent shaking patterns',
              _shakeDetection,
              (v) => setState(() => _shakeDetection = v),
            ),
            _toggleItem(
              Icons.settings_applications_rounded,
              'Background Monitoring',
              'Keep safety services running',
              _backgroundMonitoring,
              (v) => setState(() => _backgroundMonitoring = v),
            ),
            const SizedBox(height: 20),
            _sectionTitle('Sharing & Storage'),
            _toggleItem(
              Icons.location_on_rounded,
              'Location Sharing',
              'Share with trusted contacts',
              _locationSharing,
              (v) => setState(() => _locationSharing = v),
            ),
            _toggleItem(
              Icons.photo_camera_rounded,
              'Auto Evidence Capture',
              'Record audio & photos on SOS',
              _autoEvidence,
              (v) => setState(() => _autoEvidence = v),
            ),
            const SizedBox(height: 20),
            _sectionTitle('Advanced'),
            _toggleItem(
              Icons.bluetooth_rounded,
              'Bluetooth Mesh Network',
              'Dead zone SOS relay (experimental)',
              _bluetoothMesh,
              (v) => setState(() => _bluetoothMesh = v),
            ),
            const SizedBox(height: 20),
            _sectionTitle('Distress Code'),
            SafetyCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Silent SOS Activation Phrase',
                    style: AppTypography.titleSmall.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Type this phrase in any search bar to silently trigger SOS',
                    style: AppTypography.caption.copyWith(
                      color: AppColors.textTertiary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.backgroundPrimary,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'help me now',
                            style: AppTypography.bodyMedium.copyWith(
                              color: AppColors.textPrimary,
                              fontFamily: 'monospace',
                            ),
                          ),
                        ),
                        const Icon(Icons.edit_rounded,
                            color: AppColors.primaryGreen, size: 18),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.huge),
          ],
        ),
      ),
    );
  }

  // ... removed _buildSensitivitySlider ...

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: AppTypography.titleMedium.copyWith(
          color: AppColors.textSecondary,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _toggleItem(IconData icon, String title, String desc, bool value,
      ValueChanged<bool> onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: SafetyCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.primaryGreenSurface,
                borderRadius: BorderRadius.circular(10),
              ),
              child:
                  Icon(icon, color: AppColors.primaryGreen, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTypography.titleSmall.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    desc,
                    style: AppTypography.caption.copyWith(
                      color: AppColors.textTertiary,
                    ),
                  ),
                ],
              ),
            ),
            Switch(
              value: value,
              onChanged: onChanged,
              activeColor: AppColors.primaryGreen,
            ),
          ],
        ),
      ),
    );
  }
}

// ============================
// Vault PIN Screen
// ============================
class VaultPinScreen extends StatefulWidget {
  const VaultPinScreen({super.key});

  @override
  State<VaultPinScreen> createState() => _VaultPinScreenState();
}

class _VaultPinScreenState extends State<VaultPinScreen> {
  String _pin = '';

  void _addDigit(String digit) {
    if (_pin.length < 4) {
      setState(() => _pin += digit);
      if (_pin.length == 4) {
        Future.delayed(const Duration(milliseconds: 300), () {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const EvidenceVaultScreen()),
          );
        });
      }
    }
  }

  void _removeDigit() {
    if (_pin.isNotEmpty) {
      setState(() => _pin = _pin.substring(0, _pin.length - 1));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.lock_rounded, color: Colors.white, size: 48),
            const SizedBox(height: 20),
            Text(
              'Evidence Vault',
              style: AppTypography.headlineSmall.copyWith(
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Enter your secure PIN',
              style: AppTypography.bodyMedium.copyWith(
                color: Colors.white70,
              ),
            ),
            const SizedBox(height: 40),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(4, (i) {
                return Container(
                  width: 20,
                  height: 20,
                  margin: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i < _pin.length
                        ? AppColors.primaryGreen
                        : Colors.transparent,
                    border: Border.all(
                      color: i < _pin.length
                          ? AppColors.primaryGreen
                          : Colors.white38,
                      width: 2,
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 50),
            _buildNumPad(),
          ],
        ),
      ),
    );
  }

  Widget _buildNumPad() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: ['1', '2', '3'].map((d) => _numKey(d)).toList(),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: ['4', '5', '6'].map((d) => _numKey(d)).toList(),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: ['7', '8', '9'].map((d) => _numKey(d)).toList(),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(width: 80),
            _numKey('0'),
            SizedBox(
              width: 80,
              height: 80,
              child: IconButton(
                onPressed: _removeDigit,
                icon: const Icon(Icons.backspace_outlined,
                    color: Colors.white, size: 24),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _numKey(String digit) {
    return GestureDetector(
      onTap: () => _addDigit(digit),
      child: Container(
        width: 80,
        height: 80,
        margin: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withOpacity(0.08),
          border: Border.all(color: Colors.white12),
        ),
        child: Center(
          child: Text(
            digit,
            style: AppTypography.headlineMedium.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w300,
            ),
          ),
        ),
      ),
    );
  }
}

// ============================
// Evidence Vault Screen
// ============================
class EvidenceVaultScreen extends StatefulWidget {
  const EvidenceVaultScreen({super.key});

  @override
  State<EvidenceVaultScreen> createState() => _EvidenceVaultScreenState();
}

class _EvidenceVaultScreenState extends State<EvidenceVaultScreen> {
  bool _isOpening = false;
  final EncryptionService _encryptionService = EncryptionService();

  Future<void> _openEvidence(dynamic e) async {
    if (_isOpening) return;

    try {
      setState(() => _isOpening = true);
      if (await File(e.filePath).exists()) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Decrypting & Opening Proof...')),
          );
        }
        final String decryptedPath = await _encryptionService.decryptFile(
          e.filePath,
          '1234',
        );

        if (e.type == 'audio') {
          if (mounted) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => AudioPlayerScreen(
                  filePath: decryptedPath,
                  timestamp: e.timestamp,
                  latitude: e.latitude,
                  longitude: e.longitude,
                ),
              ),
            );
          }
        } else {
          await OpenFilex.open(decryptedPath);
        }
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('File not found directly on disk (Demo data)'),
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _isOpening = false);
    }
  }

  Future<void> _shareEvidence(dynamic e) async {
    if (_isOpening) return;
    try {
      setState(() => _isOpening = true);
      if (await File(e.filePath).exists()) {
        final String decryptedPath = await _encryptionService.decryptFile(
          e.filePath,
          '1234',
        );
        await Share.shareXFiles(
          [XFile(decryptedPath)],
          subject: 'NyraSafe SOS Evidence (${e.type.toUpperCase()})',
          text:
              'NyraSafe SOS evidence recorded at ${e.latitude.toStringAsFixed(5)}, ${e.longitude.toStringAsFixed(5)}.',
        );
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('File not found directly on disk (Demo data)'),
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Share failed: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _isOpening = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text('Evidence Vault',
            style: AppTypography.headlineSmall.copyWith(color: Colors.white)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          _isOpening
              ? const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  ),
                )
              : IconButton(
                  icon: const Icon(Icons.info_outline, color: Colors.white70),
                  onPressed: () {},
                ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.06),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white12),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.primaryGreen.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.shield_rounded,
                        color: AppColors.primaryGreenLight, size: 24),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Tamper-Proof Storage',
                          style: AppTypography.titleSmall.copyWith(
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          'AES-256 encrypted • Cannot be deleted without PIN',
                          style: AppTypography.caption.copyWith(
                            color: Colors.white54,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: ValueListenableBuilder<int>(
                valueListenable: DemoData.evidenceNotifier,
                builder: (context, _, __) {
                  final evidence = DemoData.evidence;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${evidence.length} Items',
                        style: AppTypography.titleMedium.copyWith(
                          color: Colors.white70,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: ListView.separated(
                          itemCount: evidence.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final e = evidence[index];
                            final bool isAudio = e.type == 'audio';
                            final bool isPdf =
                                e.type == 'pdf' || e.type == 'document';
                            final Color badgeColor = isAudio
                                ? AppColors.communityPurple
                                : isPdf
                                    ? AppColors.criticalRed
                                    : AppColors.routeBlue;
                            final IconData badgeIcon = isAudio
                                ? Icons.mic_rounded
                                : isPdf
                                    ? Icons.picture_as_pdf_rounded
                                    : Icons.photo_camera_rounded;
                            final String typeLabel = isAudio
                                ? 'Audio'
                                : isPdf
                                    ? 'PDF Proof'
                                    : 'Photo';

                            return InkWell(
                              onTap: () => _openEvidence(e),
                              borderRadius: BorderRadius.circular(14),
                              child: Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.06),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: Colors.white12),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 44,
                                      height: 44,
                                      decoration: BoxDecoration(
                                        color: badgeColor.withOpacity(0.2),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Icon(
                                        badgeIcon,
                                        color: badgeColor,
                                        size: 22,
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            '$typeLabel Evidence',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: AppTypography.titleSmall
                                                .copyWith(color: Colors.white),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            '${e.timestamp.day}/${e.timestamp.month}/${e.timestamp.year} ${e.timestamp.hour}:${e.timestamp.minute.toString().padLeft(2, '0')}',
                                            style: AppTypography.caption
                                                .copyWith(color: Colors.white54),
                                          ),
                                          const SizedBox(height: 2),
                                          Row(
                                            children: [
                                              const Icon(Icons.location_on,
                                                  size: 12,
                                                  color: Colors.white38),
                                              const SizedBox(width: 4),
                                              Flexible(
                                                child: Text(
                                                  '${e.latitude.toStringAsFixed(4)}, ${e.longitude.toStringAsFixed(4)}',
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: AppTypography.caption
                                                      .copyWith(
                                                    color: Colors.white38,
                                                    fontSize: 10,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            IconButton(
                                              icon: const Icon(
                                                  Icons.share_rounded,
                                                  color: Colors.white70,
                                                  size: 18),
                                              padding: EdgeInsets.zero,
                                              constraints:
                                                  const BoxConstraints(
                                                      minWidth: 28,
                                                      minHeight: 28),
                                              tooltip: 'Share Evidence',
                                              onPressed: () => _shareEvidence(e),
                                            ),
                                            const SizedBox(width: 4),
                                            const Icon(Icons.lock,
                                                color:
                                                    AppColors.primaryGreenLight,
                                                size: 16),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          e.formattedSize,
                                          style: AppTypography.caption.copyWith(
                                            color: Colors.white54,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================
// Fake Call Screen
// ============================
class FakeCallScreen extends StatefulWidget {
  const FakeCallScreen({super.key});

  @override
  State<FakeCallScreen> createState() => _FakeCallScreenState();
}

class _FakeCallScreenState extends State<FakeCallScreen>
    with SingleTickerProviderStateMixin {
  bool _callActive = false;
  late AnimationController _ringController;

  @override
  void initState() {
    super.initState();
    _ringController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ringController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_callActive) {
      return _buildActiveCall();
    }
    return _buildIncomingCall();
  }

  Widget _buildIncomingCall() {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      body: SafeArea(
        child: Column(
          children: [
            const Spacer(flex: 2),
            AnimatedBuilder(
              animation: _ringController,
              builder: (context, child) {
                return Transform.scale(
                  scale: 1.0 + (_ringController.value * 0.05),
                  child: Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [
                          AppColors.primaryGreen,
                          AppColors.primaryGreenLight,
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primaryGreen.withOpacity(
                              0.3 + _ringController.value * 0.2),
                          blurRadius: 30,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Text(
                        'M',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 42,
                          fontWeight: FontWeight.w300,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 24),
            Text(
              'Mom',
              style: AppTypography.headlineMedium.copyWith(
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Incoming Call...',
              style: AppTypography.bodyMedium.copyWith(
                color: Colors.white60,
              ),
            ),
            const Spacer(flex: 3),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 60),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _callButton(
                    Icons.call_end_rounded,
                    AppColors.criticalRed,
                    'Decline',
                    () => Navigator.pop(context),
                  ),
                  _callButton(
                    Icons.call_rounded,
                    AppColors.primaryGreen,
                    'Accept',
                    () => setState(() => _callActive = true),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 60),
          ],
        ),
      ),
    );
  }

  Widget _buildActiveCall() {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 40),
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [
                    AppColors.primaryGreen,
                    AppColors.primaryGreenLight,
                  ],
                ),
              ),
              child: const Center(
                child: Text(
                  'M',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 36,
                    fontWeight: FontWeight.w300,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Mom',
              style: AppTypography.headlineSmall.copyWith(
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '00:23',
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.primaryGreenLight,
              ),
            ),
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _actionIcon(Icons.mic_off_rounded, 'Mute'),
                _actionIcon(Icons.volume_up_rounded, 'Speaker'),
                _actionIcon(Icons.dialpad_rounded, 'Keypad'),
              ],
            ),
            const SizedBox(height: 40),
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                width: 70,
                height: 70,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.criticalRed,
                ),
                child: const Icon(Icons.call_end_rounded,
                    color: Colors.white, size: 32),
              ),
            ),
            const SizedBox(height: 60),
          ],
        ),
      ),
    );
  }

  Widget _callButton(
      IconData icon, Color color, String label, VoidCallback onTap) {
    return Column(
      children: [
        GestureDetector(
          onTap: onTap,
          child: Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color,
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(0.4),
                  blurRadius: 20,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(icon, color: Colors.white, size: 32),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          label,
          style: AppTypography.bodySmall.copyWith(
            color: Colors.white60,
          ),
        ),
      ],
    );
  }

  Widget _actionIcon(IconData icon, String label) {
    return Column(
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withOpacity(0.1),
          ),
          child: Icon(icon, color: Colors.white, size: 26),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: AppTypography.caption.copyWith(
            color: Colors.white60,
          ),
        ),
      ],
    );
  }
}
