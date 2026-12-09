import 'dart:async';
import 'package:flutter/material.dart';
import 'package:smart_invisible_shield/core/theme/app_colors.dart';
import 'package:smart_invisible_shield/core/theme/app_typography.dart';
import 'package:smart_invisible_shield/core/theme/app_spacing.dart';
import 'package:smart_invisible_shield/core/widgets/safety_card.dart';

class CheckInScreen extends StatefulWidget {
  const CheckInScreen({super.key});

  @override
  State<CheckInScreen> createState() => _CheckInScreenState();
}

class _CheckInScreenState extends State<CheckInScreen> {
  bool _isCheckedIn = false;
  int _selectedMinutes = 30;
  int _remainingSeconds = 0;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startCheckIn() {
    setState(() {
      _isCheckedIn = true;
      _remainingSeconds = _selectedMinutes * 60;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          _remainingSeconds--;
          if (_remainingSeconds <= 0) {
            _timer?.cancel();
            _isCheckedIn = false;
          }
        });
      }
    });
  }

  void _cancelCheckIn() {
    _timer?.cancel();
    setState(() {
      _isCheckedIn = false;
      _remainingSeconds = 0;
    });
  }

  String get _formattedTime {
    final minutes = _remainingSeconds ~/ 60;
    final seconds = _remainingSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.screenHorizontal),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppSpacing.lg),
              _buildHeader(),
              const SizedBox(height: AppSpacing.xxl),
              if (_isCheckedIn) _buildActiveCheckIn() else _buildSetupCheckIn(),
              const SizedBox(height: AppSpacing.xxl),
              _buildQuickTimers(),
              const SizedBox(height: AppSpacing.xxl),
              _buildCheckInHistory(),
              const SizedBox(height: AppSpacing.huge),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Silent Check-In',
          style: AppTypography.headlineMedium.copyWith(
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Set a timer — if you don\'t check in, we alert your trusted contacts',
          style: AppTypography.bodyMedium.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildActiveCheckIn() {
    final progress = _remainingSeconds / (_selectedMinutes * 60);

    return SafetyCard(
      backgroundColor: AppColors.primaryGreenSurface,
      borderSide: const BorderSide(color: AppColors.primaryGreen),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.primaryGreen,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.timer_rounded,
                    color: Colors.white, size: 26),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Check-In Active',
                      style: AppTypography.titleMedium.copyWith(
                        color: AppColors.primaryGreen,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'Tap "I\'m Safe" before timer ends',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            _formattedTime,
            style: AppTypography.statNumber.copyWith(
              color: AppColors.primaryGreen,
              fontSize: 56,
            ),
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: AppColors.primaryGreen.withOpacity(0.2),
              valueColor: const AlwaysStoppedAnimation(AppColors.primaryGreen),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () {
                      _cancelCheckIn();
                      _startCheckIn();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryGreen,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'I\'m Safe ✓',
                      style: AppTypography.buttonText.copyWith(
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(
                height: 48,
                child: OutlinedButton(
                  onPressed: _cancelCheckIn,
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.criticalRed),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Cancel',
                    style: AppTypography.buttonText.copyWith(
                      color: AppColors.criticalRed,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSetupCheckIn() {
    return SafetyCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Set Check-In Timer',
            style: AppTypography.titleMedium.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _timeOption(15),
              _timeOption(30),
              _timeOption(45),
              _timeOption(60),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: _startCheckIn,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryGreen,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                'Start $_selectedMinutes min Check-In',
                style: AppTypography.buttonText.copyWith(
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _timeOption(int minutes) {
    final isSelected = _selectedMinutes == minutes;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedMinutes = minutes),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.primaryGreen
                : AppColors.backgroundPrimary,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color:
                  isSelected ? AppColors.primaryGreen : AppColors.border,
            ),
          ),
          child: Column(
            children: [
              Text(
                '$minutes',
                style: AppTypography.titleLarge.copyWith(
                  color: isSelected ? Colors.white : AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                'min',
                style: AppTypography.caption.copyWith(
                  color: isSelected
                      ? Colors.white.withOpacity(0.8)
                      : AppColors.textTertiary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickTimers() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Scenarios',
          style: AppTypography.titleLarge.copyWith(
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        _scenarioTile(
          Icons.directions_walk_rounded,
          'Walking Home',
          '10-20 min • Short walk',
          AppColors.primaryGreen,
          15,
        ),
        const SizedBox(height: 8),
        _scenarioTile(
          Icons.directions_car_rounded,
          'Ride Share',
          '15-45 min • Cab/Auto ride',
          AppColors.routeBlue,
          30,
        ),
        const SizedBox(height: 8),
        _scenarioTile(
          Icons.restaurant_rounded,
          'Meeting/Dinner',
          '1-2 hours • Social outing',
          AppColors.communityPurple,
          60,
        ),
      ],
    );
  }

  Widget _scenarioTile(
      IconData icon, String title, String desc, Color color, int minutes) {
    return SafetyCard(
      onTap: () {
        setState(() => _selectedMinutes = minutes);
        _startCheckIn();
      },
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 24),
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
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '${minutes}m',
              style: AppTypography.labelMedium.copyWith(
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCheckInHistory() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Recent Check-Ins',
          style: AppTypography.titleLarge.copyWith(
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        _historyItem('Today, 6:30 PM', 'Walking Home', '15 min', true),
        _historyItem('Today, 2:15 PM', 'Ride Share', '25 min', true),
        _historyItem('Yesterday, 9:00 PM', 'Meeting', '60 min', true),
      ],
    );
  }

  Widget _historyItem(
      String date, String scenario, String duration, bool safe) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: SafetyCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Icon(
              safe ? Icons.check_circle : Icons.warning,
              color: safe ? AppColors.safeGreen : AppColors.criticalRed,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    scenario,
                    style: AppTypography.titleSmall.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    date,
                    style: AppTypography.caption.copyWith(
                      color: AppColors.textTertiary,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              duration,
              style: AppTypography.labelMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
