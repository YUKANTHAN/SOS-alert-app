import 'package:flutter/material.dart';
import '../services/medical_service.dart';
import '../theme.dart';

class MedicalInfoScreen extends StatefulWidget {
  const MedicalInfoScreen({super.key});

  @override
  State<MedicalInfoScreen> createState() => _MedicalInfoScreenState();
}

class _MedicalInfoScreenState extends State<MedicalInfoScreen> {
  final MedicalService _medicalService = MedicalService();
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _bloodController = TextEditingController();
  final TextEditingController _allergiesController = TextEditingController();
  final TextEditingController _medsController = TextEditingController();
  final TextEditingController _conditionsController = TextEditingController();

  final FocusNode _bloodFocus = FocusNode();
  final FocusNode _allergiesFocus = FocusNode();
  final FocusNode _medsFocus = FocusNode();
  final FocusNode _conditionsFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    _loadMedicalInfo();
  }

  Future<void> _loadMedicalInfo() async {
    final info = await _medicalService.getMedicalInfo();
    setState(() {
      _bloodController.text = info.bloodType;
      _allergiesController.text = info.allergies;
      _medsController.text = info.medications;
      _conditionsController.text = info.conditions;
    });
  }

  @override
  void dispose() {
    _bloodController.dispose();
    _allergiesController.dispose();
    _medsController.dispose();
    _conditionsController.dispose();
    _bloodFocus.dispose();
    _allergiesFocus.dispose();
    _medsFocus.dispose();
    _conditionsFocus.dispose();
    super.dispose();
  }

  Future<void> _saveInfo() async {
    final info = MedicalInfo(
      bloodType: _bloodController.text,
      allergies: _allergiesController.text,
      medications: _medsController.text,
      conditions: _conditionsController.text,
    );
    await _medicalService.saveMedicalInfo(info);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Medical information saved successfully'),
          backgroundColor: MyAppTheme.primary,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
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
                  'Medical Profile',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Essential info for emergency responders.',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
          ),

          // Form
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
                          color: Colors.orangeAccent.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.info_rounded, color: Colors.orangeAccent, size: 24),
                      ),
                      const SizedBox(width: 16),
                      const Expanded(
                        child: Text(
                          'This information will be available to help rescuers during an emergency.',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      _buildMedicalField(
                        controller: _bloodController,
                        focusNode: _bloodFocus,
                        nextFocusNode: _allergiesFocus,
                        label: 'Blood Type',
                        icon: Icons.bloodtype_rounded,
                        iconColor: Colors.redAccent,
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: 20),
                      _buildMedicalField(
                        controller: _allergiesController,
                        focusNode: _allergiesFocus,
                        nextFocusNode: _medsFocus,
                        label: 'Allergies',
                        icon: Icons.warning_amber_rounded,
                        iconColor: Colors.amberAccent,
                        maxLines: 3,
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: 20),
                      _buildMedicalField(
                        controller: _medsController,
                        focusNode: _medsFocus,
                        nextFocusNode: _conditionsFocus,
                        label: 'Current Medications',
                        icon: Icons.medication_rounded,
                        iconColor: Colors.greenAccent,
                        maxLines: 3,
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: 20),
                      _buildMedicalField(
                        controller: _conditionsController,
                        focusNode: _conditionsFocus,
                        label: 'Medical Conditions',
                        icon: Icons.description_rounded,
                        iconColor: Colors.blueAccent,
                        maxLines: 3,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _saveInfo(),
                      ),
                      const SizedBox(height: 40),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _saveInfo,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: MyAppTheme.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 18),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            elevation: 0,
                          ),
                          child: const Text(
                            'Update Medical Info',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMedicalField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    Color? iconColor,
    int maxLines = 1,
    FocusNode? focusNode,
    FocusNode? nextFocusNode,
    TextInputAction textInputAction = TextInputAction.next,
    ValueChanged<String>? onSubmitted,
  }) {
    return Container(
      decoration: MyAppTheme.glassmorphism(borderRadius: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Row(
              children: [
                Icon(icon, color: iconColor ?? MyAppTheme.primary, size: 20),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          TextFormField(
            controller: controller,
            focusNode: focusNode,
            maxLines: maxLines,
            style: const TextStyle(color: Colors.white, fontSize: 16),
            textInputAction: textInputAction,
            onFieldSubmitted: onSubmitted ?? (nextFocusNode != null ? (_) => FocusScope.of(context).requestFocus(nextFocusNode) : null),
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.all(16),
              border: InputBorder.none,
              hintText: 'Enter $label...',
              hintStyle: const TextStyle(color: Colors.white24, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}
