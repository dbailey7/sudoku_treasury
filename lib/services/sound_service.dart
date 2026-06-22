import 'dart:math';
import 'package:audioplayers/audioplayers.dart';

class SoundService {
  final AudioPlayer _player = AudioPlayer();
  bool soundOn = true;

  Future<void> playSuccess() async {
    if (!soundOn) return;
    int n = Random().nextInt(15) + 1;
    final name = 'success${n.toString().padLeft(2, '0')}';
    await _player.play(AssetSource('sounds/$name.wav'));
  }

  void dispose() {
    _player.dispose();
  }
}
