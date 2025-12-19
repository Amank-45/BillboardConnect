import 'dart:io';
import 'package:http/http.dart' as http;
import 'dart:convert';

class CloudinaryService {
  final String cloudName = 'dsqqr5ctj';  // Your Cloudinary Cloud name
  final String uploadPreset = 'unsigned_upload';  // Cloudinary upload preset

  Future<String> uploadImage(File file, String folder) async {
    try {
      final url = Uri.parse('https://api.cloudinary.com/v1_1/$cloudName/image/upload');
      final request = http.MultipartRequest('POST', url)
        ..fields['upload_preset'] = uploadPreset  // Cloudinary upload preset
        ..fields['folder'] = folder  // Folder for images (e.g., 'billboard_images')
        ..files.add(await http.MultipartFile.fromPath('file', file.path));

      final response = await request.send();

      if (response.statusCode == 200) {
        final responseData = await http.Response.fromStream(response);
        final jsonResponse = json.decode(responseData.body);
        print("Cloudinary response: $jsonResponse");  // Log successful response
        return jsonResponse['secure_url'];  // Return Cloudinary image URL
      } else {
        final responseData = await http.Response.fromStream(response);
        print("Error: Status code: ${response.statusCode}");
        print("Error response: ${responseData.body}");  // Log error response body
        throw Exception('Failed to upload image');
      }
    } catch (e) {
      print("Error uploading image: $e");
      throw e;
    }
  }
}
