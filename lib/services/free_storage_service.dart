import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class FreeStorageService {
  /// Uploads file to tmpfiles.org (Free public cloud storage, CORS-friendly for Web & Mobile)
  static Future<String> uploadFile(Uint8List fileBytes, String fileName) async {
    try {
      var request = http.MultipartRequest('POST', Uri.parse('https://tmpfiles.org/api/v1/upload'));
      request.files.add(
        http.MultipartFile.fromBytes('file', fileBytes, filename: fileName),
      );

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (kDebugMode) {
        print('TmpFiles Response Status: ${response.statusCode}');
        print('TmpFiles Response Body: ${response.body}');
      }

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        if (data['status'] == 'success' && data['data'] != null && data['data']['url'] != null) {
          String rawUrl = data['data']['url']; // e.g. https://tmpfiles.org/12345/app.apk
          // Insert /dl/ after domain for direct download URL
          return rawUrl.replaceFirst('https://tmpfiles.org/', 'https://tmpfiles.org/dl/');
        } else {
          throw Exception('Invalid response from tmpfiles.org: ${response.body}');
        }
      } else {
        throw Exception('Upload failed with status code ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      if (kDebugMode) print('Upload exception: $e');
      throw Exception('Error uploading file: $e');
    }
  }

  static Uint8List? getStoredFileBytes(String shareId) => null;
}