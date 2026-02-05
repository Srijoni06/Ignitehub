import 'dart:math';
import 'package:sensors_plus/sensors_plus.dart';

class MotionSensorAnalyzer {
  final List<double> magnitudeHistory = [];
  final int historySize = 25;

  Function(String state)? onStateChanged;

  MotionSensorAnalyzer() {
    accelerometerEvents.listen((event) {
      // 🔹 Calculate total motion force
      double magnitude = sqrt(
        event.x * event.x +
        event.y * event.y +
        event.z * event.z,
      );

      // 🔹 DEBUG PRINT (THIS IS WHAT YOU ASKED ABOUT)
      print(
        "ACCEL → x:${event.x.toStringAsFixed(2)} "
        "y:${event.y.toStringAsFixed(2)} "
        "z:${event.z.toStringAsFixed(2)} "
        "mag:${magnitude.toStringAsFixed(2)}"
      );

      // 🔹 Store history
      magnitudeHistory.add(magnitude);
      if (magnitudeHistory.length > historySize) {
        magnitudeHistory.removeAt(0);
      }

      // 🔹 Analyze motion state
      String state = _analyzeState();
      if (onStateChanged != null) {
        onStateChanged!(state);
      }
    });
  }

  String _analyzeState() {
    if (magnitudeHistory.length < 10) return "regulated";

    double avg = magnitudeHistory.reduce((a, b) => a + b) / magnitudeHistory.length;

    if (avg < 9.8) return "shutdown";
    if (avg < 10.5) return "regulated";
    if (avg < 12.5) return "activating";
    return "dysregulated";
  }
}
