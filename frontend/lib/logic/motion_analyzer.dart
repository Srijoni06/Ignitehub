import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';
import 'dart:math';

class MotionAnalyzer {
  PoseLandmark? prevRight;
  PoseLandmark? prevLeft;

  List<double> speedHistory = [];
  final int historySize = 20;

  DateTime? lastTime;

  String analyze(Pose pose) {
    final right = pose.landmarks[PoseLandmarkType.rightWrist];
    final left = pose.landmarks[PoseLandmarkType.leftWrist];

    if (right == null || left == null) return "regulated";

    final now = DateTime.now();
    double dt = 0.03; // default frame time

    if (lastTime != null) {
      dt = now.difference(lastTime!).inMilliseconds / 1000;
      if (dt == 0) dt = 0.03;
    }
    lastTime = now;

    double speed = 0;

    if (prevRight != null && prevLeft != null) {
      double rSpeed = sqrt(
          pow(right.x - prevRight!.x, 2) +
          pow(right.y - prevRight!.y, 2)) / dt;

      double lSpeed = sqrt(
          pow(left.x - prevLeft!.x, 2) +
          pow(left.y - prevLeft!.y, 2)) / dt;

      speed = (rSpeed + lSpeed) / 2;
    }

    prevRight = right;
    prevLeft = left;

    speedHistory.add(speed);
    if (speedHistory.length > historySize) {
      speedHistory.removeAt(0);
    }

    double avgSpeed =
        speedHistory.isEmpty ? 0 : speedHistory.reduce((a, b) => a + b) / speedHistory.length;

    double variability = _variance(speedHistory);

    // 🔥 REGULATION STATE LOGIC

    if (avgSpeed < 10) return "shutdown";
    if (variability < 50) return "regulated";
    if (variability > 150 && avgSpeed > 40) return "dysregulated";

    return "activating";
  }

  double _variance(List<double> data) {
    if (data.length < 5) return 0;
    double mean = data.reduce((a, b) => a + b) / data.length;
    return data.map((v) => pow(v - mean, 2)).reduce((a, b) => a + b) / data.length;
  }
}

