// lib/screens/evidence_vault_screen.dart
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../config.dart';
import '../theme.dart';

class EvidenceVaultScreen extends StatefulWidget {
  final String userId;
  const EvidenceVaultScreen({super.key, required this.userId});

  @override
  State<EvidenceVaultScreen> createState() => _EvidenceVaultScreenState();
}

class _EvidenceVaultScreenState extends State<EvidenceVaultScreen> {
  List<dynamic> _alerts = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchVaultData();
  }

  Future<void> _fetchVaultData() async {
    try {
      final response = await http.get(Uri.parse('${Config.baseUrl}/api/sos_alerts'));
      if (response.statusCode == 200) {
        setState(() {
          _alerts = json.decode(response.body);
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MyAppTheme.background,
      appBar: AppBar(
        title: const Text('EVIDENCE VAULT'),
        backgroundColor: Colors.transparent,
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator())
        : ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: _alerts.length,
            itemBuilder: (context, index) {
              final alert = _alerts[index];
              final date = DateTime.parse(alert['timestamp']).toLocal();
              
              return Container(
                margin: const EdgeInsets.only(bottom: 20),
                decoration: MyAppTheme.glassmorphism(borderRadius: 20),
                child: ExpansionTile(
                  leading: const Icon(Icons.warning_amber_rounded, color: Colors.redAccent),
                  title: Text(
                    'SOS ALERT - ${date.day}/${date.month}',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    '${date.hour}:${date.minute.toString().padLeft(2, "0")} - ${alert['message']}',
                    style: const TextStyle(color: Colors.white54, fontSize: 12),
                  ),
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildDetailRow(Icons.location_on, 'Location', '${alert['latitude']}, ${alert['longitude']}'),
                          const SizedBox(height: 10),
                          const Divider(color: Colors.white10),
                          const SizedBox(height: 10),
                          const Text('ATTACHED EVIDENCE', style: TextStyle(color: Colors.amber, fontSize: 10, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              _evidenceIcon(Icons.mic, 'Audio'),
                              const SizedBox(width: 15),
                              _evidenceIcon(Icons.camera_alt, 'Photo'),
                              const SizedBox(width: 15),
                              _evidenceIcon(Icons.description, 'AI Summary'),
                            ],
                          )
                        ],
                      ),
                    )
                  ],
                ),
              );
            },
          ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 14, color: Colors.white38),
        const SizedBox(width: 8),
        Text('$label: ', style: const TextStyle(color: Colors.white38, fontSize: 12)),
        Text(value, style: const TextStyle(color: Colors.white70, fontSize: 12)),
      ],
    );
  }

  Widget _evidenceIcon(IconData icon, String label) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: Colors.white38, fontSize: 9)),
      ],
    );
  }
}
