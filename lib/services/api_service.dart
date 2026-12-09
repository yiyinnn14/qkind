
import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'http://10.0.2.2:4000';

  String? token;

  Map<String, String> get headers {
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // 1. Siswa bergabung ke room
  Future<Map<String, dynamic>> joinRoom(
    String pin,
    String name,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/rooms/$pin/join'),
      headers: headers,
      body: jsonEncode({'name': name}),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 201) {
      token = data['token'];
      return data;
    }

    throw Exception(data['error'] ?? 'Gagal bergabung ke room');
  }

  // 2. Memantau kondisi room
  Future<Map<String, dynamic>> watchRoom(String pin) async {
    final response = await http.get(
      Uri.parse('$baseUrl/rooms/$pin'),
      headers: headers,
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return data;
    }

    throw Exception(data['error'] ?? 'Gagal mengambil data room');
  }

  // 3. Mengambil soal aktif
  Future<Map<String, dynamic>> getActiveQuestion(
    String pin,
  ) async {
    final response = await http.get(
      Uri.parse('$baseUrl/rooms/$pin/question'),
      headers: headers,
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return data;
    }

    throw Exception(data['error'] ?? 'Gagal mengambil soal');
  }

  // 4. Mengirim jawaban siswa
  Future<Map<String, dynamic>> submitAnswer(
    String questionId,
    dynamic answer,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/answers'),
      headers: headers,
      body: jsonEncode({
        'questionId': questionId,
        'answer': answer,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 201) {
      return data;
    }

    throw Exception(data['error'] ?? 'Gagal mengirim jawaban');
  }
}
