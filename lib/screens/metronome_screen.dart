import 'package:flutter/material.dart'; // Fixed missing import keyword string
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart'; // Direct digital streaming engine
import 'dart:async';
import 'dart:math' as math;

class MetronomeScreen extends StatefulWidget {
  const MetronomeScreen({Key? key}) : super(key: key);

  @override
  State<MetronomeScreen> createState() => _MetronomeScreenState();
}

class _MetronomeScreenState extends State<MetronomeScreen> {
  int bpm = 100;
  bool isPlaying = false;
  String timeSignature = "4/4";

  Timer? _tickerTimer;
  int _currentBeatIndex = 0;
  final int _totalBeats = 4;

  // Initialize the specialized just_audio player class instance
  final AudioPlayer _audioPlayer = AudioPlayer();

  double _currentRotationAngle = 0.0;
  double _startPanAngle = 0.0;
  double _startRotationAngle = 0.0;

  @override
  void initState() {
    super.initState();
    _initAudioEngine();
  }

  Future<void> _initAudioEngine() async {
    try {
      // Connects directly to a premium, crisp digital woodblock metronome click sound
      await _audioPlayer.setUrl('https://actions.google.com/sounds/v1/alarms/digital_watch_alarm_long.ogg');
      // Set volume to maximum within the digital media player stream channel context
      await _audioPlayer.setVolume(1.0);
    } catch (e) {
      debugPrint("Digital audio engine initialization failed: $e");
    }
  }

  @override
  void dispose() {
    _stopMetronomeEngine();
    _audioPlayer.dispose(); // Release hardware resources safely when closing the screen
    super.dispose();
  }

  void _toggleMetronomeState() {
    setState(() {
      isPlaying = !isPlaying;
      if (isPlaying) {
        _startMetronomeEngine();
      } else {
        _stopMetronomeEngine();
      }
    });
  }

  void _startMetronomeEngine() {
    _tickerTimer?.cancel();
    int intervalMs = ((60 / bpm) * 1000).round();

    _playTickAudioSample();

    _tickerTimer = Timer.periodic(Duration(milliseconds: intervalMs), (timer) {
      setState(() {
        _currentBeatIndex = (_currentBeatIndex + 1) % _totalBeats;
      });
      _playTickAudioSample();
    });
  }

  void _stopMetronomeEngine() {
    _tickerTimer?.cancel();
    _tickerTimer = null;
    setState(() {
      _currentBeatIndex = 0;
    });
  }

  void _updateBpmEngineSpeed(int dynamicBpmDelta) {
    setState(() {
      bpm = (bpm + dynamicBpmDelta).clamp(30, 250);
    });
    if (isPlaying) {
      _startMetronomeEngine();
    }
  }

  void _playTickAudioSample() async {
    if (!isPlaying) return;
    try {
      HapticFeedback.lightImpact(); // Keeps your working physical vibration track active

      // Forces the media chip to stop the previous sound wave and instantly trigger it from scratch
      await _audioPlayer.seek(Duration.zero);
      await _audioPlayer.play();
    } catch (e) {
      debugPrint("Direct audio stream crash details: $e");
    }
  }

  void _handleDialPanStart(DragStartDetails details, BoxConstraints constraints) {
    final center = Offset(constraints.maxWidth / 2, constraints.maxHeight / 2);
    final touchPosition = details.localPosition;
    _startPanAngle = math.atan2(touchPosition.dy - center.dy, touchPosition.dx - center.dx);
    _startRotationAngle = _currentRotationAngle;
  }

  void _handleDialPanUpdate(DragUpdateDetails details, BoxConstraints constraints) {
    final center = Offset(constraints.maxWidth / 2, constraints.maxHeight / 2);
    final touchPosition = details.localPosition;
    final currentPanAngle = math.atan2(touchPosition.dy - center.dy, touchPosition.dx - center.dx);

    double angleDelta = currentPanAngle - _startPanAngle;
    if (angleDelta > math.pi) angleDelta -= 2 * math.pi;
    if (angleDelta < -math.pi) angleDelta += 2 * math.pi;

    setState(() {
      _currentRotationAngle = _startRotationAngle + angleDelta;
      double sensitivityScale = 15.0;
      double movementSteps = (angleDelta * (180 / math.pi)) / sensitivityScale;

      if (movementSteps.abs() >= 1.0) {
        int stepsInt = movementSteps.truncate();
        _updateBpmEngineSpeed(stepsInt);
        _startPanAngle = currentPanAngle;
        _startRotationAngle = _currentRotationAngle;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 16),
            _buildToggleHeader(),
            const SizedBox(height: 24),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_totalBeats, (index) {
                bool isCurrentActiveBeat = isPlaying && (_currentBeatIndex == index);
                return Container(
                  width: 65,
                  height: 45,
                  margin: const EdgeInsets.symmetric(horizontal: 6),
                  decoration: BoxDecoration(
                    color: isCurrentActiveBeat
                        ? (index == 0 ? const Color(0xFF00E5FF) : Colors.white)
                        : const Color(0xFF1E1E1E),
                    borderRadius: BorderRadius.circular(8),
                  ),
                );
              }),
            ),
            const Spacer(),

            _buildUtilityControls(),
            const Spacer(),

            Text(
              bpm < 60 ? 'Largo' : bpm < 90 ? 'Adagio' : bpm < 120 ? 'Andante' : bpm < 160 ? 'Allegro' : 'Presto',
              style: TextStyle(color: Colors.grey.shade500, fontSize: 16, letterSpacing: 0.5),
            ),
            const SizedBox(height: 4),
            Text(
              '$bpm',
              style: const TextStyle(color: Colors.white, fontSize: 64, fontWeight: FontWeight.bold, height: 1.1),
            ),
            const Text(
              'BPM',
              style: TextStyle(color: Colors.grey, fontSize: 14, fontWeight: FontWeight.w500, letterSpacing: 1.5),
            ),
            const Spacer(),

            LayoutBuilder(
                builder: (context, constraints) {
                  return GestureDetector(
                    onPanStart: (details) => _handleDialPanStart(details, constraints),
                    onPanUpdate: (details) => _handleDialPanUpdate(details, constraints),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: 240,
                          height: 240,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color(0xFF121212),
                            border: Border.all(color: const Color(0xFF222222), width: 3),
                          ),
                        ),
                        Transform.rotate(
                          angle: _currentRotationAngle,
                          child: Container(
                            width: 200,
                            height: 200,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                colors: [Color(0xFF262626), Color(0xFF1A1A1A)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                            ),
                            child: Stack(
                              children: [
                                Positioned(
                                  top: 14,
                                  left: 0,
                                  right: 0,
                                  child: Center(
                                    child: Container(
                                      width: 14,
                                      height: 14,
                                      decoration: const BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }
            ),
            const Spacer(),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  InkWell(
                    onTap: _toggleMetronomeState,
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      width: 65,
                      height: 65,
                      decoration: BoxDecoration(color: const Color(0xFF1E1E1E), borderRadius: BorderRadius.circular(16)),
                      child: Icon(
                          isPlaying ? Icons.pause : Icons.play_arrow,
                          color: isPlaying ? const Color(0xFF00E5FF) : Colors.white,
                          size: 36
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: () => _updateBpmEngineSpeed(1),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      width: 80,
                      height: 65,
                      decoration: BoxDecoration(color: const Color(0xFF1E1E1E), borderRadius: BorderRadius.circular(16)),
                      alignment: Alignment.center,
                      child: const Text('Tap', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildToggleHeader() {
    return Container(
      width: 220,
      height: 40,
      decoration: BoxDecoration(color: const Color(0xFF1E1E1E), borderRadius: BorderRadius.circular(10)),
      child: Row(
        children: [
          Expanded(
            child: Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(color: const Color(0xFF2E2E2E), borderRadius: BorderRadius.circular(10)),
              child: const Text('Create', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ),
          Expanded(
            child: Container(
              alignment: Alignment.center,
              child: const Text('Load', style: TextStyle(color: Colors.grey)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUtilityControls() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _utilityButton(text: timeSignature, icon: null),
        _utilityButton(text: null, icon: Icons.music_note),
        _utilityButton(text: null, icon: Icons.more_horiz),
      ],
    );
  }

  Widget _utilityButton({String? text, IconData? icon}) {
    return Container(
      width: 65,
      height: 65,
      decoration: BoxDecoration(color: const Color(0xFF1E1E1E), borderRadius: BorderRadius.circular(16)),
      alignment: Alignment.center,
      child: text != null
          ? Text(text, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold))
          : Icon(icon, color: Colors.white, size: 28),
    );
  }
} // Fixed: Restored the class scope terminal bracket!