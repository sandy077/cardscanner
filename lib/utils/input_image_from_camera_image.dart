import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

InputImage? inputImageFromCameraImage(
  CameraImage image,
  CameraController controller,
) {
  final camera = controller.description;
  final sensorOrientation = camera.sensorOrientation;

  InputImageRotation? rotation;
  if (Platform.isIOS) {
    rotation = InputImageRotation.values.firstWhere(
      (e) => e.rawValue == sensorOrientation,
      orElse: () => InputImageRotation.rotation0deg,
    );
  } else if (Platform.isAndroid) {
    var rotationCompensation =
        _orientations[controller.value.deviceOrientation];
    if (rotationCompensation == null) return null;
    if (camera.lensDirection == CameraLensDirection.front) {
      // front-facing
      rotationCompensation = (sensorOrientation + rotationCompensation) % 360;
    } else {
      // back-facing
      rotationCompensation =
          (sensorOrientation - rotationCompensation + 360) % 360;
    }
    rotation = InputImageRotation.values.firstWhere(
      (e) => e.rawValue == rotationCompensation,
      orElse: () => InputImageRotation.rotation0deg,
    );
  }

  if (rotation == null) return null;

  // Handle Image Format - Add proper format mapping
  InputImageFormat? format;
  try {
    format = _getInputImageFormat(image.format.raw);
  } catch (e) {
    print('Unsupported image format: ${image.format.raw}');
    return null;
  }

  if (format == null) {
    print('Unable to determine image format: ${image.format.raw}');
    return null;
  }

  if (image.planes.isEmpty) return null;
  final plane = image.planes.first;

  // For YUV_420_888, we need to handle all planes properly
  Uint8List bytes;
  if (image.format.raw == 35) { // YUV_420_888
    bytes = _convertYUV420ToNV21(image);
  } else {
    bytes = Uint8List.fromList(
      image.planes.fold(
        <int>[],
        (previousValue, element) => previousValue..addAll(element.bytes),
      ),
    );
  }

  return InputImage.fromBytes(
    bytes: bytes,
    metadata: InputImageMetadata(
      size: Size(image.width.toDouble(), image.height.toDouble()),
      rotation: rotation,
      format: format,
      bytesPerRow: plane.bytesPerRow,
    ),
  );
}

InputImageFormat? _getInputImageFormat(int rawFormat) {
  // Map common Android camera formats to ML Kit formats
  switch (rawFormat) {
    case 17: // ImageFormat.NV21
      return InputImageFormat.nv21;
    case 35: // ImageFormat.YUV_420_888
      return InputImageFormat.nv21; // Convert to NV21
    case 20: // ImageFormat.YUY2
      return InputImageFormat.yuv420;
    case 842094169: // iOS format
      return InputImageFormat.bgra8888;
    default:
      // Try to find matching format in InputImageFormat enum
      try {
        return InputImageFormat.values.firstWhere(
          (e) => e.rawValue == rawFormat,
        );
      } catch (e) {
        print('No matching format found for $rawFormat');
        return null;
      }
  }
}

Uint8List _convertYUV420ToNV21(CameraImage image) {
  final width = image.width;
  final height = image.height;
  final yPlane = image.planes[0];
  final uPlane = image.planes[1];
  final vPlane = image.planes[2];
  
  final nv21 = Uint8List(width * height + width * height ~/ 2);
  
  // Copy Y plane
  for (int i = 0; i < yPlane.bytes.length; i++) {
    nv21[i] = yPlane.bytes[i];
  }
  
  // Copy UV planes (interleaved)
  int uvIndex = width * height;
  for (int i = 0; i < height ~/ 2; i++) {
    for (int j = 0; j < width ~/ 2; j++) {
      final uIndex = i * uPlane.bytesPerRow + j;
      final vIndex = i * vPlane.bytesPerRow + j;
      nv21[uvIndex++] = vPlane.bytes[vIndex];
      nv21[uvIndex++] = uPlane.bytes[uIndex];
    }
  }
  
  return nv21;
}

const _orientations = {
  DeviceOrientation.portraitUp: 0,
  DeviceOrientation.landscapeLeft: 90,
  DeviceOrientation.portraitDown: 180,
  DeviceOrientation.landscapeRight: 270,
};
