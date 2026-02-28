import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class AudioService {
  final _audioRecorder = AudioRecorder();
  String? _currentFilePath;

  Future<void> startRecording() async {
    if (kIsWeb) {
      print('Audio recording not supported on Web (yet).');
      return;
    }

    try {
      if (await _audioRecorder.hasPermission()) {
        final directory = await getApplicationDocumentsDirectory();
        String path =
            '${directory.path}/sos_audio_${DateTime.now().millisecondsSinceEpoch}.m4a';

        await _audioRecorder.start(
          const RecordConfig(encoder: AudioEncoder.aacLc),
          path: path,
        );
        _currentFilePath = path;
      }
    } catch (e) {
      print('Error starting audio recording: $e');
    }
  }

  Future<String?> stopRecording() async {
    if (kIsWeb) return null;

    try {
      if (await _audioRecorder.isRecording()) {
        await _audioRecorder.stop();
        return _currentFilePath;
      }
    } catch (e) {
      print('Error stopping audio: $e');
    }
    return null;
  }
}
