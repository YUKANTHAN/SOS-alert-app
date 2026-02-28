import 'package:flutter/material.dart';
import '../config.dart';
import '../theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController _policeNumberController;
  late TextEditingController _sosPasswordController;
  late TextEditingController _geminiApiKeyController;

  int _locationUpdateFrequency = Config.defaultLocationUpdateFrequencyMinutes;
  bool _enableLiveMap = Config.defaultEnableLiveMap;
  bool _sosPasswordEnabled = Config.defaultSosPasswordEnabled;
  bool _sensorEnabled = Config.defaultSensorEnabled;
  double _sensorThreshold = Config.defaultSensorThreshold;
  bool _aiAnalysisEnabled = Config.defaultAiAnalysisEnabled;
  bool _stealthModeEnabled = Config.defaultStealthModeEnabled;
  bool _whatsappEnabled = Config.defaultWhatsAppEnabled;



  @override
  void initState() {
    super.initState();
    _policeNumberController = TextEditingController();
    _sosPasswordController = TextEditingController();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final policeNumber = await Config.getPoliceNumber();
    final frequency = await Config.getLocationUpdateFrequency();
    final enableMap = await Config.getLiveMapEnabled();
    final passwordEnabled = await Config.getSosPasswordEnabled();
    final password = await Config.getSosPassword();

    final sensorEnabled = await Config.getSensorEnabled();
    final sensorThreshold = await Config.getSensorThreshold();
    final aiEnabled = await Config.getAiAnalysisEnabled();
    final geminiKey = await Config.getGeminiApiKey();


    _policeNumberController = TextEditingController(text: policeNumber);
    _sosPasswordController = TextEditingController(text: password);
    _geminiApiKeyController = TextEditingController(text: geminiKey);


    final stealthEnabled = await Config.getStealthModeEnabled();
    final whatsappEnabled = await Config.getWhatsAppEnabled();

    setState(() {
      _locationUpdateFrequency = frequency;
      _enableLiveMap = enableMap;
      _sosPasswordEnabled = passwordEnabled;
      _sensorEnabled = sensorEnabled;
      _sensorThreshold = sensorThreshold;
      _aiAnalysisEnabled = aiEnabled;
      _stealthModeEnabled = stealthEnabled;
      _whatsappEnabled = whatsappEnabled;
    });


  }

  Future<void> _saveSettings() async {
    if (_policeNumberController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a police number'),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (_sosPasswordEnabled && _sosPasswordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a password'),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    await Config.setPoliceNumber(_policeNumberController.text);
    await Config.setLocationUpdateFrequency(_locationUpdateFrequency);
    await Config.setLiveMapEnabled(_enableLiveMap);
    await Config.setSosPasswordEnabled(_sosPasswordEnabled);
    await Config.setSensorEnabled(_sensorEnabled);
    await Config.setSensorThreshold(_sensorThreshold);
    await Config.setAiAnalysisEnabled(_aiAnalysisEnabled);
    await Config.setGeminiApiKey(_geminiApiKeyController.text);
    await Config.setStealthModeEnabled(_stealthModeEnabled);
    await Config.setWhatsAppEnabled(_whatsappEnabled);



    if (_sosPasswordEnabled) {
      await Config.setSosPassword(_sosPasswordController.text);
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Settings saved successfully!'),
          backgroundColor: Colors.greenAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  void dispose() {
    _policeNumberController.dispose();
    _sosPasswordController.dispose();
    _geminiApiKeyController.dispose();

    super.dispose();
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
                  'Configuration',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Personalize your safety protocols.',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
          ),

          // Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionHeader('EMERGENCY CONTACTS'),
                  _buildSettingCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Primary Emergency Number',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Will receive SMS & calls when SOS is active',
                          style: TextStyle(color: Colors.white38, fontSize: 12),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _policeNumberController,
                          style: const TextStyle(color: Colors.white),
                          keyboardType: TextInputType.phone,
                          textInputAction: TextInputAction.next,
                          decoration: InputDecoration(
                            hintText: '+91 XXXXXXXXXX',
                            hintStyle: const TextStyle(color: Colors.white24),
                            prefixIcon: const Icon(Icons.local_police_rounded, color: MyAppTheme.primary),
                            filled: true,
                            fillColor: Colors.white.withOpacity(0.05),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                        const Divider(color: Colors.white10, height: 32),
                        _buildSwitchTile(
                          title: 'WhatsApp SOS',
                          subtitle: 'Automatically send WhatsApp on SOS',
                          value: _whatsappEnabled,
                          onChanged: (v) => setState(() => _whatsappEnabled = v),
                        ),
                      ],
                    ),
                  ),


                  const SizedBox(height: 25),
                  _buildSectionHeader('LOCATION & TRACKING'),
                  _buildSettingCard(
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Update Frequency', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                            Text(
                              '$_locationUpdateFrequency min',
                              style: const TextStyle(color: MyAppTheme.secondary, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        Slider(
                          value: _locationUpdateFrequency.toDouble(),
                          min: 1,
                          max: 10,
                          divisions: 9,
                          activeColor: MyAppTheme.primary,
                          inactiveColor: Colors.white12,
                          onChanged: (value) => setState(() => _locationUpdateFrequency = value.toInt()),
                        ),
                        _buildSwitchTile(
                          title: 'Live Map Coordinates',
                          subtitle: 'Show real-time info in SOS dialog',
                          value: _enableLiveMap,
                          onChanged: (v) => setState(() => _enableLiveMap = v),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 25),
                  _buildSectionHeader('ADVANCED SOS TRIGGERS'),
                  _buildSettingCard(
                    child: Column(
                      children: [
                        _buildSwitchTile(
                          title: 'Motion Detection',
                          subtitle: 'Trigger SOS on shake or fall',
                          value: _sensorEnabled,
                          onChanged: (v) => setState(() => _sensorEnabled = v),
                        ),
                        if (_sensorEnabled) ...[
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Sensitivity', style: TextStyle(color: Colors.white70, fontSize: 13)),
                              Text('${_sensorThreshold.toStringAsFixed(1)}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                            ],
                          ),
                          Slider(
                            value: _sensorThreshold,
                            min: 5,
                            max: 30,
                            divisions: 25,
                            activeColor: MyAppTheme.primary,
                            inactiveColor: Colors.white12,
                            onChanged: (v) => setState(() => _sensorThreshold = v),
                          ),
                        ],
                        const Divider(color: Colors.white10),
                        _buildSwitchTile(
                          title: 'AI Scene Analysis',
                          subtitle: 'Analyze background audio for threats',
                          value: _aiAnalysisEnabled,
                          onChanged: (v) => setState(() => _aiAnalysisEnabled = v),
                        ),
                        if (_aiAnalysisEnabled) ...[
                          const SizedBox(height: 16),
                          TextField(
                            controller: _geminiApiKeyController,
                            style: const TextStyle(color: Colors.white),
                            obscureText: true,
                            textInputAction: TextInputAction.done,
                            onSubmitted: (_) => _saveSettings(),
                            decoration: InputDecoration(
                              hintText: 'Enter Gemini API Key',
                              hintStyle: const TextStyle(color: Colors.white24),
                              prefixIcon: const Icon(Icons.vpn_key_rounded, color: Colors.blueAccent),
                              filled: true,
                              fillColor: Colors.white.withOpacity(0.05),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),


                  const SizedBox(height: 25),
                  _buildSectionHeader('SECURITY & STEALTH'),
                  _buildSettingCard(
                    child: Column(
                      children: [
                        _buildSwitchTile(
                          title: 'SOS Password',
                          subtitle: 'Require PIN to deactivate SOS',
                          value: _sosPasswordEnabled,
                          onChanged: (v) => setState(() => _sosPasswordEnabled = v),
                        ),
                        if (_sosPasswordEnabled) ...[
                          const SizedBox(height: 16),
                          TextField(
                            controller: _sosPasswordController,
                            style: const TextStyle(color: Colors.white),
                            obscureText: true,
                            textInputAction: TextInputAction.done,
                            onSubmitted: (_) => _saveSettings(),
                            decoration: InputDecoration(
                              hintText: 'Enter 4-digit PIN',
                              hintStyle: const TextStyle(color: Colors.white24),
                              prefixIcon: const Icon(Icons.lock_rounded, color: MyAppTheme.primary),
                              filled: true,
                              fillColor: Colors.white.withOpacity(0.05),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                        ],
                        const Divider(color: Colors.white10),
                        _buildSwitchTile(
                          title: 'Stealth Mode',
                          subtitle: 'Disguise app as simple Calculator',
                          value: _stealthModeEnabled,
                          onChanged: (v) => setState(() => _stealthModeEnabled = v),
                        ),
                        if (_stealthModeEnabled)
                          const Padding(
                            padding: EdgeInsets.only(top: 8.0),
                            child: Text(
                              'Type 911= in calculator to unlock',
                              style: TextStyle(color: MyAppTheme.secondary, fontSize: 12, fontStyle: FontStyle.italic),
                            ),
                          ),
                      ],
                    ),
                  ),


                  const SizedBox(height: 40),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _saveSettings,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text('SAVE ALL SETTINGS', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          color: Colors.white38,
          fontSize: 11,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.5,
        ),
      ),
    );
  }

  Widget _buildSettingCard({required Widget child}) {
    return Container(
      width: double.infinity,
      decoration: MyAppTheme.glassmorphism(borderRadius: 20),
      padding: const EdgeInsets.all(20),
      child: child,
    );
  }

  Widget _buildSwitchTile({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 15)),
                const SizedBox(height: 2),
                Text(subtitle, style: const TextStyle(color: Colors.white38, fontSize: 12)),
              ],
            ),
          ),
          Switch(
            value: value,
            activeColor: MyAppTheme.primary,
            activeTrackColor: MyAppTheme.primary.withOpacity(0.3),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
