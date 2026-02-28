import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class RecordingService {
  static const _key = 'recordings_metadata';

  // metadata: Map with id, type, path, timestamp
  static Future<void> addRecording(Map<String, dynamic> meta) async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_key) ?? [];
    list.add(jsonEncode(meta));
    await prefs.setStringList(_key, list);
  }

  static Future<List<Map<String, dynamic>>> getRecordings() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_key) ?? [];
    return list.map((e) => jsonDecode(e) as Map<String, dynamic>).toList();
  }

  static Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
