import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class CommunityReport {
  final String id;
  final String title;
  final String description;
  final double latitude;
  final double longitude;
  final String type; // 'harassment', 'poor_lighting', 'suspicious_activity', 'other'
  final DateTime timestamp;
  final int upvotes;

  CommunityReport({
    required this.id,
    required this.title,
    required this.description,
    required this.latitude,
    required this.longitude,
    required this.type,
    required this.timestamp,
    this.upvotes = 0,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'latitude': latitude,
    'longitude': longitude,
    'type': type,
    'timestamp': timestamp.toIso8601String(),
    'upvotes': upvotes,
  };

  factory CommunityReport.fromJson(Map<String, dynamic> json) => CommunityReport(
    id: json['id'],
    title: json['title'],
    description: json['description'],
    latitude: json['latitude'],
    longitude: json['longitude'],
    type: json['type'],
    timestamp: DateTime.parse(json['timestamp']),
    upvotes: json['upvotes'] ?? 0,
  );
}

class CommunityService {
  static const String _storageKey = 'community_reports';

  Future<void> saveReport(CommunityReport report) async {
    final prefs = await SharedPreferences.getInstance();
    final reportsJson = prefs.getStringList(_storageKey) ?? [];
    reportsJson.add(jsonEncode(report.toJson()));
    await prefs.setStringList(_storageKey, reportsJson);
  }

  Future<List<CommunityReport>> getReports() async {
    final prefs = await SharedPreferences.getInstance();
    final reportsJson = prefs.getStringList(_storageKey) ?? [];
    
    // Add some default mocked data if empty for demonstration
    if (reportsJson.isEmpty) {
      final mockReports = [
        CommunityReport(
          id: '1',
          title: 'Poor Lighting',
          description: 'Street lights are broken here. Very dark at night.',
          latitude: 12.9716,
          longitude: 77.5946,
          type: 'poor_lighting',
          timestamp: DateTime.now().subtract(const Duration(days: 1)),
          upvotes: 5,
        ),
        CommunityReport(
          id: '2',
          title: 'Suspicious Activity',
          description: 'Group of people loitering and passing comments.',
          latitude: 12.9750,
          longitude: 77.5850,
          type: 'suspicious_activity',
          timestamp: DateTime.now().subtract(const Duration(hours: 5)),
          upvotes: 12,
        ),
      ];
      return mockReports;
    }

    return reportsJson.map((s) => CommunityReport.fromJson(jsonDecode(s))).toList();
  }
}
