// lib/screens/safety_knowledge_screen.dart
import 'package:flutter/material.dart';
import '../theme.dart';

class SafetyKnowledgeScreen extends StatelessWidget {
  const SafetyKnowledgeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MyAppTheme.background,
      appBar: AppBar(
        title: const Text('SAFETY KNOWLEDGE'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _buildTipCard(
            'PHYSICAL DEFENSE',
            'Strategic Weak Points',
            'Aim for the eyes, throat, or groin if physically threatened. Use your palm for a powerful upward strike to the nose.',
            Icons.fitness_center_rounded,
            Colors.redAccent,
          ),
          const SizedBox(height: 20),
          _buildTipCard(
            'DIGITAL SAFETY',
            'Discreet SOS Protocol',
            'Enable the Volume Button trigger in Settings. This allows you to call for help without looking at your phone.',
            Icons.phonelink_ring_rounded,
            Colors.blueAccent,
          ),
          const SizedBox(height: 20),
          _buildTipCard(
            'URBAN NAVIGATION',
            'Safe-Path Strategy',
            'Always walk toward traffic so cars cannot approach from behind. Stay in well-lit areas even if the route is longer.',
            Icons.map_rounded,
            Colors.greenAccent,
          ),
          const SizedBox(height: 20),
          _buildTipCard(
            'PSYCHOLOGICAL',
            'The Power of Voice',
            'If followed, turn around and make firm eye contact. Use a loud, commanding voice. Attackers look for "easy" targets.',
            Icons.record_voice_over_rounded,
            Colors.orangeAccent,
          ),
        ],
      ),
    );
  }

  Widget _buildTipCard(String category, String title, String description, IconData icon, Color color) {
    return Container(
      decoration: MyAppTheme.glassmorphism(borderRadius: 24),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: 16),
              Text(
                category,
                style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.5),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            description,
            style: const TextStyle(color: Colors.white54, fontSize: 14, height: 1.5),
          ),
        ],
      ),
    );
  }
}
