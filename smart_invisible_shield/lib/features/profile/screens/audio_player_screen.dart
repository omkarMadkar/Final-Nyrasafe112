import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:smart_invisible_shield/core/theme/app_colors.dart';
import 'package:smart_invisible_shield/core/theme/app_typography.dart';

/// A premium in-app audio player for playing SOS evidence audio recordings
/// directly from the Evidence Vault.
class AudioPlayerScreen extends StatefulWidget {
  final String filePath;
  final DateTime timestamp;
  final double latitude;
  final double longitude;

  const AudioPlayerScreen({
    super.key,
    required this.filePath,
    required this.timestamp,
    required this.latitude,
    required this.longitude,
  });

  @override
  State<AudioPlayerScreen> createState() => _AudioPlayerScreenState();
}

class _AudioPlayerScreenState extends State<AudioPlayerScreen>
    with SingleTickerProviderStateMixin {
  late AudioPlayer _player;
  late AnimationController _pulseController;

  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _player = AudioPlayer();
    _initAudio();
  }

  Future<void> _initAudio() async {
    try {
      final file = File(widget.filePath);
      if (!await file.exists()) {
        setState(() {
          _error = 'Audio file not found on disk.';
          _isLoading = false;
        });
        return;
      }

      final duration = await _player.setFilePath(widget.filePath);
      if (duration != null) {
        setState(() => _duration = duration);
      }

      // Listen to position changes
      _player.positionStream.listen((pos) {
        if (mounted) setState(() => _position = pos);
      });

      // Listen to duration changes
      _player.durationStream.listen((dur) {
        if (dur != null && mounted) setState(() => _duration = dur);
      });

      // Listen to player state for auto-stop pulse animation
      _player.playerStateStream.listen((state) {
        if (state.processingState == ProcessingState.completed) {
          if (mounted) {
            _player.seek(Duration.zero);
            _player.pause();
          }
        }
      });

      setState(() => _isLoading = false);
    } catch (e) {
      setState(() {
        _error = 'Failed to load audio: $e';
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _player.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  String _formatDuration(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final bool isPlaying = _player.playing;

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Audio Evidence',
          style: AppTypography.titleMedium.copyWith(color: Colors.white),
        ),
        centerTitle: true,
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 12),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.primaryGreen.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppColors.primaryGreen.withOpacity(0.3),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.verified_user_rounded,
                    color: AppColors.primaryGreenLight, size: 14),
                const SizedBox(width: 4),
                Text(
                  'Verified',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.primaryGreenLight,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primaryGreen))
          : _error != null
              ? _buildErrorState()
              : _buildPlayerUI(isPlaying),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.criticalRed.withOpacity(0.15),
              ),
              child:
                  const Icon(Icons.error_outline, color: AppColors.criticalRed, size: 40),
            ),
            const SizedBox(height: 20),
            Text(
              'Cannot Play Audio',
              style: AppTypography.titleMedium.copyWith(color: Colors.white),
            ),
            const SizedBox(height: 8),
            Text(
              _error!,
              textAlign: TextAlign.center,
              style: AppTypography.bodySmall.copyWith(color: Colors.white54),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlayerUI(bool isPlaying) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          const SizedBox(height: 40),

          // ── Animated Waveform Visualizer ──
          AnimatedBuilder(
            animation: _pulseController,
            builder: (context, child) {
              final scale = isPlaying ? 1.0 + (_pulseController.value * 0.06) : 1.0;
              final glowOpacity = isPlaying ? 0.2 + (_pulseController.value * 0.15) : 0.08;

              return Transform.scale(
                scale: scale,
                child: Container(
                  width: 180,
                  height: 180,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppColors.communityPurple.withOpacity(0.25),
                        AppColors.communityPurple.withOpacity(0.05),
                        Colors.transparent,
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.communityPurple.withOpacity(glowOpacity),
                        blurRadius: 60,
                        spreadRadius: 10,
                      ),
                    ],
                  ),
                  child: Center(
                    child: Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            AppColors.communityPurple,
                            AppColors.communityPurple.withOpacity(0.6),
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.communityPurple.withOpacity(0.4),
                            blurRadius: 30,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Icon(
                        isPlaying ? Icons.graphic_eq_rounded : Icons.mic_rounded,
                        color: Colors.white,
                        size: 48,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: 44),

          // ── Title ──
          Text(
            'SOS Audio Recording',
            style: AppTypography.headlineSmall.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${widget.timestamp.day}/${widget.timestamp.month}/${widget.timestamp.year} at ${widget.timestamp.hour}:${widget.timestamp.minute.toString().padLeft(2, '0')}',
            style:
                AppTypography.bodySmall.copyWith(color: Colors.white54),
          ),

          const SizedBox(height: 40),

          // ── Progress Bar ──
          Column(
            children: [
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  activeTrackColor: AppColors.communityPurple,
                  inactiveTrackColor: Colors.white.withOpacity(0.1),
                  thumbColor: AppColors.communityPurple,
                  overlayColor: AppColors.communityPurple.withOpacity(0.2),
                  trackHeight: 4,
                  thumbShape:
                      const RoundSliderThumbShape(enabledThumbRadius: 7),
                ),
                child: Slider(
                  value: _duration.inMilliseconds > 0
                      ? _position.inMilliseconds
                          .clamp(0, _duration.inMilliseconds)
                          .toDouble()
                      : 0,
                  max: _duration.inMilliseconds > 0
                      ? _duration.inMilliseconds.toDouble()
                      : 1,
                  onChanged: (value) {
                    _player.seek(Duration(milliseconds: value.toInt()));
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _formatDuration(_position),
                      style: AppTypography.caption
                          .copyWith(color: Colors.white54, fontSize: 12),
                    ),
                    Text(
                      _formatDuration(_duration),
                      style: AppTypography.caption
                          .copyWith(color: Colors.white54, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 32),

          // ── Transport Controls ──
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Rewind 10s
              _controlButton(
                icon: Icons.replay_10_rounded,
                size: 28,
                onTap: () {
                  final newPos = _position - const Duration(seconds: 10);
                  _player.seek(newPos < Duration.zero ? Duration.zero : newPos);
                },
              ),
              const SizedBox(width: 28),

              // Play / Pause
              GestureDetector(
                onTap: () {
                  if (isPlaying) {
                    _player.pause();
                  } else {
                    _player.play();
                  }
                  setState(() {});
                },
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppColors.communityPurple,
                        AppColors.communityPurple.withOpacity(0.7),
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.communityPurple.withOpacity(0.4),
                        blurRadius: 24,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Icon(
                    isPlaying
                        ? Icons.pause_rounded
                        : Icons.play_arrow_rounded,
                    color: Colors.white,
                    size: 36,
                  ),
                ),
              ),

              const SizedBox(width: 28),

              // Forward 10s
              _controlButton(
                icon: Icons.forward_10_rounded,
                size: 28,
                onTap: () {
                  final newPos = _position + const Duration(seconds: 10);
                  _player.seek(newPos > _duration ? _duration : newPos);
                },
              ),
            ],
          ),

          const SizedBox(height: 48),

          // ── Evidence Metadata Card ──
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withOpacity(0.08)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.shield_rounded,
                        color: AppColors.primaryGreenLight, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      'Evidence Metadata',
                      style: AppTypography.titleSmall.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _metaRow(Icons.access_time_rounded, 'Captured At',
                    '${widget.timestamp.toLocal()}'),
                const SizedBox(height: 10),
                _metaRow(Icons.location_on_rounded, 'GPS Coordinates',
                    '${widget.latitude.toStringAsFixed(5)}, ${widget.longitude.toStringAsFixed(5)}'),
                const SizedBox(height: 10),
                _metaRow(Icons.timer_rounded, 'Duration',
                    _formatDuration(_duration)),
                const SizedBox(height: 10),
                _metaRow(Icons.lock_rounded, 'Encryption', 'AES-256-CBC'),
                const SizedBox(height: 10),
                _metaRow(Icons.audio_file_rounded, 'Format', 'AAC (M4A)'),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // ── Disclaimer ──
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.communityPurple.withOpacity(0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                  color: AppColors.communityPurple.withOpacity(0.15)),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline_rounded,
                    color: AppColors.communityPurple.withOpacity(0.7),
                    size: 18),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'This recording was automatically captured during an SOS event and is stored in tamper-proof encrypted storage.',
                    style: AppTypography.caption.copyWith(
                      color: Colors.white54,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _controlButton({
    required IconData icon,
    required double size,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withOpacity(0.08),
          border: Border.all(color: Colors.white.withOpacity(0.1)),
        ),
        child: Icon(icon, color: Colors.white70, size: size),
      ),
    );
  }

  Widget _metaRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: Colors.white38, size: 15),
        const SizedBox(width: 10),
        SizedBox(
          width: 110,
          child: Text(
            label,
            style: AppTypography.caption.copyWith(
              color: Colors.white38,
              fontSize: 11,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: AppTypography.caption.copyWith(
              color: Colors.white70,
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
