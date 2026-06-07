import 'dart:io';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/foundation.dart'; // ← tambah ini

class CloudinaryService {
  static const String _cloudName = 'dzxpffl6b';
  static const String _uploadPreset = 'kopimap_preset';

  static Future<String?> uploadImage(File imageFile) async {
    final uploadUrl = Uri.parse(
      'https://api.cloudinary.com/v1_1/$_cloudName/image/upload',
    );

    try {
      // Cek file ada dan tidak kosong
      final fileSize = await imageFile.length();
      debugPrint('File path: ${imageFile.path}');
      debugPrint('File size: $fileSize bytes');

      if (fileSize == 0) {
        debugPrint('ERROR: File kosong!');
        return null;
      }

      final request = http.MultipartRequest('POST', uploadUrl);
      request.fields['upload_preset'] = _uploadPreset;
      request.files.add(
        await http.MultipartFile.fromPath('file', imageFile.path),
      );

      debugPrint('Mengirim ke: $uploadUrl');
      final response = await request.send();
      final body = await response.stream.bytesToString();

      debugPrint('=== CLOUDINARY RESPONSE ===');
      debugPrint('Status: ${response.statusCode}');
      debugPrint('Body: $body');
      debugPrint('===========================');

      final json = jsonDecode(body);

      if (response.statusCode == 200) {
        return json['secure_url'] as String;
      } else {
        debugPrint('Error message: ${json['error']['message']}');
        return null;
      }
    } catch (e, stackTrace) {
      debugPrint('Upload exception: $e');
      debugPrint('Stack: $stackTrace');
      return null;
    }
  }
}
