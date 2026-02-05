import 'dart:async';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart'; // ⭐ ADD THIS
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';
import '../logic/motion_analyzer.dart';


class CameraView extends StatefulWidget {
  final Function(Pose) onPoseDetected;

  const CameraView({super.key, required this.onPoseDetected});

  @override
  State<CameraView> createState() => _CameraViewState();
}

class _CameraViewState extends State<CameraView> {
  final MotionAnalyzer motionAnalyzer = MotionAnalyzer();
  CameraController? _cameraController;
  late PoseDetector _poseDetector;
  bool _isBusy = false;

  @override
  void initState() {
    super.initState();
    _poseDetector = PoseDetector(options: PoseDetectorOptions());
    _initCamera();
  }

  Future<void> _initCamera() async {
  final cameras = await availableCameras();

  final frontCamera = cameras.firstWhere(
    (camera) => camera.lensDirection == CameraLensDirection.front,
  );

  _cameraController = CameraController(
    frontCamera,
    ResolutionPreset.medium,
    enableAudio: false,
    imageFormatGroup: ImageFormatGroup.yuv420,
  );

  await _cameraController!.initialize(); // 🔥 add !
  await _cameraController!.startImageStream(_processImage); // 🔥 add !

  setState(() {});
}


  Future<void> _processImage(CameraImage image) async {
  if (_isBusy || _cameraController == null) return;
  _isBusy = true;

  try {
    final camera = _cameraController!.description;

    final rotation =
        InputImageRotationValue.fromRawValue(camera.sensorOrientation) ??
            InputImageRotation.rotation0deg;

    // 🔥 Combine all planes
    final WriteBuffer allBytes = WriteBuffer();
    for (final plane in image.planes) {
      allBytes.putUint8List(plane.bytes);
    }
    final bytes = allBytes.done().buffer.asUint8List();

    final inputImage = InputImage.fromBytes(
      bytes: bytes,
      metadata: InputImageMetadata(
        size: Size(image.width.toDouble(), image.height.toDouble()),
        rotation: rotation,
        format: InputImageFormat.yuv420,
        bytesPerRow: image.planes.first.bytesPerRow,
      ),
    );

    final poses = await _poseDetector.processImage(inputImage);

    debugPrint("POSES FOUND: ${poses.length}");

    if (poses.isNotEmpty) {
      // 🔥 MOTION ANALYSIS HERE
      final state = motionAnalyzer.analyze(poses.first);
      debugPrint("Motion state detected: $state");

      widget.onPoseDetected(poses.first);
    }
  } catch (e) {
    debugPrint("Pose error: $e");
  }

  _isBusy = false;
}



  @override
void dispose() {
  _cameraController?.dispose();
  _poseDetector.close();
  super.dispose();
}


  
  @override
Widget build(BuildContext context) {
  if (_cameraController == null ||
      !_cameraController!.value.isInitialized) {
    return const Center(child: CircularProgressIndicator());
  }

  return CameraPreview(_cameraController!);
}

}
