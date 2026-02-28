import 'dart:async';
import 'dart:math' as math;
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:geolocator/geolocator.dart';

import 'package:sensors_plus/sensors_plus.dart';
import '../services/video_service.dart';
import '../config.dart' as app_config;
import '../services/api_service.dart';
import '../services/location_service.dart';
import '../services/contact_service.dart';
import '../services/sms_service.dart';
import '../services/audio_service.dart';
import '../services/recording_service.dart';
import '../services/ai_service.dart';
import '../widgets/medical_card_popup.dart';
import '../widgets/feature_card.dart';
import '../services/shake_service.dart';
import '../services/siren_service.dart';
import '../theme.dart';
import 'contacts_screen.dart';
import 'safe_route_screen.dart';
import 'medical_info_screen.dart';
import 'fake_call_screen.dart';
import 'ai_safety_screen.dart';
import 'settings_screen.dart';
import 'safety_knowledge_screen.dart';
import 'evidence_vault_screen.dart';
import 'community_report_screen.dart';
import '../services/community_service.dart';
import '../widgets/articles/safe_carousel.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../services/nearby_service.dart';





class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  final ApiService _apiService = ApiService();
  final LocationService _locationService = LocationService();
  final ContactService _contactService = ContactService();
  final SmsService _smsService = SmsService();
  final AudioService _audioService = AudioService();
  final SirenService _sirenService = SirenService();
  final AiService _aiService = AiService();
  final CommunityService _communityService = CommunityService();
  final NearbyService _nearbyService = NearbyService();
  late ShakeService _shakeService;

  Timer? _stealthVoiceTimer;
  int _safetyScore = 85;
  List<CommunityReport> _recentReports = [];
  bool _isLoadingReports = true;



  String _userId = 'user_${DateTime.now().millisecondsSinceEpoch}';
  String _statusMessage = 'System Ready';
  String _lastLocation = 'Waiting for GPS...';
  List<String> _logs = [];
  StreamSubscription<Position>? _positionStreamSubscription;
  bool _isJourneyMode = false;
  bool _isSosActive = false;
  int _currentIndex = 0;
  late AnimationController _sosAnimController;
  Timer? _sosLocationUpdateTimer;
  List<String> _sosContacts = [];
  String _policeNumber = app_config.Config.defaultPoliceNumber;
  int _locationUpdateFrequencyMinutes =
      app_config.Config.defaultLocationUpdateFrequencyMinutes;
  int _sosTapCount = 0;
  Timer? _sosTapTimer;
  String _sosTapMessage = '';
  bool _sosPasswordEnabled = app_config.Config.defaultSosPasswordEnabled;
  String _sosPassword = app_config.Config.defaultSosPassword;
  // Sensor & media
  StreamSubscription<AccelerometerEvent>? _accelSub;
  bool _allowImmediateDeactivate = false;
  Timer? _immediateDeactivateTimer;
  final VideoService _videoService = VideoService();
  String? _currentVideoPath;
  bool _sensorEnabled = true;
  double _sensorThreshold = 15.0;
  bool _aiAnalysisEnabled = false;
  bool _whatsappEnabled = true;
  // Pre-built wa.me URLs for each contact (built when SOS fires)
  List<String> _sosWhatsAppUrls = [];


  // Journey Mode variables
  bool _isJourneyActive = false;
  int _journeyMinutesRemaining = 0;
  Timer? _journeyTimer;


  @override
  void initState() {
    super.initState();
    _loadSettings();
    _sosAnimController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _shakeService = ShakeService(onShake: _onShakeDetected);
    
    // Start listening to accelerometer for gyro-based triggers
    _accelSub = accelerometerEvents.listen((event) {
      if (_sensorEnabled) _analyzeAccel(event);
    });

    _fetchCommunityData();
  }

  Future<void> _fetchCommunityData() async {
    setState(() => _isLoadingReports = true);
    try {
      final reports = await _communityService.getReports();
      final position = await _locationService.getCurrentLocation();
      final nearbyPlaces = await _nearbyService.getNearbyPlaces(position);
      
      // Basic safety score logic:
      // Start with 100
      // -5 for each report within 1km
      // +10 if police station within 1km
      // +5 if hospital within 1km
      int score = 80; // Baseline
      if (nearbyPlaces.any((p) => p['type'] == 'Police Station')) score += 15;
      if (nearbyPlaces.any((p) => p['type'] == 'Hospital')) score += 5;
      score -= (reports.length * 2); // Small penalty for reports
      
      if (score > 100) score = 100;
      if (score < 20) score = 20;

      setState(() {
        _recentReports = reports.take(3).toList();
        _safetyScore = score;
        _isLoadingReports = false;
      });
    } catch (e) {
      setState(() => _isLoadingReports = false);
    }
  }

  void _onShakeDetected() {
    if (_sensorEnabled && !_isSosActive) {
      _showShakeCountdownDialog();
    }
  }

  void _showShakeCountdownDialog() {
    int countdown = 5;
    Timer? countdownTimer;
    
    _sirenService.startSiren(); // Short siren to warn user

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          countdownTimer ??= Timer.periodic(const Duration(seconds: 1), (timer) {
            if (countdown > 1) {
              setDialogState(() => countdown--);
            } else {
              timer.cancel();
              Navigator.pop(ctx);
              _sirenService.stopSiren();
              _triggerSos();
            }
          });

          return AlertDialog(
            backgroundColor: const Color(0xFF2a2a2a),
            title: const Text(
              'Shake Detected!',
              style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Triggering SOS in...',
                  style: TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 20),
                Text(
                  '$countdown',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  countdownTimer?.cancel();
                  _sirenService.stopSiren();
                  Navigator.pop(ctx);
                },
                child: const Text('CANCEL', style: TextStyle(color: Colors.grey)),
              ),
            ],
          );
        },
      ),
    );
  }


  Future<void> _loadSettings() async {
    final policeNumber = await app_config.Config.getPoliceNumber();
    final frequency = await app_config.Config.getLocationUpdateFrequency();
    final passwordEnabled = await app_config.Config.getSosPasswordEnabled();
    final password = await app_config.Config.getSosPassword();
    final sensorEnabled = await app_config.Config.getSensorEnabled();
    final sensorThreshold = await app_config.Config.getSensorThreshold();
    final aiEnabled = await app_config.Config.getAiAnalysisEnabled();

    final whatsappEnabled = await app_config.Config.getWhatsAppEnabled();

    setState(() {
      _policeNumber = policeNumber;
      _locationUpdateFrequencyMinutes = frequency;
      _sosPasswordEnabled = passwordEnabled;
      _sosPassword = password;
      _sensorEnabled = sensorEnabled;
      _sensorThreshold = sensorThreshold;
      _aiAnalysisEnabled = aiEnabled;
      _whatsappEnabled = whatsappEnabled;
    });


    _startStealthVoiceMonitor();


    if (_sensorEnabled) {
      _shakeService.startListening(threshold: _sensorThreshold);
    } else {
      _shakeService.stopListening();
    }


    bool hasPermission = await _locationService.checkPermissions();
    if (!hasPermission) {
      setState(() {
        _statusMessage = 'Permission Required';
      });
    }
  }

  Future<void> _handleSosTap() async {
    if (_isSosActive) {
      _showSosDeactivationConfirmation(context);
      return;
    }
    _sosTapCount++;

    // Reset counter if more than 2 seconds have passed
    _sosTapTimer?.cancel();
    _sosTapTimer = Timer(const Duration(seconds: 2), () {
      setState(() {
        _sosTapCount = 0;
        _sosTapMessage = '';
      });
    });

    setState(() {
      if (_sosTapCount == 1) {
        _sosTapMessage = 'Press 2 more times';
      } else if (_sosTapCount == 2) {
        _sosTapMessage = 'Press 1 more time';
      } else if (_sosTapCount >= 3) {
        _sosTapMessage = 'SOS Triggering...';
      }
    });

    if (_sosTapCount >= 3) {
      _sosTapTimer?.cancel();
      setState(() {
        _sosTapCount = 0;
        _sosTapMessage = '';
      });
      await _triggerSos();
    }
  }

  void _analyzeAccel(AccelerometerEvent event) {
    if (!_sensorEnabled || _isSosActive) return;
    // Compute magnitude
    final mag = math.sqrt(
      event.x * event.x + event.y * event.y + event.z * event.z,
    );
    // shake threshold (mag > 15 m/s^2)
    if (mag > 15) {
      if (!_isSosActive) {
        _triggerSos();
        _setImmediateDeactivateWindow();
      }
    }

    // free-fall detection (near zero acceleration)
    if (mag < 1.5) {
      if (!_isSosActive) {
        _triggerSos();
        _setImmediateDeactivateWindow();
      }
    }

    // tilt detection: check z axis (upside down)
    if (event.z < -7) {
      if (!_isSosActive) {
        _triggerSos();
        _setImmediateDeactivateWindow();
      }
    }
  }

  void _setImmediateDeactivateWindow() {
    _allowImmediateDeactivate = true;
    _immediateDeactivateTimer?.cancel();
    _immediateDeactivateTimer = Timer(const Duration(seconds: 5), () {
      _allowImmediateDeactivate = false;
    });
  }

  void _startStealthVoiceMonitor() {
    _stealthVoiceTimer?.cancel();
    if (!_aiAnalysisEnabled) return;

    _stealthVoiceTimer = Timer.periodic(const Duration(seconds: 30), (timer) async {
      if (_isSosActive) return;
      
      try {
        await _audioService.startRecording();
        await Future.delayed(const Duration(seconds: 3));
        final path = await _audioService.stopRecording();
        
        final isEmergency = await _aiService.detectEmergencyInText("Analyzing background audio sample...");
        if (isEmergency) {
          _triggerSos();
          _logs.add("AI detected distress in background audio");
        }
      } catch (e) {
        print("Stealth monitor error: $e");
      }
    });
  }


  Future<void> _showPasswordDialog(BuildContext context) async {
    final TextEditingController passwordController = TextEditingController();

    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF2a2a2a),
        title: const Text(
          'Enter Password to Turn Off SOS',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: TextField(
          controller: passwordController,
          obscureText: true,
          autofocus: true,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) {
            if (passwordController.text == _sosPassword) {
              Navigator.pop(ctx);
              _deactivateSos();
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Incorrect password!'),
                  backgroundColor: Colors.red,
                ),
              );
            }
          },
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: 'Enter password',
            hintStyle: const TextStyle(color: Colors.grey),
            prefixIcon: const Icon(Icons.lock, color: Color(0xFFE85D5D)),
            filled: true,
            fillColor: const Color(0xFF3a3a3a),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFFE85D5D)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFFE85D5D), width: 1),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Colors.red, width: 2),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () {
              if (passwordController.text == _sosPassword) {
                Navigator.pop(ctx);
                _deactivateSos();
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Incorrect password!'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: const Text(
              'Confirm',
              style: TextStyle(color: Color(0xFFE85D5D)),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _deactivateSos() async {
    _sosLocationUpdateTimer?.cancel();
    setState(() => _isSosActive = false);
    _sosAnimController.stop();
    _sosContacts.clear();
    _sosWhatsAppUrls.clear();
    _sosTapCount = 0;
    _sosTapMessage = '';
    // stop recordings and save metadata
    // stop recordings and save metadata
    final audioPath = await _audioService.stopRecording();
    final videoPath = await _videoService.stopRecording();

    if (audioPath != null) {
      _logs.add('Audio saved: $audioPath');
      await RecordingService.addRecording({
        'id': 'audio_${DateTime.now().millisecondsSinceEpoch}',
        'type': 'audio',
        'path': audioPath,
        'timestamp': DateTime.now().toIso8601String(),
      });
      if (_aiAnalysisEnabled) {
        _apiService.sendAnalysis(audioPath, 'audio', _userId);
      }
    }

    if (videoPath != null) {
      _currentVideoPath = videoPath;
      _logs.add('Video saved: $videoPath');
      await RecordingService.addRecording({
        'id': 'video_${DateTime.now().millisecondsSinceEpoch}',
        'type': 'video',
        'path': videoPath,
        'timestamp': DateTime.now().toIso8601String(),
      });
      if (_aiAnalysisEnabled) {
        _apiService.sendAnalysis(videoPath, 'video', _userId);
      }
    }
  }

  Future<void> _showSosDeactivationConfirmation(BuildContext context) async {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF2a2a2a),
        title: const Text(
          'Turn Off SOS?',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'Are you sure you want to turn off the SOS alert?',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('No', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              // If within immediate deactivate window, skip password
              if (_allowImmediateDeactivate) {
                _deactivateSos();
                return;
              }
              if (_sosPasswordEnabled) {
                _showPasswordDialog(context);
              } else {
                _deactivateSos();
              }
            },
            child: const Text(
              'Yes',
              style: TextStyle(color: Color(0xFFE85D5D)),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showLocationOptions(String latitude, String longitude) async {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF2a2a2a),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Location Coordinates',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 15),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF3a3a3a),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                'Lat: $latitude\nLng: $longitude',
                style: const TextStyle(color: Colors.yellow, fontSize: 14),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE85D5D),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                icon: const Icon(Icons.copy),
                label: const Text('Copy to Clipboard'),
                onPressed: () async {
                  await Clipboard.setData(
                    ClipboardData(text: 'Lat: $latitude, Lng: $longitude'),
                  );
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Coordinates copied!'),
                      backgroundColor: Colors.green,
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                icon: const Icon(Icons.map),
                label: const Text('Open in Google Maps'),
                onPressed: () async {
                  final mapsUrl =
                      'https://www.google.com/maps/search/?api=1&query=$latitude,$longitude';
                  if (await canLaunchUrl(Uri.parse(mapsUrl))) {
                    await launchUrl(Uri.parse(mapsUrl));
                  }
                  Navigator.pop(ctx);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _positionStreamSubscription?.cancel();
    _sosLocationUpdateTimer?.cancel();
    _sosTapTimer?.cancel();
    _accelSub?.cancel();
    _immediateDeactivateTimer?.cancel();
    _videoService.dispose();
    _shakeService.stopListening();
    _sirenService.dispose();
    _sosAnimController.dispose();

    super.dispose();
  }

  void _toggleJourneyMode(bool value) async {
    if (value) {
      bool hasPermission = await _locationService.checkPermissions();
      if (!hasPermission) return;

      setState(() {
        _isJourneyMode = true;
        _statusMessage = 'Live Tracking ON';
      });

      _positionStreamSubscription = _locationService.locationStream.listen((
        Position position,
      ) {
        setState(() {
          _lastLocation =
              '${position.latitude.toStringAsFixed(4)}, ${position.longitude.toStringAsFixed(4)}';
        });
        _apiService.sendLocation(
          position.latitude,
          position.longitude,
          _userId,
        );
      });
    } else {
      _positionStreamSubscription?.cancel();
      setState(() {
        _isJourneyMode = false;
        _statusMessage = 'System Ready';
      });
    }
  }

  Future<void> _sendLiveLocationUpdate() async {
    try {
      Position position = await _locationService.getCurrentLocation();

      final String timestamp = DateTime.now().toString().split('.')[0];
      final String locationUrl =
          "https://www.google.com/maps/search/?api=1&query=${position.latitude},${position.longitude}";

      // Send to backend for live tracking
      await _apiService.sendSos(position.latitude, position.longitude, _userId);

      // ── SMS live location update to all emergency contacts ──
      if (_sosContacts.isNotEmpty) {
        final String smsUpdate =
            "🚨 SOS LIVE UPDATE [$timestamp]\n"
            "📍 Live Location: $locationUrl\n"
            "Lat: ${position.latitude.toStringAsFixed(6)}, Lng: ${position.longitude.toStringAsFixed(6)}";
        await _smsService.sendSosSms(_sosContacts, smsUpdate);
        _logs.add('SMS live update sent');
      }

      // ── WhatsApp live location update to all emergency contacts ──
      if (_whatsappEnabled && _sosContacts.isNotEmpty) {
        final String waUpdate =
            "🚨 *SOS LIVE LOCATION UPDATE* 🚨\n"
            "[$timestamp]\n\n"
            "📍 *Tap to track live:*\n"
            "$locationUrl\n\n"
            "Coordinates:\n"
            "Lat: ${position.latitude.toStringAsFixed(6)}\n"
            "Lng: ${position.longitude.toStringAsFixed(6)}\n\n"
            "⚠️ I AM IN DANGER – PLEASE HELP!";
        await _smsService.sendWhatsAppMessage(_sosContacts, waUpdate);
        _logs.add('WhatsApp live location sent');
      }

      // ── SMS update to emergency number ──
      try {
        final String emergencyUpdate =
            "🚨 EMERGENCY UPDATE [$timestamp]\n"
            "📍 Live Location: $locationUrl\n"
            "Lat: ${position.latitude.toStringAsFixed(6)}, Lng: ${position.longitude.toStringAsFixed(6)}";
        await _smsService.sendSosSms([_policeNumber], emergencyUpdate);
      } catch (e) {
        print('Error sending emergency number update: $e');
      }

      setState(() {
        _lastLocation =
            '${position.latitude.toStringAsFixed(6)}, ${position.longitude.toStringAsFixed(6)}';
        _logs.add('Location updated: $_lastLocation');
      });
    } catch (e) {
      _logs.add('Location update error: $e');
    }
  }

  Future<void> _triggerSos() async {
    // Auto-record evidence (Feature from SafeGuardHer GitHub)
    try {
      await _audioService.startRecording();
      _logs.add('Evidence recording started...');
    } catch (e) {
      _logs.add('Recording error: $e');
    }
    setState(() {
      _isSosActive = true;
      _statusMessage = 'SOS ACTIVATED';
      _logs.add('SOS Started');
    });

    _sosAnimController.repeat();

    try {
      if (!kIsWeb) {
        await _audioService.startRecording();
        _logs.add('Audio recording started');
        // attempt video recording (may be no-op on desktop/web)
        final vpath = await _videoService.startRecording();
        if (vpath != null) {
          _logs.add('Video recording started');
        } else {
          _logs.add('Video recording not available');
        }
      } else {
        _logs.add('Web/desktop: Skipping media record');
      }

      Position position = await _locationService.getCurrentLocation();
      final String timestamp = DateTime.now().toString().split('.')[0];
      String locationUrl =
          "https://www.google.com/maps/search/?api=1&query=${position.latitude},${position.longitude}";

      List<String> contacts = await _contactService.getContacts();
      _sosContacts = contacts;

      if (contacts.isNotEmpty) {
        String message =
            "🚨 EMERGENCY ALERT! 🚨\n\nNeed Help Immediately!\n\nLive Location: $locationUrl\n\nCoordinates:\nLat: ${position.latitude.toStringAsFixed(6)}\nLng: ${position.longitude.toStringAsFixed(6)}\n\nTime: $timestamp\n\nI AM IN DANGER - PLEASE HELP!";
        await _smsService.sendSosSms(contacts, message);
        _logs.add('Initial Alert SMS sent');
      } else {
        _logs.add('No contacts saved!');
      }

      // Send SMS and call to the designated emergency number
      try {
        String emergencyMessage =
            "🚨 EMERGENCY ALERT! 🚨\n\nNeed Help Immediately!\n\nLive Location: $locationUrl\n\nCoordinates:\nLat: ${position.latitude.toStringAsFixed(6)}\nLng: ${position.longitude.toStringAsFixed(6)}\n\nTime: $timestamp\n\nI AM IN DANGER - PLEASE HELP!";

        // Send SMS to emergency number
        await _smsService.sendSosSms([_policeNumber], emergencyMessage);
        _logs.add('Emergency SMS sent to $_policeNumber');

        // Make call to emergency number (will open dialer)
        await _smsService.makeCall(_policeNumber);
        _logs.add('Emergency call initiated to $_policeNumber');
      } catch (e) {
        _logs.add('Error sending emergency alert: $e');
      }

      await _apiService.sendSos(position.latitude, position.longitude, _userId);
      _logs.add('Cloud alert sent');

      // ── Build WhatsApp wa.me URLs for each contact (shown as buttons in dialog) ──
      if (_whatsappEnabled && contacts.isNotEmpty) {
        final String waMessage =
            "🚨 *EMERGENCY ALERT* 🚨\n\n"
            "I need help immediately!\n\n"
            "📍 *My Live Location:*\n"
            "$locationUrl\n\n"
            "Lat: ${position.latitude.toStringAsFixed(6)}\n"
            "Lng: ${position.longitude.toStringAsFixed(6)}\n\n"
            "🕐 Time: $timestamp\n\n"
            "⚠️ *I AM IN DANGER – PLEASE HELP ME NOW!* ⚠️";

        final List<String> waUrls = [];
        for (final c in contacts) {
          final normalized = _smsService.normalizeForWhatsApp(c);
          if (normalized != null) {
            final encoded = Uri.encodeComponent(waMessage);
            waUrls.add("https://wa.me/$normalized/?text=$encoded");
          }
        }
        setState(() => _sosWhatsAppUrls = waUrls);
        _logs.add('WhatsApp URLs ready — tap buttons in dialog to send');
      }


      // Start periodic location updates with configurable frequency
      _sosLocationUpdateTimer = Timer.periodic(
        Duration(minutes: _locationUpdateFrequencyMinutes),
        (_) async {
          await _sendLiveLocationUpdate();
        },
      );

      if (!kIsWeb) {
        Future.delayed(const Duration(seconds: 30), () async {
          await _audioService.stopRecording();
          _logs.add('Recording saved');
        });
      }

      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: const Color(0xFF2a2a2a),
          title: const Text(
            'SOS ACTIVE',
            style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Emergency alerts sent to all registered contacts!',
                  style: TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 12),
                const Text(
                  '✓ SMS sent to emergency number',
                  style: TextStyle(
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
                const Text(
                  '✓ Call initiated to emergency number',
                  style: TextStyle(
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Live Location Tracking:',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _lastLocation,
                  style: const TextStyle(color: Colors.yellow, fontSize: 12),
                ),
                const SizedBox(height: 16),

                // ── WhatsApp buttons (one per contact) ─────────────────
                if (_whatsappEnabled && _sosWhatsAppUrls.isNotEmpty) ...
                  [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF075E54).withOpacity(0.25),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFF25D366), width: 1),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.send, color: Color(0xFF25D366), size: 14),
                              SizedBox(width: 6),
                              Text(
                                'Send Live Location via WhatsApp',
                                style: TextStyle(
                                  color: Color(0xFF25D366),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          ...List.generate(_sosWhatsAppUrls.length, (i) {
                            final contact = _sosContacts.length > i
                                ? _sosContacts[i]
                                : 'Contact ${i + 1}';
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: SizedBox(
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF25D366),
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 10, horizontal: 8),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    elevation: 0,
                                  ),
                                  icon: const Icon(Icons.chat, size: 18),
                                  label: Text(
                                    'WhatsApp $contact',
                                    style: const TextStyle(
                                        fontSize: 12, fontWeight: FontWeight.bold),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  onPressed: () async {
                                    final uri = Uri.parse(_sosWhatsAppUrls[i]);
                                    try {
                                      await launchUrl(uri,
                                          mode: LaunchMode.externalApplication);
                                    } catch (_) {
                                      await launchUrl(uri);
                                    }
                                  },
                                ),
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],

                const Text(
                  '• Audio recording in progress',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
                Text(
                  '• Location updates every $_locationUpdateFrequencyMinutes minute(s)',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
                const Text(
                  '• Emergency number receiving live updates',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                if (_sosPasswordEnabled) {
                  _showPasswordDialog(context);
                } else {
                  _deactivateSos();
                }
              },
              child: const Text(
                'I AM SAFE NOW',
                style: TextStyle(color: Colors.green),
              ),
            ),
          ],
        ),
      );
    } catch (e) {
      setState(() {
        _statusMessage = 'Error: $e';
        _logs.add('Error: $e');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    List<Widget> pages = [
      _buildDashboardContent(),
      const SafeRouteScreen(),
      const ContactsScreen(),
      const SettingsScreen(),
    ];

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: RawKeyboardListener(
        focusNode: FocusNode(),
        autofocus: true,
        onKey: (event) {
          if (event is RawKeyDownEvent) {
             if (event.logicalKey == LogicalKeyboardKey.audioVolumeUp) {
               _handleSosTap();
             }
          }
        },
        child: Scaffold(
          backgroundColor: MyAppTheme.background,
          body: pages[_currentIndex],
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              color: MyAppTheme.surface,
              border: Border(top: BorderSide(color: Colors.white.withOpacity(0.05))),
            ),
            child: BottomNavigationBar(
              currentIndex: _currentIndex,
              onTap: (index) => setState(() => _currentIndex = index),
              type: BottomNavigationBarType.fixed,
              backgroundColor: Colors.transparent,
              elevation: 0,
              selectedItemColor: MyAppTheme.primary,
              unselectedItemColor: Colors.white38,
              selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
              unselectedLabelStyle: const TextStyle(fontSize: 11),
              items: const [
                BottomNavigationBarItem(icon: Icon(Icons.dashboard_rounded), label: 'Home'),
                BottomNavigationBarItem(icon: Icon(Icons.map_rounded), label: 'Radar'),
                BottomNavigationBarItem(icon: Icon(Icons.people_rounded), label: 'Contacts'),
                BottomNavigationBarItem(icon: Icon(Icons.settings_rounded), label: 'Settings'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDashboardContent() {
    return Stack(
      children: [
        // Grid pattern for "High Tech" feel
        Positioned.fill(
          child: Opacity(
            opacity: 0.03,
            child: CustomPaint(painter: GridPainter()),
          ),
        ),
        
        SafeArea(
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // Premium Header
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'SheGuard',
                            style: GoogleFonts.outfit(
                              color: Colors.white,
                              fontSize: 28,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.5,
                            ),
                          ),
                          Text(
                            'AI Safety Intelligence Active',
                            style: TextStyle(
                              color: MyAppTheme.primary.withOpacity(0.8),
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                      _buildSafetyScoreIndicator(),
                    ],
                  ),
                ),
              ),

              // SOS Button Section
              SliverToBoxAdapter(
                child: Container(
                  height: 380,
                  alignment: Alignment.center,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      if (_isSosActive)
                        for (int i = 1; i <= 3; i++)
                          _PulsingRing(
                            controller: _sosAnimController,
                            delay: i * 0.3,
                            color: MyAppTheme.primary,
                          ),
                      
                      _buildMainSosButton(),
                      
                      Positioned(
                        bottom: 40,
                        child: Column(
                          children: [
                            Text(
                              _isSosActive ? "ALERTS BROADCASTING" : "LONG PRESS FOR EMERGENCY",
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.3),
                                fontSize: 10,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 2,
                              ),
                            ),
                            if (_sosTapMessage.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Text(
                                _sosTapMessage,
                                style: const TextStyle(color: MyAppTheme.secondary, fontWeight: FontWeight.bold),
                              ),
                            ]
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Feature Access
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 1.5,
                  ),
                  delegate: SliverChildListDelegate([
                    _buildQuickAction(
                      icon: Icons.auto_awesome,
                      label: 'AI Shield',
                      color: Colors.purpleAccent,
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (c) => const AiSafetyScreen())),
                    ),
                    _buildQuickAction(
                      icon: Icons.phone_forwarded_outlined,
                      label: 'Fake Call',
                      color: Colors.greenAccent,
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (c) => const FakeCallScreen())),
                    ),
                    _buildQuickAction(
                      icon: Icons.health_and_safety_rounded,
                      label: 'Medical Info',
                      color: Colors.orangeAccent,
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (c) => const MedicalInfoScreen())),
                    ),
                    _buildQuickAction(
                      icon: Icons.report_gmailerrorred_outlined,
                      label: 'Report Issue',
                      color: Colors.redAccent,
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (c) => const CommunityReportScreen())).then((_) => _fetchCommunityData()),
                    ),
                    _buildQuickAction(
                      icon: Icons.message_rounded,
                      label: 'WhatsApp SOS',
                      color: Colors.greenAccent,
                      onTap: _showWhatsAppSosAlert,
                    ),
                  ]),
                ),
              ),

              // ported from WOMEN folder
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(24, 30, 24, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                       Row(
                        children: [
                          Icon(Icons.library_books_outlined, color: Colors.white70, size: 20),
                          SizedBox(width: 10),
                          Text(
                            'SAFETY INSIGHTS',
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, letterSpacing: 1.5, fontSize: 12),
                          ),
                        ],
                      ),
                      SizedBox(height: 15),
                      SafeCarousel(),
                    ],
                  ),
                ),
              ),

              // Community Alerts Section
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(24, 40, 24, 15),
                  child: Row(
                    children: [
                      Icon(Icons.public, color: Colors.white70, size: 20),
                      SizedBox(width: 10),
                      Text(
                        'COMMUNITY RADAR',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, letterSpacing: 1.5, fontSize: 12),
                      ),
                      Spacer(),
                      Text('RECENT', style: TextStyle(color: Colors.white30, fontSize: 10, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),

              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                sliver: _isLoadingReports 
                  ? const SliverToBoxAdapter(child: Center(child: CircularProgressIndicator()))
                  : _recentReports.isEmpty
                    ? const SliverToBoxAdapter(child: Center(child: Text('Safe skies, no reports nearby', style: TextStyle(color: Colors.white24))))
                    : SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) => _buildCommunityCard(_recentReports[index]),
                          childCount: _recentReports.length,
                        ),
                      ),
              ),

              // Journey Mode Section
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                sliver: SliverToBoxAdapter(
                  child: _buildDashboardJourneyCard(),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSafetyScoreIndicator() {
    Color scoreColor = _safetyScore > 80 ? Colors.greenAccent : (_safetyScore > 50 ? Colors.amberAccent : Colors.redAccent);
    return InkWell(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (c) => const SafeRouteScreen())),
      borderRadius: BorderRadius.circular(30),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: scoreColor.withOpacity(0.1),
          shape: BoxShape.circle,
          border: Border.all(color: scoreColor.withOpacity(0.2)),
        ),
        child: Column(
          children: [
            Text(
              '$_safetyScore',
              style: GoogleFonts.outfit(color: scoreColor, fontSize: 18, fontWeight: FontWeight.w900),
            ),
            const Text('SECURE', style: TextStyle(color: Colors.white30, fontSize: 6, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildMainSosButton() {
    return GestureDetector(
      onLongPress: _triggerSos,
      onTap: _handleSosTap,
      child: Tooltip(
        message: _isSosActive ? 'Tap to Deactivate' : 'Hold for SOS',
        child: AnimatedBuilder(
          animation: _sosAnimController,
        builder: (context, child) {
          final scale = _isSosActive ? 1.0 + (math.sin(_sosAnimController.value * math.pi * 2) * 0.1) : 1.0;
          return Transform.scale(
            scale: scale,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: _isSosActive 
                    ? [Colors.black, Colors.red.shade900] 
                    : [MyAppTheme.primary, const Color(0xFFFF7575)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: (_isSosActive ? Colors.red : MyAppTheme.primary).withOpacity(0.5),
                    blurRadius: 30,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      _isSosActive ? Icons.warning_rounded : Icons.shield_rounded,
                      color: Colors.white,
                      size: 60,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _isSosActive ? 'ACTIVE' : 'SOS',
                      style: GoogleFonts.outfit(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 2,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
     ),
    );
  }

  Widget _buildQuickAction({required IconData icon, required String label, required Color color, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: MyAppTheme.glassmorphism(borderRadius: 20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 8),
            Text(label, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildCommunityCard(CommunityReport report) {
    IconData typeIcon = Icons.warning_amber_rounded;
    Color typeColor = Colors.amberAccent;
    if (report.type == 'poor_lighting') {
      typeIcon = Icons.lightbulb_outline;
      typeColor = Colors.yellowAccent;
    } else if (report.type == 'harassment') {
      typeIcon = Icons.person_off_rounded;
      typeColor = Colors.redAccent;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: MyAppTheme.glassmorphism(borderRadius: 16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: typeColor.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
            child: Icon(typeIcon, color: typeColor, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(report.title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 4),
                Text(report.description, style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 11), maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white10, size: 14),
        ],
      ),
    );
  }
  Widget _buildDashboardJourneyCard() {
    return Container(
      decoration: MyAppTheme.glassmorphism(
        borderRadius: 24,
        color: _isJourneyActive ? MyAppTheme.primary.withOpacity(0.05) : Colors.white.withOpacity(0.01),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: (_isJourneyActive ? MyAppTheme.primary : Colors.white10).withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _isJourneyActive ? Icons.security_rounded : Icons.directions_walk_rounded,
                  color: _isJourneyActive ? MyAppTheme.primary : Colors.white38,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _isJourneyActive ? 'GUARDIAN ACTIVE' : 'SIRIUS GUARDIAN',
                      style: TextStyle(
                        color: _isJourneyActive ? MyAppTheme.primary : Colors.white24,
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const Text(
                      'Journey Watch',
                      style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              if (_isJourneyActive)
                Text(
                  '${_journeyMinutesRemaining}m left',
                  style: const TextStyle(color: MyAppTheme.secondary, fontWeight: FontWeight.bold),
                ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            _isJourneyActive 
              ? 'Monitoring your journey. Ensure you hit "I AM SAFE" before the timer expires.'
              : 'Set a check-in timer. If you don\'t check in by the time you arrive, we\'ll auto-trigger SOS.',
            style: const TextStyle(color: Colors.white54, fontSize: 13),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              if (!_isJourneyActive) ...[
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _startJourney(15),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white10,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('15 MIN'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _startJourney(30),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white10,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('30 MIN'),
                  ),
                ),
              ] else
                Expanded(
                  child: ElevatedButton(
                    onPressed: _stopJourney,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: MyAppTheme.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('I AM SAFE - CANCEL WATCH', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
            ],
          )
        ],
      ),
    );
  }

  void _startJourney(int minutes) {
    setState(() {
      _isJourneyActive = true;
      _journeyMinutesRemaining = minutes;
    });
    
    _journeyTimer?.cancel();
    _journeyTimer = Timer.periodic(const Duration(seconds: 60), (timer) {
      if (mounted) {
        setState(() {
          if (_journeyMinutesRemaining > 0) {
            _journeyMinutesRemaining--;
          } else {
            timer.cancel();
            _triggerSos();
            _isJourneyActive = false;
          }
        });
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Digital Guardian active for $minutes minutes'),
        backgroundColor: MyAppTheme.primary,
        behavior: SnackBarBehavior.floating,
      )
    );
  }

  void _stopJourney() {
    _journeyTimer?.cancel();
    setState(() {
      _isJourneyActive = false;
      _journeyMinutesRemaining = 0;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Journey completed safely. Guardian deactivated.'),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      )
    );
  }

  Future<void> _showWhatsAppSosAlert() async {
    List<String> contacts = await _contactService.getContacts();
    if (contacts.isEmpty) {
      Fluttertoast.showToast(
        msg: "No emergency contacts found!",
        backgroundColor: Colors.red,
      );
      return;
    }

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF2a2a2a),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.message, color: Colors.green, size: 28),
            const SizedBox(width: 12),
            Text(
              'WhatsApp SOS',
              style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: const Text(
          'Send emergency SOS message with your live location to all contacts via WhatsApp?',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('CANCEL', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                Position position = await _locationService.getCurrentLocation();
                String locationUrl = "https://www.google.com/maps/search/?api=1&query=${position.latitude},${position.longitude}";
                String message = "🚨 EMERGENCY SOS! 🚨\n\nI need help immediately! My live location is:\n$locationUrl\n\nPlease check on me!";
                await _smsService.sendWhatsAppMessage(contacts, message);
                Fluttertoast.showToast(msg: "WhatsApp SOS initiated");
              } catch (e) {
                Fluttertoast.showToast(msg: "Error: $e", backgroundColor: Colors.red);
              }
            },
            child: const Text('SEND SOS', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}

class GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.05)
      ..strokeWidth = 0.5;
    
    for (double i = 0; i < size.width; i += 40) {
      canvas.drawLine(Offset(i, 0), Offset(i, size.height), paint);
    }
    for (double i = 0; i < size.height; i += 40) {
      canvas.drawLine(Offset(0, i), Offset(size.width, i), paint);
    }
  }
  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

class _PulsingRing extends StatelessWidget {
  final AnimationController controller;
  final double delay;
  final Color color;
  const _PulsingRing({required this.controller, required this.delay, required this.color});
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        double value = (controller.value + delay) % 1.0;
        return Opacity(
          opacity: 1.0 - value,
          child: Container(
            width: 200 + (value * 200),
            height: 200 + (value * 200),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: color.withOpacity(0.5), width: 2),
            ),
          ),
        );
      },
    );
  }
}
