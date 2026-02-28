import 'package:shake/shake.dart';

class ShakeService {
  ShakeDetector? _detector;
  final Function onShake;

  ShakeService({required this.onShake});

  void startListening({double threshold = 15.0}) {
    _detector = ShakeDetector.autoStart(
      onPhoneShake: () {
        onShake();
      },
      shakeThresholdGravity: threshold / 9.8, // Convert m/s^2 to G-force
    );
  }

  void stopListening() {
    _detector?.stopListening();
  }
}
