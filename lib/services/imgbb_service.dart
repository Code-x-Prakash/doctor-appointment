import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';

class ImgBBService {
  static Future<String> upload(List<int> bytes) async {
    if (!AppConfig.imgbbConfigured) {
      throw Exception('imgbb API key is not set. Add it in lib/config/app_config.dart');
    }
    final uri = Uri.parse('https://api.imgbb.com/1/upload?key=${AppConfig.imgbbApiKey}');
    final res = await http.post(uri, body: {'image': base64Encode(bytes)});
    if (res.statusCode != 200) {
      throw Exception('Image upload failed (HTTP ${res.statusCode}).');
    }
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final url = (data['data']?['display_url'] ?? data['data']?['url']) as String?;
    if (url == null || url.isEmpty) throw Exception('imgbb did not return an image URL.');
    return url;
  }
}
