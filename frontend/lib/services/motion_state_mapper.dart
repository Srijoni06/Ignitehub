enum MotionState {
  calm,
  anxious,
  overwhelmed,
  shutdown,
}

class MotionStateMapper {
  MotionState map({
    required double handSpeed,
    required bool handsNearFace,
  }) {
    if (handSpeed > 80) return MotionState.overwhelmed;
    if (handsNearFace) return MotionState.anxious;
    if (handSpeed < 10) return MotionState.shutdown;
    return MotionState.calm;
  }
}
