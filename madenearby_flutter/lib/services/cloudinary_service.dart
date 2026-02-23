import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class CloudinaryService {
  static const String cloudName = 'dj7kemzx0';

  static Future<String> uploadImage(
    File imageFile, {
    required String uploadPreset,
  }) async {
    final url = Uri.parse(
      'https://api.cloudinary.com/v1_1/$cloudName/image/upload',
    );

    final request = http.MultipartRequest('POST', url)
      ..fields['upload_preset'] = uploadPreset
      ..files.add(await http.MultipartFile.fromPath('file', imageFile.path));

    final response = await request.send();

    final responseData = json.decode(await response.stream.bytesToString());

    if (response.statusCode == 200) {
      return responseData['secure_url'];
    } else {
      throw Exception(
        responseData['error']?['message'] ??
            'Failed to upload image to Cloudinary',
      );
    }
  }
}
