import 'dart:async';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';
import '../logic/motion_analyzer.dart';
import 'package:permission_handler/permission_handler.dart';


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
  _requestCameraPermission();
}

Future<void> _requestCameraPermission() async {
  final status = await Permission.camera.request();
  if (status.isGranted) {
    _initCamera(); // start camera only after permission
  } else {
    debugPrint("Camera permission denied");
  }
}


  Future<void> _initCamera() async {
  final cameras = await availableCameras();

  final frontCamera = cameras.firstWhere(
    (camera) => camera.lensDirection == CameraLensDirection.front,
  );

  _cameraController = CameraController(
    frontCamera,
    ResolutionPreset.veryHigh,
    enableAudio: false,
    imageFormatGroup: ImageFormatGroup.yuv420,
  );

  await _cameraController!.initialize();

  if (!mounted) return;

  setState(() {});

  await _cameraController!.startImageStream(_processImage);
}


  Future<void> _processImage(CameraImage image) async {
    if (_isBusy || _cameraController == null) return;
    _isBusy = true;

    try {
      final camera = _cameraController!.description;

      final rotation =
          InputImageRotationValue.fromRawValue(camera.sensorOrientation) ??
              InputImageRotation.rotation0deg;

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

      if (poses.isNotEmpty) {
        final pose = poses.first;

        // 🔥 DEBUG: See if wrists are tracked
        final right = pose.landmarks[PoseLandmarkType.rightWrist];
        final left = pose.landmarks[PoseLandmarkType.leftWrist];

        if (right != null && left != null) {
          debugPrint(
              "WRISTS → R(${right.x.toStringAsFixed(3)}, ${right.y.toStringAsFixed(3)}) "
              "L(${left.x.toStringAsFixed(3)}, ${left.y.toStringAsFixed(3)})");
        } else {
          debugPrint("⚠ Wrist not detected");
        }

        // 🔥 MOTION ANALYSIS
        final state = motionAnalyzer.analyze(pose);
        debugPrint("🧠 POSE MOTION STATE: $state");

        widget.onPoseDetected(pose);
      } else {
        debugPrint("No pose detected");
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
