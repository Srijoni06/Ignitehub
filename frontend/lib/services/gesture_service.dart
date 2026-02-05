import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

class GestureService {
  double getHandSpeed(Pose pose) {
    final left = pose.landmarks[PoseLandmarkType.leftWrist];
    final right = pose.landmarks[PoseLandmarkType.rightWrist];

    if (left == null || right == null) return 0.0;

    return (left.x - right.x).abs() + (left.y - right.y).abs();
  }

  bool isHandsNearFace(Pose pose) {
    final face = pose.landmarks[PoseLandmarkType.nose];
    final left = pose.landmarks[PoseLandmarkType.leftWrist];

    if (face == null || left == null) return false;

    return (face.y - left.y).abs() < 40;
  }
}
