import 'dart:math';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:mindmap/services/content_service.dart';
import 'package:mindmap/widgets/breathing_animation.dart';
import 'package:url_launcher/url_launcher.dart';

class RelaxationScreen extends StatelessWidget {
  RelaxationScreen({super.key});

  final _content = ContentService();

  @override
  Widget build(BuildContext context) {
    final music = _content.calmingMusicSuggestions();
    final videos = _content.meditationVideos();
    final tips = _content.stressReliefTips();
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Relaxation studio',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
            const BreathingAnimation(),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Guided Breathing',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const Spacer(),
                        Icon(
                          Icons.volume_up,
                          size: 20,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Follow the expanding circle for deep, calming breaths. Tap the speaker icon to add gentle relaxing sounds.',
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'Box breathing (4-4-6): Inhale 4 • Hold 4 • Exhale 6 • Hold 2 — repeat 5 cycles.',
                        style: TextStyle(fontWeight: FontWeight.w500),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Calming music',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            ...music.map(
              (item) => ListTile(
                leading: const Icon(Icons.music_note),
                title: Text(item),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Stress relief tips',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            ...tips.map(
              (tip) => ListTile(
                leading: const Icon(Icons.lightbulb),
                title: Text(tip),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Meditation videos',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            ...videos.map(
              (video) => Card(
                child: ListTile(
                  leading: const Icon(Icons.play_circle),
                  title: Text(video['title']!),
                  trailing: const Icon(Icons.open_in_new),
                  onTap: () => launchUrl(
                    Uri.parse(video['url']!),
                    mode: LaunchMode.externalApplication,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const _MiniGame(),
            const SizedBox(height: 16),
            const _BubblePopGame(),
          ],
        ),
      ),
    );
  }
}

class _MiniGame extends StatefulWidget {
  const _MiniGame();

  @override
  State<_MiniGame> createState() => _MiniGameState();
}

class _MiniGameState extends State<_MiniGame> {
  int _taps = 0;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Mini calm game',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            const Text('Tap the bubble slowly 10 times to ground.'),
            const SizedBox(height: 12),
            Center(
              child: GestureDetector(
                onTap: () => setState(() => _taps = (_taps + 1) % 11),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 100 + _taps * 2,
                  height: 100 + _taps * 2,
                  decoration: BoxDecoration(
                    color: Colors.purpleAccent.withOpacity(0.3 + _taps / 40),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text('$_taps / 10'),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            if (_taps >= 10)
              const Text(
                'Nice! Feel the calm in your body.',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
          ],
        ),
      ),
    );
  }
}

class _BubblePopGame extends StatefulWidget {
  const _BubblePopGame();

  @override
  State<_BubblePopGame> createState() => _BubblePopGameState();
}

class _BubblePopGameState extends State<_BubblePopGame>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final List<_FloatingObject> _objects = [];
  final Random _random = Random();
  int _taps = 0;
  bool _isPlaying = false;
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _audioLoaded = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..addListener(_updateObjects);
    _initializeObjects();
    _initializeAudio();
  }

  Future<void> _initializeAudio() async {
    try {
      await _audioPlayer.setSource(AssetSource('audio/bubble_pop.mp3'));
      setState(() {
        _audioLoaded = true;
      });
    } catch (e) {
      // Audio file might not exist, continue without sound
      setState(() {
        _audioLoaded = false;
      });
    }
  }

  void _initializeObjects() {
    _objects.clear();
    for (int i = 0; i < 8; i++) {
      _objects.add(_FloatingObject(
        id: i,
        x: _random.nextDouble() * 300,
        y: _random.nextDouble() * 200,
        speedX: (_random.nextDouble() - 0.5) * 2,
        speedY: (_random.nextDouble() - 0.5) * 2,
        size: 20 + _random.nextDouble() * 30,
        color: _getRandomColor(),
      ));
    }
  }

  Color _getRandomColor() {
    final colors = [
      Colors.blue.withOpacity(0.6),
      Colors.cyan.withOpacity(0.6),
      Colors.teal.withOpacity(0.6),
      Colors.lightBlue.withOpacity(0.6),
      Colors.blueGrey.withOpacity(0.6),
    ];
    return colors[_random.nextInt(colors.length)];
  }

  void _updateObjects() {
    setState(() {
      for (var obj in _objects) {
        if (!obj.isPopped) {
          obj.x += obj.speedX;
          obj.y += obj.speedY;

          // Bounce off edges
          if (obj.x <= 0 || obj.x >= 300) obj.speedX *= -1;
          if (obj.y <= 0 || obj.y >= 200) obj.speedY *= -1;

          // Keep within bounds
          obj.x = obj.x.clamp(0.0, 300.0);
          obj.y = obj.y.clamp(0.0, 200.0);
        }
      }
    });
  }

  void _onObjectTap(int id) {
    setState(() {
      final obj = _objects.firstWhere((o) => o.id == id);
      obj.isPopped = true;
      _taps++;

      // Play pop sound
      _playPopSound();

      // Respawn object after delay
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          setState(() {
            obj.isPopped = false;
            obj.x = _random.nextDouble() * 300;
            obj.y = _random.nextDouble() * 200;
            obj.size = 20 + _random.nextDouble() * 30;
            obj.color = _getRandomColor();
          });
        }
      });
    });
  }

  Future<void> _playPopSound() async {
    if (_audioLoaded) {
      try {
        await _audioPlayer.stop();
        await _audioPlayer.resume();
      } catch (e) {
        // Continue without sound if there's an error
      }
    }
  }

  void _toggleGame() {
    setState(() {
      _isPlaying = !_isPlaying;
      if (_isPlaying) {
        _controller.repeat();
      } else {
        _controller.stop();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'Bubble Pop Relaxation',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const Spacer(),
                Text(
                  '$_taps taps',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'Tap the floating bubbles to pop them. Focus on the gentle rhythm for deep relaxation.',
            ),
            const SizedBox(height: 12),
            Container(
              height: 200,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
                ),
              ),
              child: Stack(
                children: [
                  ..._objects.map((obj) => Positioned(
                        left: obj.x,
                        top: obj.y,
                        child: GestureDetector(
                          onTap: obj.isPopped ? null : () => _onObjectTap(obj.id),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            width: obj.isPopped ? 0 : obj.size,
                            height: obj.isPopped ? 0 : obj.size,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: obj.isPopped
                                  ? Colors.transparent
                                  : obj.color,
                              boxShadow: obj.isPopped
                                  ? null
                                  : [
                                      BoxShadow(
                                        color: obj.color.withOpacity(0.3),
                                        blurRadius: 8,
                                        spreadRadius: 2,
                                      ),
                                    ],
                            ),
                            child: obj.isPopped
                                ? null
                                : Center(
                                    child: Icon(
                                      Icons.bubble_chart,
                                      color: Colors.white.withOpacity(0.8),
                                      size: obj.size * 0.4,
                                    ),
                                  ),
                          ),
                        ),
                      )),
                  if (!_isPlaying)
                    Center(
                      child: IconButton(
                        onPressed: _toggleGame,
                        icon: const Icon(Icons.play_arrow),
                        iconSize: 48,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _isPlaying ? 'Tap bubbles to relax' : 'Tap play to start',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                IconButton(
                  onPressed: _toggleGame,
                  icon: Icon(_isPlaying ? Icons.pause : Icons.play_arrow),
                  tooltip: _isPlaying ? 'Pause game' : 'Start game',
                ),
              ],
            ),
            if (_taps > 0) ...[
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: (_taps % 20) / 20,
                backgroundColor: Theme.of(context).colorScheme.surfaceVariant,
                valueColor: AlwaysStoppedAnimation<Color>(
                  Theme.of(context).colorScheme.primary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${_taps % 20}/20 bubbles for a calming cycle',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _FloatingObject {
  _FloatingObject({
    required this.id,
    required this.x,
    required this.y,
    required this.speedX,
    required this.speedY,
    required this.size,
    required this.color,
  });

  final int id;
  double x;
  double y;
  double speedX;
  double speedY;
  double size;
  Color color;
  bool isPopped = false;
}
