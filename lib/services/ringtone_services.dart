import 'package:audioplayers/audioplayers.dart';


class RingToneServices {
  static final RingToneServices _instance = RingToneServices._internal();
  factory RingToneServices() => _instance;
  RingToneServices._internal();

  final AudioPlayer _player = AudioPlayer();
  bool _isPlaying = false;

  bool get isPlaying => _isPlaying;

  Future<void> playRingTone() async {
    if (_isPlaying) return;
    await _player.setReleaseMode(ReleaseMode.loop);
    await _player.setVolume(1.0);
    await _player.play(AssetSource("sound/ringtone.mp3"));
    _isPlaying = true;
  }

  Future<void> stopRingTone() async {
    if (!_isPlaying) return;
    await _player.stop();
    _isPlaying = false;
  }

  void dispose() {
    _player.dispose();
  }
}
