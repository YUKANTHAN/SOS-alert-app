import 'package:audioplayers/audioplayers.dart';

class SirenService {
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isPlaying = false;

  bool get isPlaying => _isPlaying;

  Future<void> startSiren() async {
    if (_isPlaying) return;
    
    try {
      // Using a loud system sound or a URL to a siren sound
      // For now, we'll try a high-pitched beep-like URL if possible, 
      // but ideally, the user should provide a siren.mp3 in assets.
      // As a robust fallback, we'll use a public URL for a loud siren.
      await _audioPlayer.setReleaseMode(ReleaseMode.loop);
      await _audioPlayer.play(UrlSource('https://www.soundjay.com/buttons/beep-01a.mp3')); // Sound for now
      _isPlaying = true;
    } catch (e) {
      print('Error playing siren: $e');
    }
  }

  Future<void> stopSiren() async {
    await _audioPlayer.stop();
    _isPlaying = false;
  }

  void dispose() {
    _audioPlayer.dispose();
  }
}
