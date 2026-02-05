import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';
import 'dart:math';

class MotionAnalyzer {
  PoseLandmark? previousWrist;
  List<double> speedHistory = [];
  final int historySize = 20; // last ~0.7 seconds of motion

  String analyze(Pose pose) {
    final wrist = pose.landmarks[PoseLandmarkType.rightWrist];
    if (wrist == null) return "regulated";

    double speed = 0;

    // 🔹 Calculate movement speed
    if (previousWrist != null) {
      speed = sqrt(
        pow(wrist.x - previousWrist!.x, 2) +
        pow(wrist.y - previousWrist!.y, 2),
      );
    }

    previousWrist = wrist;

    // 🔹 Store motion history
    speedHistory.add(speed);
    if (speedHistory.length > historySize) {
      speedHistory.removeAt(0);
    }

    // 🔹 Calculate average speed
    double avgSpeed = speedHistory.isEmpty
        ? 0
        : speedHistory.reduce((a, b) => a + b) / speedHistory.length;

    // 🔹 Calculate variability (motion chaos)
    double variability = _calculateVariability();

    // 🔥 REGULATION STABILITY MODEL

    if (avgSpeed < 4) {
      return "shutdown"; // very little movement
    }

    if (variability < 15) {
      return "regulated"; // rhythmic or calm
    }

    if (variability > 60 && avgSpeed > 35) {
      return "dysregulated"; // chaotic motion
    }

    return "activating"; // building movement
  }

  double _calculateVariability() {
    if (speedHistory.length < 5) return 0;

    double mean = speedHistory.reduce((a, b) => a + b) / speedHistory.length;

    double variance = speedHistory
        .map((s) => pow(s - mean, 2))
        .reduce((a, b) => a + b) / speedHistory.length;

    return variance;
  }
}
