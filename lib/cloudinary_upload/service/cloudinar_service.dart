import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:nurse_care/cloudinary_upload/constant/cloudinary_const.dart';
import 'package:http/http.dart' as http;
import 'package:nurse_care/cloudinary_upload/model/cloudinary_response.dart';

class CloudinarService {
  String uploadUrl =
      'https://api.cloudinary.com/v1_1/${CloudinaryConst.CLOUDINARY_CLOUD_NAME}/upload';

  Future<CloudinaryResponse> uploadFile(String filePath) async {
    if (CloudinaryConst.CLOUDINARY_CLOUD_NAME == 'YOUR_CLOUD_NAME' ||
        CloudinaryConst.CLOUDINARY_UPLOAD_PRESET == 'YOUR_UPLOAD_PRESET') {
      throw Exception(
        'Cloudinary configuration missing. Please update CLOUDINARY_CLOUD_NAME and CLOUDINARY_UPLOAD_PRESET.',
      );
    }
    final uri = Uri.parse(uploadUrl);
    final request = http.MultipartRequest('POST', uri);
    request.fields['upload_preset'] = CloudinaryConst.CLOUDINARY_UPLOAD_PRESET;
    request.fields['folder'] = 'medical_doc';
    try {
      final file = await http.MultipartFile.fromPath('file', filePath);
      request.files.add(file);
    } catch (e) {
      if (kDebugMode) {
        print('Network or parsing error: $e');
      }
      rethrow;
    }
    try {
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        debugPrint('jsonresponse from cloudinary body  ${response.body}');
        debugPrint(
          'jsonresponse from cloudinary ${CloudinaryResponse.fromJson(jsonResponse)}',
        );
        return CloudinaryResponse.fromJson(jsonResponse);
      } else {
        // Failure: Handle Cloudinary error response
        if (kDebugMode) {
          print(
            'Cloudinary API Error (Status ${response.statusCode}): ${response.body}',
          );
        }
        throw Exception(
          'File upload failed. Cloudinary Status: ${response.statusCode}',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('Network or parsing error: $e');
      }
      rethrow;
    }
  }

  Future<bool> deleteFile(
    String publicId, {
    String resourceType = 'raw',
  }) async {
    final String apiKey = CloudinaryConst.CLOUDINARY_KEY;
    final String apiSecret = CloudinaryConst.CLOUDINARY_SECERET_KEY;
    final String cloudName = CloudinaryConst.CLOUDINARY_CLOUD_NAME;

    // 1. Create a timestamp (Unix seconds)
    final String timestamp =
        (DateTime.now().millisecondsSinceEpoch ~/ 1000).toString();

    // 2. Generate the Signature
    // The parameters must be in alphabetical order for the signature
    final String signatureData =
        'public_id=$publicId&timestamp=$timestamp$apiSecret';
    final String signature =
        sha1.convert(utf8.encode(signatureData)).toString();

    final uri = Uri.parse(
      'https://api.cloudinary.com/v1_1/$cloudName/$resourceType/destroy',
    );

    try {
      final response = await http.post(
        uri,
        body: {
          'public_id': publicId,
          'timestamp': timestamp,
          'api_key': apiKey,
          'signature': signature,
        },
      );

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        if (jsonResponse['result'] == 'ok') {
          debugPrint('Cloudinary asset deleted successfully');
          debugPrint("the tojson ${jsonResponse}");
          return true;
        } else {
          debugPrint('Cloudinary error: ${jsonResponse['result']}');
          return false;
        }
      } else {
        print('Failed to delete from Cloudinary: ${response.body}');
        return false;
      }
    } catch (e) {
      print('Error during Cloudinary deletion: $e');
      return false;
    }
  }
}
