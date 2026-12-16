import 'package:just_audio/just_audio.dart';

/// Plays the built-in mechanical sound effects (key click, tuning scrub).
class SoundFx {
  SoundFx._();
  static final SoundFx instance = SoundFx._();

  AudioPlayer? _clickPlayer;
  AudioPlayer? _tuningPlayer;
  bool _ready = false;

  Future<void> init() async {
    if (_ready) return;
    try {
      _clickPlayer = AudioPlayer();
      _tuningPlayer = AudioPlayer();
      await _clickPlayer!.setAsset('assets/sounds/click.wav');
      await _tuningPlayer!.setAsset('assets/sounds/tuning.wav');
      await _clickPlayer!.setVolume(0.85);
      await _tuningPlayer!.setVolume(0.7);
      _ready = true;
    } catch (_) {
      // Sound effects are decorative; never block startup.
      _ready = false;
    }
  }

  void playClick() => _play(_clickPlayer);

  void playTuning() => _play(_tuningPlayer);

  void _play(AudioPlayer? player) {
    if (!_ready || player == null) return;
    player.seek(Duration.zero).then((_) => player.play()).catchError((_) {});
  }
}
