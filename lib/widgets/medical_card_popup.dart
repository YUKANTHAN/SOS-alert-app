// lib/widgets/medical_card_popup.dart
import 'package:flutter/material.dart';
import '../services/medical_service.dart';
import '../theme.dart';

class MedicalCardPopup extends StatelessWidget {
  const MedicalCardPopup({super.key});

  static void show(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const MedicalCardPopup(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final medicalService = MedicalService();

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: const Color(0xFFC62828), // High visibility emergency red
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: Colors.red.withOpacity(0.5),
              blurRadius: 30,
              spreadRadius: 10,
            )
          ],
        ),
        child: FutureBuilder<MedicalInfo>(
          future: medicalService.getMedicalInfo(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) return const Center(child: CircularProgressIndicator(color: Colors.white));
            final info = snapshot.data!;
            
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.health_and_safety, color: Colors.white, size: 64),
                const SizedBox(height: 16),
                const Text(
                  'EMERGENCY MEDICAL CARD',
                  style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900),
                ),
                const Divider(color: Colors.white24, height: 32),
                _buildInfoRow('BLOOD TYPE', info.bloodType),
                _buildInfoRow('ALLERGIES', info.allergies),
                _buildInfoRow('MEDICATIONS', info.medications),
                _buildInfoRow('CONDITIONS', info.conditions),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.red,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                  ),
                  child: const Text('DISMISS', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1),
            ),
          ),
          Expanded(
            child: Text(
              value.isEmpty ? 'NOT RECORDED' : value.toUpperCase(),
              style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
