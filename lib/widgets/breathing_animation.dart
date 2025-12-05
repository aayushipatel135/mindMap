import 'dart:math' as math;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

class BreathingAnimation extends StatefulWidget {
  const BreathingAnimation({super.key});

  @override
  State<BreathingAnimation> createState() => _BreathingAnimationState();
}

class _BreathingAnimationState extends State<BreathingAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isPlayingAudio = false;
  bool _isAudioLoaded = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat(reverse: true);
    _initializeAudio();
  }

  Future<void> _initializeAudio() async {
    try {
      await _audioPlayer.setSource(AssetSource('audio/relaxing_ambient.mp3'));
      await _audioPlayer.setReleaseMode(ReleaseMode.loop);
      setState(() {
        _isAudioLoaded = true;
      });
    } catch (e) {
      // Audio file might not exist, continue without audio
      setState(() {
        _isAudioLoaded = false;
      });
    }
  }

  Future<void> _toggleAudio() async {
    if (!_isAudioLoaded) return;

    if (_isPlayingAudio) {
      await _audioPlayer.pause();
      setState(() {
        _isPlayingAudio = false;
      });
    } else {
      await _audioPlayer.resume();
      setState(() {
        _isPlayingAudio = true;
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final progress = _controller.value;
        final scale = 0.6 + progress * 0.4;
        final color = Color.lerp(
          Colors.teal,
          Colors.blueAccent,
          progress,
        )!;
        return Column(
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 180,
                  height: 180,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        color.withOpacity(0.7),
                        color.withOpacity(0.2),
                      ],
                    ),
                  ),
                  child: Transform.scale(
                    scale: scale,
                    child: CustomPaint(
                      painter: _BreathPainter(progress),
                    ),
                  ),
                ),
                if (_isAudioLoaded)
                  Positioned(
                    bottom: 20,
                    child: IconButton(
                      onPressed: _toggleAudio,
                      icon: Icon(
                        _isPlayingAudio ? Icons.volume_up : Icons.volume_off,
                        color: Colors.white.withOpacity(0.8),
                        size: 32,
                      ),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.black.withOpacity(0.3),
                        padding: const EdgeInsets.all(12),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              progress < 0.33
                  ? 'Inhale'
                  : progress < 0.66
                      ? 'Hold'
                      : 'Exhale',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (_isAudioLoaded) ...[
              const SizedBox(height: 4),
              Text(
                _isPlayingAudio ? 'Relaxing sounds playing' : 'Tap speaker to play relaxing sounds',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        );
      },
    );
  }
}

class _BreathPainter extends CustomPainter {
  _BreathPainter(this.progress);

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    final radius = size.width / 2;
    final rect = Rect.fromCircle(center: Offset(radius, radius), radius: radius);
    final sweep = progress * 2 * math.pi;
    canvas.drawArc(rect, -math.pi / 2, sweep, false, paint);
  }

  @override
  bool shouldRepaint(covariant _BreathPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
