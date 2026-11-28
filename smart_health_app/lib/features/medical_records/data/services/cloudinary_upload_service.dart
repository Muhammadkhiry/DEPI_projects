import 'package:dio/dio.dart';

class CloudinaryUploadService {
  final Dio _dio = Dio();

  Future<String> uploadImage(String filePath) async {
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(filePath),
      'upload_preset': 'medical_records_upload',
    });

    final response = await _dio.post(
      'https://api.cloudinary.com/v1_1/jlzgy7nf/image/upload',
      data: formData,
    );

    final responseData = response.data;

    if (responseData is! Map<String, dynamic>) {
      throw Exception('Invalid response from Cloudinary');
    }

    final secureUrl = responseData['secure_url'] as String?;

    if (secureUrl == null || secureUrl.isEmpty) {
      throw Exception('Cloudinary did not return an image URL');
    }

    return secureUrl;
  }
}
