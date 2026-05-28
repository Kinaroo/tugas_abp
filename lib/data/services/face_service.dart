import 'dart:io';
import 'dart:math' as math;

import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:image/image.dart' as img;

import '../../core/failures.dart';
import '../../core/result.dart';

class FaceAnalysis {
  const FaceAnalysis({
    required this.faceCount,
    required this.eyesOpen,
    required this.confidence,
    required this.blurScore,
    required this.brightness,
  });
  final int faceCount;
  final bool eyesOpen;
  final double confidence;
  final double blurScore;
  final double brightness;
}

class FaceService {
  FaceService()
      : _detector = FaceDetector(
          options: FaceDetectorOptions(
            enableClassification: true,
            enableLandmarks: false,
            enableContours: false,
            enableTracking: false,
            performanceMode: FaceDetectorMode.fast,
          ),
        );

  final FaceDetector _detector;

  static const double _blurThreshold = 80.0;
  static const double _brightnessMin = 40.0;
  static const double _brightnessMax = 230.0;

  Future<Result<FaceAnalysis>> analyze(File imageFile) async {
    try {
      final input = InputImage.fromFile(imageFile);
      final faces = await _detector.processImage(input);
      if (faces.isEmpty) {
        return const Err(FaceDetectionFailure(
          'No face detected.',
          reason: FaceFailureReason.noFace,
        ));
      }
      if (faces.length > 1) {
        return const Err(FaceDetectionFailure(
          'Multiple faces detected.',
          reason: FaceFailureReason.multipleFaces,
        ));
      }
      final face = faces.first;
      final leftEye = face.leftEyeOpenProbability ?? 1.0;
      final rightEye = face.rightEyeOpenProbability ?? 1.0;
      final eyesOpen = leftEye > 0.5 && rightEye > 0.5;
      if (!eyesOpen) {
        return const Err(FaceDetectionFailure(
          'Please keep your eyes open.',
          reason: FaceFailureReason.eyesClosed,
        ));
      }

      final bytes = await imageFile.readAsBytes();
      final decoded = img.decodeImage(bytes);
      double blur = 100.0;
      double brightness = 128.0;
      if (decoded != null) {
        final small = img.copyResize(decoded, width: 200);
        blur = _laplacianVariance(small);
        brightness = _meanLuma(small);
      }
      if (blur < _blurThreshold) {
        return const Err(FaceDetectionFailure(
          'Image is too blurry. Hold steady.',
          reason: FaceFailureReason.tooBlurry,
        ));
      }
      if (brightness < _brightnessMin || brightness > _brightnessMax) {
        return const Err(FaceDetectionFailure(
          'Lighting is poor. Move to a well-lit area.',
          reason: FaceFailureReason.tooDark,
        ));
      }
      final confidence = math.min(leftEye, rightEye);
      return Ok(FaceAnalysis(
        faceCount: 1,
        eyesOpen: true,
        confidence: confidence,
        blurScore: blur,
        brightness: brightness,
      ));
    } catch (e) {
      return Err(UnknownFailure(e.toString()));
    }
  }

  double _meanLuma(img.Image image) {
    var sum = 0.0;
    final pixels = image.width * image.height;
    for (final p in image) {
      sum += 0.299 * p.r + 0.587 * p.g + 0.114 * p.b;
    }
    return sum / pixels;
  }

  double _laplacianVariance(img.Image image) {
    final gray = img.grayscale(image);
    final w = gray.width;
    final h = gray.height;
    double sum = 0.0;
    double sumSq = 0.0;
    var count = 0;
    for (var y = 1; y < h - 1; y++) {
      for (var x = 1; x < w - 1; x++) {
        final c = gray.getPixel(x, y).r;
        final n = gray.getPixel(x, y - 1).r;
        final s = gray.getPixel(x, y + 1).r;
        final e = gray.getPixel(x + 1, y).r;
        final wp = gray.getPixel(x - 1, y).r;
        final lap = (4 * c - n - s - e - wp).toDouble();
        sum += lap;
        sumSq += lap * lap;
        count++;
      }
    }
    if (count == 0) return 0.0;
    final mean = sum / count;
    return (sumSq / count) - (mean * mean);
  }

  void dispose() => _detector.close();
}
