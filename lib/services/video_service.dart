import 'dart:async';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:camera/camera.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

class VideoService {
  CameraController? _controller;
  XFile? _currentFile;

  Future<void> init() async {
    if (kIsWeb) return; // camera plugin works differently on web
    try {
      final cameras = await availableCameras();
      if (cameras.isNotEmpty) {
        _controller = CameraController(
          cameras.first,
          ResolutionPreset.medium,
          enableAudio: true,
        );
        await _controller!.initialize();
      }
    } catch (_) {
      // ignore - defensive
    }
  }

  Future<String?> startRecording() async {
    if (_controller == null || !_controller!.value.isInitialized) {
      await init();
      if (_controller == null || !_controller!.value.isInitialized) return null;
    }

    try {
      final dir = await getApplicationDocumentsDirectory();
      final filePath = p.join(
        dir.path,
        'video_${DateTime.now().millisecondsSinceEpoch}.mp4',
      );
      await _controller!.startVideoRecording();
      return filePath; // we will call stopRecording to get actual file
    } catch (_) {
      return null;
    }
  }

  Future<String?> stopRecording() async {
    if (_controller == null || !_controller!.value.isRecordingVideo)
      return null;
    try {
      _currentFile = await _controller!.stopVideoRecording();
      return _currentFile?.path;
    } catch (_) {
      return null;
    }
  }

  void dispose() {
    _controller?.dispose();
  }
}
