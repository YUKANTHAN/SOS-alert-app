import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../services/community_service.dart';
import '../theme.dart';
import '../services/location_service.dart';

class CommunityReportScreen extends StatefulWidget {
  const CommunityReportScreen({super.key});

  @override
  State<CommunityReportScreen> createState() => _CommunityReportScreenState();
}

class _CommunityReportScreenState extends State<CommunityReportScreen> {
  final _formKey = GlobalKey<FormState>();
  final _communityService = CommunityService();
  final _locationService = LocationService();
  
  String _title = '';
  String _description = '';
  String _type = 'poor_lighting';
  Position? _currentPosition;
  bool _isLocating = true;

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    try {
      final pos = await _locationService.getCurrentLocation();
      setState(() {
        _currentPosition = pos;
        _isLocating = false;
      });
    } catch (e) {
      setState(() => _isLocating = false);
    }
  }

  void _submitReport() async {
    if (!_formKey.currentState!.validate() || _currentPosition == null) return;
    _formKey.currentState!.save();

    final report = CommunityReport(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: _title,
      description: _description,
      latitude: _currentPosition!.latitude,
      longitude: _currentPosition!.longitude,
      type: _type,
      timestamp: DateTime.now(),
    );

    await _communityService.saveReport(report);
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Report submitted successfully! Thank you for helping the community.')),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MyAppTheme.background,
      appBar: AppBar(
        title: const Text('Report Safety Concern'),
        backgroundColor: Colors.transparent,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Help others stay safe by reporting issues in your current vicinity.',
                style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 16),
              ),
              const SizedBox(height: 30),
              
              if (_isLocating)
                const Center(child: CircularProgressIndicator())
              else if (_currentPosition != null)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: MyAppTheme.glassmorphism(color: Colors.green.withOpacity(0.1)),
                  child: Row(
                    children: [
                      const Icon(Icons.location_on, color: Colors.greenAccent),
                      const SizedBox(width: 12),
                      const Expanded(child: Text('Location Captured Successfully', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                      Text('${_currentPosition!.latitude.toStringAsFixed(4)}, ${_currentPosition!.longitude.toStringAsFixed(4)}', 
                        style: const TextStyle(color: Colors.white70, fontSize: 12)),
                    ],
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: MyAppTheme.glassmorphism(color: Colors.red.withOpacity(0.1)),
                  child: const Row(
                    children: [
                      Icon(Icons.location_off, color: Colors.redAccent),
                      SizedBox(width: 12),
                      Expanded(child: Text('Failed to get location. Enable GPS.', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                    ],
                  ),
                ),
              
              const SizedBox(height: 24),
              
              _buildDropdown(),
              const SizedBox(height: 20),
              
              _buildTextField(
                label: 'Title',
                hint: 'Short summary (e.g., Harassment near park)',
                onSaved: (val) => _title = val!,
                validator: (val) => val!.isEmpty ? 'Please enter a title' : null,
                autofocus: true,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 20),
              
              _buildTextField(
                label: 'Description',
                hint: 'Provide more details to help others...',
                maxLines: 4,
                onSaved: (val) => _description = val!,
                validator: (val) => val!.isEmpty ? 'Please enter a description' : null,
                textInputAction: TextInputAction.send,
                onFieldSubmitted: (_) => _submitReport(),
              ),
              
              const SizedBox(height: 40),
              
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: MyAppTheme.primary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: _submitReport,
                  child: const Text('SUBMIT REPORT', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Concern Type', style: TextStyle(color: Colors.white70, fontSize: 14)),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _type,
              dropdownColor: MyAppTheme.surface,
              isExpanded: true,
              style: const TextStyle(color: Colors.white),
              items: const [
                DropdownMenuItem(value: 'poor_lighting', child: Text('Poor Lighting')),
                DropdownMenuItem(value: 'harassment', child: Text('Harassment')),
                DropdownMenuItem(value: 'suspicious_activity', child: Text('Suspicious Activity')),
                DropdownMenuItem(value: 'unfriendly_crowd', child: Text('Unfriendly Crowd')),
                DropdownMenuItem(value: 'other', child: Text('Other')),
              ],
              onChanged: (val) => setState(() => _type = val!),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTextField({
    required String label,
    required String hint,
    required FormFieldSetter<String> onSaved,
    required FormFieldValidator<String> validator,
    int maxLines = 1,
    bool autofocus = false,
    TextInputAction? textInputAction,
    ValueChanged<String>? onFieldSubmitted,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 14)),
        const SizedBox(height: 8),
        TextFormField(
          maxLines: maxLines,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.white.withOpacity(0.2)),
            filled: true,
            fillColor: Colors.white.withOpacity(0.05),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
            ),
          ),
          onSaved: onSaved,
          validator: validator,
          autofocus: autofocus,
          textInputAction: textInputAction,
          onFieldSubmitted: onFieldSubmitted,
        ),
      ],
    );
  }
}
