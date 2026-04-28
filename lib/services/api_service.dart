import 'dart:io';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/prediction.dart';

class ApiService {
  static const String baseUrl =
      'https://Dheeps-bovine-backend.hf.space';

  Future<Prediction> predict(File imageFile) async {
    final uri     = Uri.parse('$baseUrl/predict');
    final request = http.MultipartRequest('POST', uri);

    request.headers.addAll({
      'ngrok-skip-browser-warning': 'true',
      'User-Agent':                 'BovineApp/1.0',
    });

    request.files.add(
      await http.MultipartFile.fromPath('file', imageFile.path),
    );

    final streamed = await request.send().timeout(
      const Duration(seconds: 60),
    );
    final response = await http.Response.fromStream(streamed);

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      return Prediction.fromJson(json, imageFile.path);
    } else {
      throw Exception(
          'Prediction failed: ${response.statusCode} — ${response.body}');
    }
  }

  Future<bool> checkHealth() async {
    try {
      final res = await http.get(
        Uri.parse('$baseUrl/health'),
        headers: {
          'ngrok-skip-browser-warning': 'true',
          'User-Agent':                 'BovineApp/1.0',
        },
      ).timeout(const Duration(seconds: 15));
      return res.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}