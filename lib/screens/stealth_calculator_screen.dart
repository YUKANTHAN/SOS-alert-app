// lib/screens/stealth_calculator_screen.dart
import 'package:flutter/material.dart';
import '../config.dart';
import 'home_screen.dart';

class StealthCalculatorScreen extends StatefulWidget {
  const StealthCalculatorScreen({super.key});

  @override
  State<StealthCalculatorScreen> createState() => _StealthCalculatorScreenState();
}

class _StealthCalculatorScreenState extends State<StealthCalculatorScreen> {
  String _display = '0';
  String _inputBuffer = '';
  String _secretPin = '911';

  @override
  void initState() {
    super.initState();
    _loadPin();
  }

  Future<void> _loadPin() async {
    final pin = await Config.getStealthPin();
    setState(() => _secretPin = pin);
  }

  void _onButtonPressed(String label) {
    setState(() {
      if (label == 'C') {
        _display = '0';
        _inputBuffer = '';
      } else if (label == '=') {
        if (_display == _secretPin) {
          // Unlock the app!
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const HomeScreen()),
          );
        } else {
          // Simple calculator logic simulation
          _display = 'Error'; 
        }
      } else {
        if (_display == '0' || _display == 'Error') {
          _display = label;
        } else {
          _display += label;
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Column(
        children: [
          const SizedBox(height: 100),
          Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: Text(
              _display,
              style: const TextStyle(color: Colors.white, fontSize: 60, fontWeight: FontWeight.w300),
            ),
          ),
          const Spacer(),
          _buildButtonRow(['7', '8', '9', '/']),
          _buildButtonRow(['4', '5', '6', '*']),
          _buildButtonRow(['1', '2', '3', '-']),
          _buildButtonRow(['C', '0', '=', '+']),
          const SizedBox(height: 50),
        ],
      ),
    );
  }

  Widget _buildButtonRow(List<String> labels) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: labels.map((label) => _calcButton(label)).toList(),
    );
  }

  Widget _calcButton(String label) {
    bool isOperator = ['/', '*', '-', '+', '='].contains(label);
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: GestureDetector(
        onTap: () => _onButtonPressed(label),
        child: Container(
          width: 75,
          height: 75,
          decoration: BoxDecoration(
            color: isOperator ? Colors.orange : Colors.grey[850],
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              label,
              style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ),
    );
  }
}
