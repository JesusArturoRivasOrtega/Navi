import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_image_compress/flutter_image_compress.dart';

abstract class Base64ImageHelper {
  static Future<String> fileToBase64(
      File file, {
        int quality = 60,
        int minWidth = 1080,
        int minHeight = 1080,
      }) async {
    final compressed = await FlutterImageCompress.compressWithFile(
      file.absolute.path,
      quality: quality,
      minWidth: minWidth,
      minHeight: minHeight,
      format: CompressFormat.jpeg,
    );

    final bytes = compressed ?? await file.readAsBytes();
    return base64Encode(bytes);
  }

  static Uint8List? tryDecode(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    try {
      return base64Decode(value);
    } catch (_) {
      return null;
    }
  }

  static bool looksLikeBase64(String? value) {
    if (value == null || value.trim().isEmpty) return false;
    try {
      base64Decode(value);
      return true;
    } catch (_) {
      return false;
    }
  }
}