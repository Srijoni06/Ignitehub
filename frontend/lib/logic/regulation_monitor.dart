import 'dart:async';
import 'dart:math';
import 'package:sensors_plus/sensors_plus.dart';

class RegulationMonitor {
  StreamSubscription? _accelSub;

  double baselineMotion = 0;
  List<double> motionWindow = [];
  final int windowSize = 30; // ~1 sec

  Function(String state)? onStateChanged;

  void startMonitoring() {
    _accelSub = accelerometerEvents.listen((event) {
      double magnitude = sqrt(
        event.x * event.x + event.y * event.y + event.z * event.z,
      );

      motionWindow.add(magnitude);

      if (motionWindow.length > windowSize) {
        motionWindow.removeAt(0);
      }

      if (motionWindow.length == windowSize) {
        _analyzeMotion();
      }
    });
  }

  void _analyzeMotion() {
    double avgMotion =
        motionWindow.reduce((a, b) => a + b) / motionWindow.length;

    if (baselineMotion == 0) {
      baselineMotion = avgMotion; // learn baseline
      return;
    }

    double deviation = (avgMotion - baselineMotion).abs();

    if (deviation < 0.5) {
      _emitState("regulated");
    } else if (deviation < 1.5) {
      _emitState("activating");
    } else {
      _emitState("dysregulated");
    }
  }

  void _emitState(String state) {
    if (onStateChanged != null) {
      onStateChanged!(state);
    }
  }

  void stopMonitoring() {
    _accelSub?.cancel();
  }
}
