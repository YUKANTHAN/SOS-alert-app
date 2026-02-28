import 'dart:typed_data';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../config.dart';

class AiService {
  late final GenerativeModel _model;
  late final GenerativeModel _visionModel;
  bool _isInitialized = false;

  AiService() {
    _init();
  }

  void _init() async {
    // You should add 'geminiApiKey' to your Config class
    // For now, we'll try to get it, or use a placeholder
    final apiKey = await Config.getGeminiApiKey(); 
    
    if (apiKey.isNotEmpty && apiKey != 'YOUR_GEMINI_API_KEY') {
      _model = GenerativeModel(model: 'gemini-1.5-flash', apiKey: apiKey);
      _visionModel = GenerativeModel(model: 'gemini-1.5-flash', apiKey: apiKey);
      _isInitialized = true;
    }
  }

  /// 1. Voice Trigger Analysis (Mocking detection of keywords in transcribed text)
  Future<bool> detectEmergencyInText(String text) async {
    if (!_isInitialized) {
      // Simulation mode
      return text.toLowerCase().contains('help') || text.toLowerCase().contains('danger');
    }

    final prompt = 'Analyze this text for signs of a life-threatening emergency or a scream. Return "TRUE" if you detect high danger, "FALSE" otherwise. Text: "$text"';
    final content = [Content.text(prompt)];
    final response = await _model.generateContent(content);
    return response.text?.contains('TRUE') ?? false;
  }

  /// 2. Vision Threat Analysis
  Future<String> analyzeThreatInImage(Uint8List imageBytes) async {
    if (!_isInitialized) {
      return "SIMULATION: No weapons or immediate threats detected in your surroundings.";
    }

    final prompt = 'Analyze this image from a women\'s safety app. Look for weapons, attackers, or license plates. Provide a 1-sentence summary of any threat found.';
    final content = [
      Content.multi([
        TextPart(prompt),
        DataPart('image/jpeg', imageBytes),
      ])
    ];
    final response = await _visionModel.generateContent(content);
    return response.text ?? "Analysis failed.";
  }

  /// 3. Safe-Path Routing Advice
  Future<String> getSafeRouteAdvice(String userLocation, List<String> nearbyPlaces) async {
    if (!_isInitialized) {
      return "AI SUGGESTION: Avoid the isolated park route. Use the main road near the 24/7 Pharmacy; it is better lit and has more people.";
    }

    final prompt = 'User is at $userLocation. Nearby are: ${nearbyPlaces.join(", ")}. Which route or place is safest for a lone woman at this hour? Give a quick recommendation.';
    final content = [Content.text(prompt)];
    final response = await _model.generateContent(content);
    return response.text ?? "Unable to provide routing advice.";
  }

  /// 4. Shadow Companion (Conversational AI)
  Future<String> getShadowCompanionResponse(String userMessage) async {
    if (!_isInitialized) {
      return "Don't worry, I'm right here with you on the line. I'm keeping an eye on your location. Just keep walking towards the supermarket.";
    }

    final prompt = 'You are a helpful "Shadow Companion" for a women\'s safety app. Talk to the user as if you are a friend on the phone, keeping them calm and alert. User says: "$userMessage"';
    final content = [Content.text(prompt)];
    final response = await _model.generateContent(content);
    return response.text ?? "I'm with you.";
  }

  /// 5. Evidence Summarization
  Future<String> summarizeEvidence(List<String> logs) async {
    if (!_isInitialized) {
      return "LOG SUMMARY: SOS activated at 22:30. Location: Downtown. User reported being followed by a silver car. Audio recorded 30s of footsteps and rapid breathing.";
    }

    final prompt = 'Summarize these app logs into a concise police report: ${logs.join("\n")}';
    final content = [Content.text(prompt)];
    final response = await _model.generateContent(content);
    return response.text ?? "Summary generation failed.";
  }
}
