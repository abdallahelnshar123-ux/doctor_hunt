import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:doctor_hunt/apps/core/network/cloudinary/cloudinary_config.dart';
import 'package:http/http.dart' as http;
import 'package:injectable/injectable.dart';

import '../../exceptions/app_exceptions.dart';

@injectable
class CloudinaryService {
  const CloudinaryService();

  Future<String> uploadImage({required File file}) async {
    try {
      final uri = Uri.parse(
        'https://api.cloudinary.com/v1_1/${CloudinaryConfig.cloudName}/image/upload',
      );

      final request = http.MultipartRequest('POST', uri);

      request.fields['upload_preset'] = CloudinaryConfig.uploadPreset;

      request.files.add(await http.MultipartFile.fromPath('file', file.path));

      final response = await request.send();

      final responseBody = await response.stream.bytesToString();

      if (response.statusCode != 200) {
        throw const ServerException(message: 'failed_to_upload_image');
      }

      final data = jsonDecode(responseBody) as Map<String, dynamic>;

      final secureUrl = data['secure_url'] as String?;

      if (secureUrl == null || secureUrl.isEmpty) {
        throw const ServerException(message: 'empty_image_url');
      }

      return secureUrl;
    } on SocketException {
      throw const NetworkException(message: 'no_internet');
    } on http.ClientException {
      throw const NetworkException(message: 'no_internet');
    } on TimeoutException {
      throw const NetworkException(message: 'no_internet');
    } catch (e) {
      if (e is AppException) rethrow;
      throw UnexpectedException(message: e.toString());
    }
  }

  /// Unified helper to upload a new image and delete the old image in background
  Future<String> replaceImage({
    required File newImage,
    String? oldImageUrl,
  }) async {
    final newUrl = await uploadImage(file: newImage);
    if (oldImageUrl != null && oldImageUrl.isNotEmpty) {
      unawaited(deleteImage(oldImageUrl));
    }
    return newUrl;
  }

  Future<void> deleteImage(String secureUrl) async {
    if (CloudinaryConfig.apiKey.isEmpty || CloudinaryConfig.apiSecret.isEmpty) {
      return;
    }
    try {
      final uri = Uri.parse(secureUrl);
      final pathSegments = uri.pathSegments;

      final uploadIndex = pathSegments.indexOf('upload');
      if (uploadIndex == -1 || uploadIndex + 2 >= pathSegments.length) return;

      final publicIdWithExt = pathSegments.sublist(uploadIndex + 2).join('/');
      final publicId = publicIdWithExt.substring(
        0,
        publicIdWithExt.lastIndexOf('.'),
      );

      final deleteUri = Uri.parse(
        'https://api.cloudinary.com/v1_1/${CloudinaryConfig.cloudName}/resources/image/upload',
      ).replace(queryParameters: {'public_ids[]': publicId});

      final basicAuth =
          'Basic ${base64Encode(utf8.encode('${CloudinaryConfig.apiKey}:${CloudinaryConfig.apiSecret}'))}';

      final response = await http.delete(
        deleteUri,
        headers: {'Authorization': basicAuth},
      );

      if (response.statusCode != 200) {
        // We can just log it or ignore, since we don't want to break the app if delete fails.
        // print('Failed to delete image: ${response.body}');
      }
    } catch (e) {
      // Ignore deletion errors to not interrupt the user flow
    }
  }
}
