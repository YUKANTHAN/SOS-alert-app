import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import '../services/ai_service.dart';
import '../services/siren_service.dart';
import '../theme.dart';

class AiSafetyScreen extends StatefulWidget {
  const AiSafetyScreen({super.key});

  @override
  State<AiSafetyScreen> createState() => _AiSafetyScreenState();
}

class _AiSafetyScreenState extends State<AiSafetyScreen> with SingleTickerProviderStateMixin {
  final AiService _aiService = AiService();
  final SirenService _sirenService = SirenService();
  CameraController? _cameraController;
  late AnimationController _scanController;

  String _aiResponse = "Welcome to SheGuard AI Assistant. How can I help you stay safe tonight?";
  bool _isAnalyzing = false;
  final TextEditingController _chatController = TextEditingController();
  List<Map<String, String>> _messages = [];

  @override
  void initState() {
    super.initState();
    _initCamera();
    _messages.add({
      'role': 'ai',
      'text': 'I\'m your Shadow Companion. I\'m monitoring your route. Talk to me if you feel unsafe.'
    });
    _scanController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
  }


  Future<void> _initCamera() async {
    final cameras = await availableCameras();
    if (cameras.isNotEmpty) {
      _cameraController = CameraController(cameras.first, ResolutionPreset.medium);
      await _cameraController!.initialize();
      if (mounted) setState(() {});
    }
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    _sirenService.dispose();
    _chatController.dispose();
    _scanController.dispose();
    super.dispose();
  }

  void _sendMessage() async {
    final text = _chatController.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _messages.add({'role': 'user', 'text': text});
      _chatController.clear();
    });

    final response = await _aiService.getShadowCompanionResponse(text);
    
    setState(() {
      _messages.add({'role': 'ai', 'text': response});
    });
  }

  void _analyzeSurroundings() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) return;

    setState(() {
      _isAnalyzing = true;
      _aiResponse = "Analyzing camera feed for threats...";
    });

    try {
      final image = await _cameraController!.takePicture();
      final bytes = await image.readAsBytes();
      final report = await _aiService.analyzeThreatInImage(Uint8List.fromList(bytes));
      
      setState(() {
        _aiResponse = report;
        _isAnalyzing = false;
      });
    } catch (e) {
      setState(() {
        _aiResponse = "Error analyzing image: $e";
        _isAnalyzing = false;
      });
    }
  }

  void _getSafeRoute() async {
    setState(() => _isAnalyzing = true);
    final advice = await _aiService.getSafeRouteAdvice("Current Location", ["Central Park (Dark)", "Broadway (Well-lit)", "Subway Station (Police nearby)"]);
    setState(() {
      _aiResponse = advice;
      _isAnalyzing = false;
    });
  }

  void _toggleSiren() {
    if (_sirenService.isPlaying) {
      _sirenService.stopSiren();
    } else {
      _sirenService.startSiren();
    }
    setState(() {});
  }

  void _summarizeEvidence() async {
    setState(() => _isAnalyzing = true);
    final summary = await _aiService.summarizeEvidence([
      "22:30: SOS Triggered",
      "22:31: Location: Broadway Ave",
      "22:32: Motion detected: Rapid movement (Running)",
      "22:33: Audio: User shouting 'Get away!'",
    ]);
    setState(() {
      _aiResponse = summary;
      _isAnalyzing = false;
    });
    
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF2a2a2a),
        title: const Text('AI Evidence Report', style: TextStyle(color: Colors.white)),
        content: Text(summary, style: const TextStyle(color: Colors.white70)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Share with Police', style: TextStyle(color: Colors.blue))),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor: MyAppTheme.background,
      appBar: AppBar(
        title: const Text('AI SAFETY SHIELD'),
        backgroundColor: Colors.transparent,
        scrolledUnderElevation: 0,
      ),

      body: Column(
        children: [
          // Panoramic Camera Preview
          if (_cameraController != null && _cameraController!.value.isInitialized)
            Container(
              height: 220,
              width: double.infinity,
              margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: MyAppTheme.primary.withOpacity(0.2),
                    blurRadius: 20,
                    spreadRadius: -5,
                  )
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CameraPreview(_cameraController!),
                    // Moving Scanline
                    AnimatedBuilder(
                      animation: _scanController,
                      builder: (context, child) {
                        return Positioned(
                          top: _scanController.value * 220,
                          left: 0,
                          right: 0,
                          child: Container(
                            height: 2,
                            decoration: BoxDecoration(
                              color: MyAppTheme.primary.withOpacity(0.5),
                              boxShadow: [
                                BoxShadow(
                                  color: MyAppTheme.primary.withOpacity(0.5),
                                  blurRadius: 10,
                                  spreadRadius: 2,
                                )
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                    // Grid effect
                    Opacity(
                      opacity: 0.1,
                      child: GridView.builder(
                        itemCount: 100,
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 10),
                        itemBuilder: (ctx, i) => Container(decoration: BoxDecoration(border: Border.all(color: Colors.white10))),
                      ),
                    ),

                    Positioned(
                      top: 15,
                      right: 15,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.8),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Text(
                              'LIVE FEED',
                              style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            const SizedBox(height: 220, child: Center(child: CircularProgressIndicator())),


          // AI Insights Panel
          Container(
            padding: const EdgeInsets.all(20),
            margin: const EdgeInsets.symmetric(horizontal: 20),
            decoration: MyAppTheme.glassmorphism(
              borderRadius: 20,
              color: Colors.white.withOpacity(0.03),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      _isAnalyzing ? Icons.sync : Icons.insights_rounded, 
                      color: _isAnalyzing ? MyAppTheme.secondary : Colors.blueAccent,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      _isAnalyzing ? 'PRODUCING INSIGHTS...' : 'SYSTEM ANALYSIS',
                      style: const TextStyle(
                        color: Colors.white, 
                        fontWeight: FontWeight.w900, 
                        fontSize: 12,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  _aiResponse,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.85), 
                    fontSize: 14,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),


          const SizedBox(height: 10),

          // Sophisticated Quick Actions
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
            child: Row(
              children: [
                _circularActionButton(
                  onPressed: _analyzeSurroundings,
                  icon: Icons.filter_center_focus_rounded,
                  label: 'SCAN',
                  color: Colors.blueAccent,
                ),
                const SizedBox(width: 12),
                _circularActionButton(
                  onPressed: _getSafeRoute,
                  icon: Icons.navigation_rounded,
                  label: 'NAV',
                  color: Colors.greenAccent,
                ),
                const SizedBox(width: 12),
                _circularActionButton(
                  onPressed: _summarizeEvidence,
                  icon: Icons.description_rounded,
                  label: 'REPT',
                  color: Colors.amberAccent,
                ),
                const SizedBox(width: 12),
                _circularActionButton(
                  onPressed: _toggleSiren,
                  icon: _sirenService.isPlaying ? Icons.volume_off : Icons.emergency_share_rounded,
                  label: 'ALRM',
                  color: Colors.redAccent,
                  isPrimary: true,
                ),
              ],
            ),
          ),


          const Divider(color: Colors.white24, height: 32),

          // Shadow Companion Chat Area
          Expanded(
            child: Container(
              margin: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.02),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: Colors.white.withOpacity(0.05)),
              ),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      'SHADOW COMPANION ACTIVE', 
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.3), 
                        fontSize: 10, 
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: _messages.length,
                      itemBuilder: (ctx, i) {
                        final msg = _messages[i];
                        final isAi = msg['role'] == 'ai';
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Align(
                            alignment: isAi ? Alignment.centerLeft : Alignment.centerRight,
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: isAi ? MyAppTheme.surface : MyAppTheme.primary,
                                borderRadius: BorderRadius.only(
                                  topLeft: const Radius.circular(20),
                                  topRight: const Radius.circular(20),
                                  bottomLeft: Radius.circular(isAi ? 4 : 20),
                                  bottomRight: Radius.circular(isAi ? 20 : 4),
                                ),
                                boxShadow: isAi ? null : [
                                  BoxShadow(
                                    color: MyAppTheme.primary.withOpacity(0.3),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.7),
                              child: Text(
                                msg['text']!, 
                                style: const TextStyle(
                                  color: Colors.white, 
                                  height: 1.4,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.2),
                      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _chatController,
                            onSubmitted: (_) => _sendMessage(),
                            textInputAction: TextInputAction.send,
                            style: const TextStyle(color: Colors.white, fontSize: 14),
                            decoration: InputDecoration(
                              hintText: 'Message Companion...',
                              hintStyle: TextStyle(color: Colors.white.withOpacity(0.2)),
                              filled: true,
                              fillColor: Colors.white.withOpacity(0.03),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(30), 
                                borderSide: BorderSide(color: Colors.white.withOpacity(0.05)),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(30), 
                                borderSide: BorderSide(color: Colors.white.withOpacity(0.05)),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: _sendMessage,
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: const BoxDecoration(
                              color: MyAppTheme.primary,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.arrow_upward_rounded, color: Colors.white, size: 24),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _circularActionButton({
    required VoidCallback onPressed, 
    required IconData icon, 
    required String label, 
    required Color color,
    bool isPrimary = false,
  }) {
    return Expanded(
      child: Column(
        children: [
          GestureDetector(
            onTap: onPressed,
            child: Container(
              height: 60,
              width: double.infinity,
              decoration: BoxDecoration(
                color: isPrimary ? color : color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(18),
                boxShadow: isPrimary ? [
                  BoxShadow(
                    color: color.withOpacity(0.4),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  )
                ] : null,
              ),
              child: Icon(
                icon, 
                color: isPrimary ? Colors.white : color,
                size: 26,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label, 
            style: TextStyle(
              color: Colors.white.withOpacity(0.5), 
              fontSize: 10, 
              fontWeight: FontWeight.w900,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}

