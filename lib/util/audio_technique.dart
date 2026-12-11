import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

class AudioTechnique {
  final AudioPlayer _player = AudioPlayer();

  /// Plays the course published chime using the native platform Audio API
  Future<void> playPublishDing() async {
    try {
      await _player.stop();
      final byteData = await rootBundle.load('lib/assets/audio/completion.mp3');
      await _player.play(BytesSource(byteData.buffer.asUint8List()));
    } catch (e) {
      // Fails safely if audio cannot play
    }
  }


  void dispose() {
    _player.dispose();
  }
}
