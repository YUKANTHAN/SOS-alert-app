import 'package:flutter/foundation.dart'
    show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:shared_preferences/shared_preferences.dart';

class Config {
  // 10.0.2.2 is the localhost for Android Emulator.
  // For iOS Simulator, use 'http://127.0.0.1:3000'
  // For physical device, use your machine's LAN IP, e.g., 'http://192.168.1.5:3000'

  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:3000';
    }
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:3000';
    }
    return 'http://localhost:3000';
  }

  static String get locationEndpoint => '$baseUrl/location';
  static String get sosEndpoint => '$baseUrl/api/sos';

  // Emergency settings with defaults
  static const String defaultPoliceNumber = '+919025188170';
  static const int defaultLocationUpdateFrequencyMinutes = 2;
  static const bool defaultEnableLiveMap = true;
  static const String defaultSosPassword = '1234';
  static const bool defaultSosPasswordEnabled = true;
  static const bool defaultSensorEnabled = true;
  static const double defaultSensorThreshold = 15.0;
  static const bool defaultAiAnalysisEnabled = false;
  static const bool defaultStealthModeEnabled = false;
  static const String defaultStealthPin = '911';
  static const bool defaultWhatsAppEnabled = true;


  // Get saved police number from preferences

  static Future<String> getPoliceNumber() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('police_number') ?? defaultPoliceNumber;
  }

  // Save police number to preferences
  static Future<void> setPoliceNumber(String number) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('police_number', number);
  }

  // Get location update frequency
  static Future<int> getLocationUpdateFrequency() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('location_update_frequency') ??
        defaultLocationUpdateFrequencyMinutes;
  }

  // Save location update frequency
  static Future<void> setLocationUpdateFrequency(int minutes) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('location_update_frequency', minutes);
  }

  // Get live map enabled status
  static Future<bool> getLiveMapEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('live_map_enabled') ?? defaultEnableLiveMap;
  }

  // Save live map enabled status
  static Future<void> setLiveMapEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('live_map_enabled', enabled);
  }

  // Get SOS password enabled status
  static Future<bool> getSosPasswordEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('sos_password_enabled') ?? defaultSosPasswordEnabled;
  }

  // Save SOS password enabled status
  static Future<void> setSosPasswordEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('sos_password_enabled', enabled);
  }

  // Get SOS password
  static Future<String> getSosPassword() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('sos_password') ?? defaultSosPassword;
  }

  // Save SOS password
  static Future<void> setSosPassword(String password) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('sos_password', password);
  }

  // Sensor enabled
  static Future<bool> getSensorEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('sensor_enabled') ?? defaultSensorEnabled;
  }

  static Future<void> setSensorEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('sensor_enabled', enabled);
  }

  // Sensor threshold
  static Future<double> getSensorThreshold() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble('sensor_threshold') ?? defaultSensorThreshold;
  }

  static Future<void> setSensorThreshold(double threshold) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('sensor_threshold', threshold);
  }

  // AI analysis toggle
  static Future<bool> getAiAnalysisEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('ai_analysis_enabled') ?? defaultAiAnalysisEnabled;
  }

  static Future<void> setAiAnalysisEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('ai_analysis_enabled', enabled);
  }

  static Future<String> getGeminiApiKey() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('gemini_api_key') ?? 'YOUR_GEMINI_API_KEY';
  }

  static Future<void> setGeminiApiKey(String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('gemini_api_key', key);
  }

  // Stealth Mode toggle
  static Future<bool> getStealthModeEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('stealth_mode_enabled') ?? defaultStealthModeEnabled;
  }

  static Future<void> setStealthModeEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('stealth_mode_enabled', enabled);
  }

  // Stealth PIN
  static Future<String> getStealthPin() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('stealth_pin') ?? defaultStealthPin;
  }

  static Future<void> setStealthPin(String pin) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('stealth_pin', pin);
  }

  static Future<bool> getWhatsAppEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('whatsapp_enabled') ?? defaultWhatsAppEnabled;
  }

  static Future<void> setWhatsAppEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('whatsapp_enabled', enabled);
  }
}



