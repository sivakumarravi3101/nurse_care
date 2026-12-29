import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nurse_care/cloudinary_upload/model/cloudinary_response.dart';
import 'package:nurse_care/cloudinary_upload/provider/cloudinary_provider.dart';
import 'package:nurse_care/utils/core_utils.dart';

abstract class UploadDoc {
  static Future<CloudinaryResponse?> uploadDocument({
    required BuildContext context,
    required WidgetRef ref,
  }) async {
    CloudinaryResponse? response;
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png', 'doc', 'docx'],
        allowMultiple: false,
      );
      if (result != null && result.files.single.path != null) {
        PlatformFile platformFile = result.files.first;
        String? filePath = platformFile.path;
        // String? fileName = platformFile.name;
        if (result != null && result.files.single.path != null) {
          PlatformFile file = result.files.single;
          String filePath = file.path!;
          String extension = file.extension?.toLowerCase() ?? '';

          // 2. Validate the format (Flexible check)
          List<String> validExtensions = [
            'pdf',
            'jpg',
            'jpeg',
            'png',
            'doc',
            'docx',
          ];

          if (validExtensions.contains(extension)) {
            // Trigger the Cloudinary upload
            final data = await ref
                .read(cloudinaryProvider.notifier)
                .uploadDocument(filePath);

            return data;
          } else {
            CoreUtils.showtoast(
              context,
              'Unsupported format. Please upload PDF or Image.',
              Colors.red,
            );
            return null;
          }
        } else {
          CoreUtils.showtoast(
            context,
            'file should be in pdf format',
            Colors.red,
          );
          debugPrint('file path is null');
          return null;
        }
      } else {
        debugPrint('file path picking is cancel');
        return null;
      }
      //Todo implement the upload document function
    } catch (e) {
      debugPrint('error occur on upload file using file picker  $e');
    }
    return response ??
        CloudinaryResponse(
          publicId: '',
          secureUrl: '',
          format: '',
          bytes: 0,
          displayName: '',
        );
  }
}
