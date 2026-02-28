import 'package:flutter/material.dart';
import 'dart:async';
import '../theme.dart';

class FakeCallScreen extends StatefulWidget {
  const FakeCallScreen({super.key});

  @override
  State<FakeCallScreen> createState() => _FakeCallScreenState();
}

class _FakeCallScreenState extends State<FakeCallScreen>
    with SingleTickerProviderStateMixin {
  bool _isRinging = false;
  String _callerName = "Mom";
  int _delaySeconds = 5;
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _triggerFakeCall() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Fake call scheduled in $_delaySeconds seconds'),
        backgroundColor: MyAppTheme.primary,
        behavior: SnackBarBehavior.floating,
      ),
    );

    Timer(Duration(seconds: _delaySeconds), () {
      if (mounted) {
        setState(() {
          _isRinging = true;
        });
        _pulseController.repeat();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isRinging) {
      return Scaffold(
        backgroundColor: const Color(0xFF0F0F0F),
        body: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withOpacity(0.8),
                const Color(0xFF1A1A1A),
              ],
            ),
          ),
          child: Column(
            children: [
              const SizedBox(height: 100),
              // Caller Avatar
              Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white12,
                  border: Border.all(color: Colors.white10, width: 4),
                ),
                child: const Icon(
                  Icons.person_rounded,
                  size: 80,
                  color: Colors.white24,
                ),
              ),
              const SizedBox(height: 40),
              Text(
                _callerName,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 36,
                  fontWeight: FontWeight.w300,
                ),
              ),
              const SizedBox(height: 15),
              AnimatedBuilder(
                animation: _pulseController,
                builder: (context, child) {
                  return Opacity(
                    opacity: 0.5 + (_pulseController.value * 0.5),
                    child: const Text(
                      'Incoming call...',
                      style: TextStyle(
                        color: Colors.greenAccent,
                        fontSize: 18,
                        letterSpacing: 1.2,
                      ),
                    ),
                  );
                },
              ),
              const Spacer(),
              // Call Actions
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 80),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      children: [
                        GestureDetector(
                          onTap: () {
                            _pulseController.stop();
                            setState(() => _isRinging = false);
                          },
                          child: Container(
                            width: 75,
                            height: 75,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.redAccent,
                            ),
                            child: const Icon(Icons.call_end_rounded, color: Colors.white, size: 36),
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text('Decline', style: TextStyle(color: Colors.white70)),
                      ],
                    ),
                    Column(
                      children: [
                        GestureDetector(
                          onTap: () {
                            _pulseController.stop();
                            setState(() => _isRinging = false);
                          },
                          child: Container(
                            width: 75,
                            height: 75,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.greenAccent,
                            ),
                            child: const Icon(Icons.call_rounded, color: Colors.white, size: 36),
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text('Accept', style: TextStyle(color: Colors.white70)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      body: Column(
        children: [
          // Header
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF3a3a3a), Color(0xFF1a1a1a)],
              ),
            ),
            padding: const EdgeInsets.fromLTRB(20, 60, 20, 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Safe Escapade',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Schedule a fake call to exit safely.',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
          ),

          // Content
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              physics: const BouncingScrollPhysics(),
              children: [
                Container(
                  decoration: MyAppTheme.glassmorphism(borderRadius: 16),
                  padding: const EdgeInsets.all(16),
                  margin: const EdgeInsets.only(bottom: 25),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.blueAccent.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.security_rounded, color: Colors.blueAccent, size: 24),
                      ),
                      const SizedBox(width: 16),
                      const Expanded(
                        child: Text(
                          'Use this to excuse yourself from uncomfortable situations discreetly.',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                
                const Text(
                  'CALLER DETAILS',
                  style: TextStyle(color: Colors.white38, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.5),
                ),
                const SizedBox(height: 12),
                Container(
                  decoration: MyAppTheme.glassmorphism(borderRadius: 16),
                  padding: const EdgeInsets.all(4),
                  child: TextField(
                    style: const TextStyle(color: Colors.white),
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _triggerFakeCall(),
                    decoration: InputDecoration(
                      contentPadding: const EdgeInsets.all(16),
                      border: InputBorder.none,
                      hintText: 'Who should call?',
                      hintStyle: const TextStyle(color: Colors.white24),
                      prefixIcon: const Icon(Icons.person_rounded, color: MyAppTheme.primary),
                    ),
                    onChanged: (val) => _callerName = val.isEmpty ? "Mom" : val,
                    controller: TextEditingController(text: _callerName),
                  ),
                ),
                
                const SizedBox(height: 30),
                const Text(
                  'TIME DELAY',
                  style: TextStyle(color: Colors.white38, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.5),
                ),
                const SizedBox(height: 12),
                Container(
                  decoration: MyAppTheme.glassmorphism(borderRadius: 16),
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Call after', style: TextStyle(color: Colors.white70)),
                          Text(
                            '$_delaySeconds seconds',
                            style: const TextStyle(color: MyAppTheme.secondary, fontWeight: FontWeight.bold, fontSize: 18),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Slider(
                        value: _delaySeconds.toDouble(),
                        min: 5,
                        max: 60,
                        divisions: 11,
                        activeColor: MyAppTheme.primary,
                        inactiveColor: Colors.white12,
                        label: '$_delaySeconds sec',
                        onChanged: (val) {
                          setState(() {
                            _delaySeconds = val.toInt();
                          });
                        },
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 40),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _triggerFakeCall,
                    icon: const Icon(Icons.timer_rounded),
                    label: const Text('SCHEDULE CALL', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
