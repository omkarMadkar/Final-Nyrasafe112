import 'package:flutter/material.dart';
import 'package:smart_invisible_shield/core/theme/app_colors.dart';
import 'package:smart_invisible_shield/core/theme/app_typography.dart';
import 'package:smart_invisible_shield/core/theme/app_spacing.dart';
import 'package:smart_invisible_shield/core/widgets/safety_card.dart';
import 'package:smart_invisible_shield/data/demo_data.dart';
import 'package:smart_invisible_shield/data/models/app_models.dart';

class CommunityScreen extends StatelessWidget {
  const CommunityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.screenHorizontal),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: AppSpacing.lg),
                    _buildCommunityActiveCard(),
                    const SizedBox(height: AppSpacing.xxl),
                    _buildStatsRow(),
                    const SizedBox(height: AppSpacing.xxl),
                    _buildSectionHeader('Recent Safety Updates', 'See All'),
                    const SizedBox(height: AppSpacing.md),
                    _buildUpdatesList(),
                    const SizedBox(height: AppSpacing.xxl),
                    _buildSectionHeader('Safety Resources', null),
                    const SizedBox(height: AppSpacing.md),
                    _buildResourcesGrid(),
                    const SizedBox(height: AppSpacing.huge),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.screenHorizontal,
        vertical: AppSpacing.lg,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Community',
                  style: AppTypography.headlineMedium.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  'Together we are stronger',
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.primaryGreenSurface,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.add_rounded,
                color: AppColors.primaryGreen, size: 22),
          ),
        ],
      ),
    );
  }

  Widget _buildCommunityActiveCard() {
    return SafetyCard(
      backgroundColor: AppColors.communityPurpleLight,
      borderSide: BorderSide(color: AppColors.communityPurple.withOpacity(0.3)),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: AppColors.communityPurple.withOpacity(0.2),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.people_rounded,
                color: AppColors.communityPurple, size: 28),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Community Active',
                  style: AppTypography.titleMedium.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '156 updates today in your area',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '47 women active nearby • 12 volunteers on duty',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.communityPurple,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded,
              color: AppColors.communityPurple, size: 24),
        ],
      ),
    );
  }

  Widget _buildStatsRow() {
    return Row(
      children: [
        _buildStatCard('1.2K', 'Members', Icons.group_rounded,
            AppColors.primaryGreen),
        const SizedBox(width: 10),
        _buildStatCard('89', 'Volunteers', Icons.volunteer_activism,
            AppColors.communityPurple),
        const SizedBox(width: 10),
        _buildStatCard('24/7', 'Coverage', Icons.shield_rounded,
            AppColors.routeBlue),
      ],
    );
  }

  Widget _buildStatCard(
      String value, String label, IconData icon, Color color) {
    return Expanded(
      child: SafetyCard(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 8),
            Text(
              value,
              style: AppTypography.titleLarge.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              label,
              style: AppTypography.caption.copyWith(
                color: AppColors.textTertiary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, String? action) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: AppTypography.titleLarge.copyWith(
            color: AppColors.textPrimary,
          ),
        ),
        if (action != null)
          TextButton(
            onPressed: () {},
            child: Text(
              action,
              style: AppTypography.labelMedium.copyWith(
                color: AppColors.primaryGreen,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildUpdatesList() {
    final updates = DemoData.communityUpdates;
    return Column(
      children: updates
          .map((update) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _CommunityUpdateItem(update: update),
              ))
          .toList(),
    );
  }

  Widget _buildResourcesGrid() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _ResourceCard(
                icon: Icons.phone_in_talk_rounded,
                title: 'Emergency\nHelpline',
                color: AppColors.criticalRed,
                number: '999',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _ResourceCard(
                icon: Icons.local_police_rounded,
                title: 'Nearest\nPolice Station',
                color: AppColors.routeBlue,
                number: '0.8 km',
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _ResourceCard(
                icon: Icons.local_hospital_rounded,
                title: 'Nearest\nHospital',
                color: AppColors.primaryGreen,
                number: '1.2 km',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _ResourceCard(
                icon: Icons.support_agent_rounded,
                title: 'Women\nHelpline',
                color: AppColors.communityPurple,
                number: '1098',
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _CommunityUpdateItem extends StatelessWidget {
  final CommunityUpdate update;

  const _CommunityUpdateItem({required this.update});

  @override
  Widget build(BuildContext context) {
    return SafetyCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(
                  color: AppColors.primaryGreenSurface,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.verified_user,
                    color: AppColors.primaryGreen, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          update.username,
                          style: AppTypography.titleSmall.copyWith(
                            color: AppColors.textPrimary,
                          ),
                        ),
                        if (update.isVerified) ...[
                          const SizedBox(width: 4),
                          const Icon(Icons.verified,
                              color: AppColors.primaryGreen, size: 14),
                        ],
                      ],
                    ),
                    Text(
                      update.timeAgo,
                      style: AppTypography.caption.copyWith(
                        color: AppColors.textTertiary,
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(
                  5,
                  (i) => Icon(
                    i < update.rating.floor()
                        ? Icons.star_rounded
                        : Icons.star_border_rounded,
                    color: AppColors.starGold,
                    size: 16,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.location_on,
                  size: 14, color: AppColors.textTertiary),
              const SizedBox(width: 4),
              Text(
                update.location,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            update.comment,
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              ...update.tags.map((tag) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.backgroundPrimary,
                        borderRadius:
                            BorderRadius.circular(AppSpacing.radiusRound),
                        border: Border.all(
                            color: AppColors.border.withOpacity(0.5)),
                      ),
                      child: Text(
                        tag,
                        style: AppTypography.labelSmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  )),
              const Spacer(),
              Icon(Icons.thumb_up_outlined,
                  size: 16, color: AppColors.textTertiary),
              const SizedBox(width: 4),
              Text(
                '${update.upvotes}',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textTertiary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ResourceCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;
  final String number;

  const _ResourceCard({
    required this.icon,
    required this.title,
    required this.color,
    required this.number,
  });

  @override
  Widget build(BuildContext context) {
    return SafetyCard(
      onTap: () {},
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              Text(
                number,
                style: AppTypography.titleSmall.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }
}
