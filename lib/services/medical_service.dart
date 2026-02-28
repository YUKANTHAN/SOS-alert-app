
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class MedicalInfo {
  String bloodType;
  String allergies;
  String medications;
  String conditions;

  MedicalInfo({
    this.bloodType = '',
    this.allergies = '',
    this.medications = '',
    this.conditions = '',
  });

  Map<String, dynamic> toJson() => {
    'bloodType': bloodType,
    'allergies': allergies,
    'medications': medications,
    'conditions': conditions,
  };

  factory MedicalInfo.fromJson(Map<String, dynamic> json) => MedicalInfo(
    bloodType: json['bloodType'] ?? '',
    allergies: json['allergies'] ?? '',
    medications: json['medications'] ?? '',
    conditions: json['conditions'] ?? '',
  );
}

class MedicalService {
  static const String _medicalKey = 'medical_info';

  Future<MedicalInfo> getMedicalInfo() async {
    final prefs = await SharedPreferences.getInstance();
    final String? infoJson = prefs.getString(_medicalKey);
    if (infoJson == null) return MedicalInfo();
    return MedicalInfo.fromJson(jsonDecode(infoJson));
  }

  Future<void> saveMedicalInfo(MedicalInfo info) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_medicalKey, jsonEncode(info.toJson()));
  }
}
