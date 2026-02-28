import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config.dart';

class ApiService {
  Future<bool> sendLocation(
    double latitude,
    double longitude,
    String userId,
  ) async {
    final url = Uri.parse(Config.locationEndpoint);
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'userId': userId,
          'latitude': latitude,
          'longitude': longitude,
        }),
      );
      if (response.statusCode == 200) {
        return true;
      } else {
        print('Error sending location: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      print('Error sending location: $e');
      return false;
    }
  }

  Future<bool> sendSos(double latitude, double longitude, String userId) async {
    final url = Uri.parse(Config.sosEndpoint);
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'userId': userId,
          'latitude': latitude,
          'longitude': longitude,
          'message': 'SOS EMERGENCY FROM APP!',
        }),
      );
      if (response.statusCode == 200) {
        return true;
      } else {
        print('Error sending SOS: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      print('Error sending SOS: $e');
      return false;
    }
  }

  Future<bool> sendAnalysis(String filePath, String type, String userId) async {
    final url = Uri.parse('${Config.baseUrl}/api/analyze');
    try {
      // Send minimal metadata. For large files a multipart upload should be used.
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'userId': userId,
          'filePath': filePath,
          'type': type,
          'timestamp': DateTime.now().toIso8601String(),
        }),
      );
      return response.statusCode == 200;
    } catch (e) {
      print('Error sending analysis: $e');
      return false;
    }
  }
}
