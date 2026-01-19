import 'dart:io';
import 'dart:typed_data';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';

import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'dart:math';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:path_provider/path_provider.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';

enum FaceStep {
  detect,
  blink,
  smile,
  turnLR,
  turnUD,
  capturePhoto,
  recordVideo,
  uploading,
  completed,
}

enum AppLanguage { english, telugu, hindi, tamil }

class DeliveryFaceVerificationPage extends StatefulWidget {
  final String partnerId;
  const DeliveryFaceVerificationPage({super.key, required this.partnerId});

  @override
  State<DeliveryFaceVerificationPage> createState() =>
      _DeliveryFaceVerificationPageState();
}

class _DeliveryFaceVerificationPageState
    extends State<DeliveryFaceVerificationPage> {
  CameraController? _cameraController;
  late FaceDetector _faceDetector;

  FaceStep _step = FaceStep.detect;
  AppLanguage _language = AppLanguage.english;

  bool _isDetecting = false;
  double _progress = 0.0;

  bool _leftDone = false;
  bool _rightDone = false;
  bool _upDone = false;
  bool _downDone = false;

  File? _profileImage;
  File? _videoFile;

  @override
  void initState() {
    super.initState();
    _initFaceDetector();
    _initCamera();
  }

  // ---------------- FACE DETECTOR ----------------

  void _initFaceDetector() {
    _faceDetector = FaceDetector(
      options: FaceDetectorOptions(
        enableClassification: true,
        enableTracking: true,
        performanceMode: FaceDetectorMode.fast,
      ),
    );
  }

  // ---------------- CAMERA ----------------

  Future<void> _initCamera() async {
    final cameras = await availableCameras();
    final frontCamera =
    cameras.firstWhere((c) => c.lensDirection == CameraLensDirection.front);

    _cameraController = CameraController(
      frontCamera,
      ResolutionPreset.medium,
      enableAudio: true,
    );

    await _cameraController!.initialize();
    if (mounted) setState(() {});
    _startLoop();
  }

  // ---------------- DETECTION LOOP ----------------

  Future<void> _startLoop() async {
    while (mounted && _step.index < FaceStep.capturePhoto.index) {
      if (!_isDetecting) {
        await _detect();
      }
      await Future.delayed(const Duration(milliseconds: 800));
    }
  }

  Future<void> _detect() async {
    _isDetecting = true;
    try {
      final tempDir = await getTemporaryDirectory();
      final filePath =
          '${tempDir.path}/${DateTime.now().millisecondsSinceEpoch}.jpg';

      final picture = await _cameraController!.takePicture();
      await File(picture.path).copy(filePath);

      final image = InputImage.fromFilePath(filePath);
      final faces = await _faceDetector.processImage(image);

      if (faces.isEmpty) {
        _progress = 0;
      } else {
        final face = faces.first;

        final smile = face.smilingProbability ?? 0;
        final leftEye = face.leftEyeOpenProbability ?? 1;
        final rightEye = face.rightEyeOpenProbability ?? 1;
        final rotY = face.headEulerAngleY ?? 0;
        final rotX = face.headEulerAngleX ?? 0;

        switch (_step) {
          case FaceStep.detect:
            _step = FaceStep.blink;
            _progress = 0.15;
            break;

          case FaceStep.blink:
            if (leftEye < 0.3 && rightEye < 0.3) {
              _step = FaceStep.smile;
              _progress = 0.3;
            }
            break;

          case FaceStep.smile:
            if (smile > 0.7) {
              _step = FaceStep.turnLR;
              _progress = 0.45;
            }
            break;

          case FaceStep.turnLR:
            if (rotY < -15) _leftDone = true;
            if (rotY > 15) _rightDone = true;
            if (_leftDone && _rightDone) {
              _step = FaceStep.turnUD;
              _progress = 0.6;
            }
            break;

          case FaceStep.turnUD:
            if (rotX < -10) _upDone = true;
            if (rotX > 10) _downDone = true;
            if (_upDone && _downDone) {
              _step = FaceStep.capturePhoto;
              _progress = 0.75;
            }
            break;

          default:
            break;
        }
      }
    } catch (_) {}
    _isDetecting = false;
    if (mounted) setState(() {});
  }

  // ---------------- CAPTURE PROFILE PHOTO ----------------

  Future<void> _captureProfilePhoto() async {
    final pic = await _cameraController!.takePicture();
    _profileImage = File(pic.path);
    _step = FaceStep.recordVideo;
    _progress = 0.85;
    setState(() {});
    await _recordVideo();
  }

  // ---------------- RECORD VIDEO ----------------

  Future<void> _recordVideo() async {
    await _cameraController!.startVideoRecording();
    await Future.delayed(const Duration(seconds: 6));
    final video = await _cameraController!.stopVideoRecording();
    _videoFile = File(video.path);

    _step = FaceStep.uploading;
    _progress = 0.9;
    setState(() {});
    await _uploadToFirebase();
  }

  // ---------------- FIREBASE UPLOAD ----------------

  Future<void> _uploadToFirebase() async {
    final id = const Uuid().v4();
    final storage = FirebaseStorage.instance;

    final profileRef =
    storage.ref('delivery_faces/profile_${widget.partnerId}_$id.jpg');
    final videoRef =
    storage.ref('delivery_faces/video_${widget.partnerId}_$id.mp4');

    final profileSnap = await profileRef.putFile(_profileImage!);
    final videoSnap = await videoRef.putFile(_videoFile!);

    final profileUrl = await profileSnap.ref.getDownloadURL();
    final videoUrl = await videoSnap.ref.getDownloadURL();

    await FirebaseFirestore.instance
        .collection('delivery_partner_profiles')
        .doc(widget.partnerId)
        .update({
      "faceVerification": {
        "captured": true,
        "isVerified": false,
        "profileImageUrl": profileUrl,
        "faceVideoUrl": videoUrl,
        "updatedAt": FieldValue.serverTimestamp(),
      }
    });

    _progress = 1;
    _step = FaceStep.completed;
    setState(() {});
  }

  // ---------------- TEXT ----------------

  String _instruction() {
    const map = {
      FaceStep.detect: "Align your face",
      FaceStep.blink: "Blink your eyes",
      FaceStep.smile: "Smile 😊",
      FaceStep.turnLR: "Turn head LEFT / RIGHT",
      FaceStep.turnUD: "Look UP / DOWN",
      FaceStep.capturePhoto: "Capturing profile photo…",
      FaceStep.recordVideo: "Recording verification video…",
      FaceStep.uploading: "Uploading verification…",
      FaceStep.completed: "Face verification submitted ✅",
    };
    return map[_step]!;
  }

  // ---------------- UI ----------------

  @override
  Widget build(BuildContext context) {
    if (_cameraController == null ||
        !_cameraController!.value.isInitialized) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Face Verification")),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: DropdownButtonFormField<AppLanguage>(
              value: _language,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: "Select Language",
              ),
              items: const [
                DropdownMenuItem(
                    value: AppLanguage.english, child: Text("English")),
                DropdownMenuItem(
                    value: AppLanguage.telugu, child: Text("తెలుగు")),
                DropdownMenuItem(
                    value: AppLanguage.hindi, child: Text("हिन्दी")),
                DropdownMenuItem(
                    value: AppLanguage.tamil, child: Text("தமிழ்")),
              ],
              onChanged: (v) => setState(() => _language = v!),
            ),
          ),
          const SizedBox(height: 16),
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 260,
                height: 260,
                child: CircularProgressIndicator(
                  value: _progress,
                  strokeWidth: 8,
                ),
              ),
              ClipOval(
                child: SizedBox(
                  width: 220,
                  height: 220,
                  child: CameraPreview(_cameraController!),
                ),
              ),
              Text("${(_progress * 100).toInt()}%",
                  style: const TextStyle(
                      fontSize: 22, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            _instruction(),
            style: const TextStyle(
                fontSize: 18, fontWeight: FontWeight.w600),
          ),
          if (_step == FaceStep.capturePhoto)
            ElevatedButton(
              onPressed: _captureProfilePhoto,
              child: const Text("Capture Profile Photo"),
            ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    _faceDetector.close();
    super.dispose();
  }
}