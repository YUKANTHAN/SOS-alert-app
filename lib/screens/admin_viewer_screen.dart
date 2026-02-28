import 'package:flutter/material.dart';
import '../services/recording_service.dart';
import 'package:video_player/video_player.dart';
import 'dart:io';

class AdminViewerScreen extends StatefulWidget {
  const AdminViewerScreen({super.key});

  @override
  State<AdminViewerScreen> createState() => _AdminViewerScreenState();
}

class _AdminViewerScreenState extends State<AdminViewerScreen> {
  List<Map<String, dynamic>> _items = [];
  VideoPlayerController? _player;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final recs = await RecordingService.getRecordings();
    setState(() => _items = recs.reversed.toList());
  }

  Future<void> _play(String path) async {
    _player?.dispose();
    _player = VideoPlayerController.file(File(path));
    try {
      await _player!.initialize();
      await _player!.play();
      setState(() {});
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Cannot play file: $e')));
    }
  }

  @override
  void dispose() {
    _player?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Recordings')),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: _items.length,
              itemBuilder: (ctx, i) {
                final it = _items[i];
                return ListTile(
                  title: Text('${it['type'].toString().toUpperCase()}'),
                  subtitle: Text(it['timestamp'] ?? ''),
                  trailing: IconButton(
                    icon: const Icon(Icons.play_arrow),
                    onPressed: () => _play(it['path']),
                  ),
                );
              },
            ),
          ),
          if (_player != null && _player!.value.isInitialized)
            SizedBox(
              height: 220,
              child: AspectRatio(
                aspectRatio: _player!.value.aspectRatio,
                child: VideoPlayer(_player!),
              ),
            ),
        ],
      ),
    );
  }
}
