
import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// Error dari server atau jaringan.
class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException(this.message, [this.statusCode]);

  @override
  String toString() => message;
}

class ApiService {
  ApiService._();

  static final ApiService instance = ApiService._();

  // =========================================================
  // BASE URL - Backend di laptop Selinda
  // =========================================================
  // Web / Chrome / Windows / Android:
  // Gunakan IP laptop Selinda dalam jaringan yang sama.
  String baseUrl = 'http://172.20.10.3:4000';

  // =========================================================
  // BASE URL
  // =========================================================


  /// Chrome / Web       : http://localhost:4000
  /// Android Emulator   : http://10.0.2.2:4000
  /// HP asli            : http://IP-LAPTOP:4000
  String get baseUrl => kIsWeb
    ? 'http://172.20.10.3:4000'
    : 'http://172.20.10.3:4000';
  /// Token login guru atau token join siswa.
  String? _token;

  String? get sessionToken => _token;

  void restoreSession(String? token) {
    _token = token;
  }

  bool get isLoggedIn => _token != null;

  void logout() => _token = null;

  // =========================================================
  // HELPER INTERNAL
  // =========================================================

  Future<dynamic> _send(
    String method,
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? query,
  }) async {
    final uri =
        Uri.parse('$baseUrl$path').replace(queryParameters: query);

    final headers = <String, String>{
      'Content-Type': 'application/json',
      if (_token != null) 'Authorization': 'Bearer $_token',
    };

    try {
      late http.Response res;

      final encoded = body == null ? null : jsonEncode(body);
      const limit = Duration(seconds: 10);

      switch (method) {
        case 'GET':
          res = await http.get(uri, headers: headers).timeout(limit);
          break;

        case 'DELETE':
          res = await http.delete(uri, headers: headers).timeout(limit);
          break;

        default:
          res = await http
              .post(uri, headers: headers, body: encoded)
              .timeout(limit);
      }

      final data =
          res.body.isEmpty ? null : jsonDecode(res.body);

      if (res.statusCode >= 200 && res.statusCode < 300) {
        return data;
      }

      final msg =
          (data is Map && data['error'] != null)
              ? data['error'].toString()
              : 'Terjadi kesalahan (${res.statusCode})';

      throw ApiException(msg, res.statusCode);
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw ApiException(
        'Server tidak merespons. Cek koneksi.',
      );
    } catch (e) {
      debugPrint('API Error: $e');

      throw ApiException(
        'Tidak bisa terhubung ke server. '
        'Pastikan server menyala dan alamat benar.',
      );
    }
  }

  Future<Map<String, dynamic>> _map(
    Future<dynamic> f,
  ) async {
    return Map<String, dynamic>.from(await f as Map);
  }

  Future<List<dynamic>> _list(
    Future<dynamic> f,
  ) async {
    return List<dynamic>.from(await f as List);
  }

  // =========================================================
  // AUTH (GURU)
  // =========================================================

  Future<Map<String, dynamic>> registerTeacher({
    required String name,
    required String email,
    required String password,
  }) async {
    final r = await _map(
      _send(
        'POST',
        '/auth/register',
        body: {
          'name': name,
          'email': email,
          'password': password,
        },
      ),
    );

    _token = r['token'] as String;
    return r;
  }

  Future<Map<String, dynamic>> loginTeacher({
    required String email,
    required String password,
  }) async {
    final r = await _map(
      _send(
        'POST',
        '/auth/login',
        body: {
          'email': email,
          'password': password,
        },
      ),
    );

    _token = r['token'] as String;
    return r;
  }

  // =========================================================
  // ROOM
  // =========================================================

  /// Guru membuat room baru.
  Future<Map<String, dynamic>> createRoom() {
    return _map(_send('POST', '/rooms'));
  }

  /// Siswa bergabung menggunakan PIN dan nama.
  Future<Map<String, dynamic>> joinRoom({
    required String pin,
    required String name,
  }) async {
    final r = await _map(
      _send(
        'POST',
        '/rooms/$pin/join',
        body: {'name': name},
      ),
    );

    _token = r['token'] as String;

    return r;
  }

  /// Mengambil kondisi room.
  Future<Map<String, dynamic>> getRoom(String pin) {
    return _map(_send('GET', '/rooms/$pin'));
  }

  /// Guru menampilkan soal baru.
  Future<Map<String, dynamic>> showQuestion(
    String pin, {
    String? questionId,
    String? topic,
  }) {
    return _map(
      _send(
        'POST',
        '/rooms/$pin/question',
        body: {
          if (questionId != null) 'questionId': questionId,
          if (topic != null) 'topic': topic,
        },
      ),
    );
  }

  /// Mengambil soal yang sedang aktif.
  Future<Map<String, dynamic>> getActiveQuestion(String pin) {
    return _map(
      _send('GET', '/rooms/$pin/question'),
    );
  }

  /// Guru mengakhiri permainan.
  Future<Map<String, dynamic>> endRoom(String pin) {
    return _map(
      _send('POST', '/rooms/$pin/end'),
    );
  }

  // =========================================================
  // BANK SOAL
  // =========================================================

  Future<List<dynamic>> getTopics() {
    return _list(_send('GET', '/questions/topics'));
  }

  Future<List<dynamic>> getQuestions({
    String? topic,
    String? type,
  }) {
    return _list(
      _send(
        'GET',
        '/questions',
        query: {
          if (topic != null) 'topic': topic,
          if (type != null) 'type': type,
        },
      ),
    );
  }

  /// Guru membuat soal custom.
  Future<Map<String, dynamic>> createQuestion({
    required String topic,
    required String type,
    required String text,
    List<String>? options,
    int? correctIndex,
    String? imageUrl,
  }) {
    return _map(
      _send(
        'POST',
        '/questions',
        body: {
          'topic': topic,
          'type': type,
          'text': text,
          if (options != null) 'options': options,
          if (correctIndex != null) 'correctIndex': correctIndex,
          if (imageUrl != null) 'imageUrl': imageUrl,
        },
      ),
    );
  }

  // =========================================================
  // JAWABAN DAN SKOR
  // =========================================================

  /// Siswa mengirim jawaban.
  Future<Map<String, dynamic>> submitAnswer({
    required String questionId,
    required Object answer,
  }) {
    return _map(
      _send(
        'POST',
        '/answers',
        body: {
          'questionId': questionId,
          'answer': answer,
        },
      ),
    );
  }

  /// Guru mengambil jawaban siswa.
  Future<List<dynamic>> getAnswers(
    String pin, {
    String? questionId,
  }) {
    return _list(
      _send(
        'GET',
        '/answers/$pin',
        query: {
          if (questionId != null) 'questionId': questionId,
        },
      ),
    );
  }

  /// Guru menilai jawaban.
  Future<Map<String, dynamic>> grade({
    required String answerId,
    required bool correct,
  }) {
    return _map(
      _send(
        'POST',
        '/score',
        body: {
          'answerId': answerId,
          'result': correct ? 'B' : 'S',
        },
      ),
    );
  }

  /// Mengambil leaderboard.
  Future<List<dynamic>> getLeaderboard(String pin) {
    return _list(
      _send('GET', '/leaderboard/$pin'),
    );
  }

  // =========================================================
  // POLLING
  // =========================================================

  /// Memeriksa kondisi room secara berkala.
  Stream<Map<String, dynamic>> watchRoom(
    String pin, {
    Duration interval = const Duration(seconds: 2),
  }) async* {
    while (true) {
      try {
        yield await getRoom(pin);
      } catch (e) {
        debugPrint('Watch Room Error: $e');
      }

      await Future.delayed(interval);
    }
  }

  /// Memeriksa leaderboard secara berkala.
  Stream<List<dynamic>> watchLeaderboard(
    String pin, {
    Duration interval = const Duration(seconds: 2),
  }) async* {
    while (true) {
      try {
        yield await getLeaderboard(pin);
      } catch (e) {
        debugPrint('Watch Leaderboard Error: $e');
      }

      await Future.delayed(interval);
    }
  }

  /// Memeriksa jawaban siswa secara berkala.
  Stream<List<dynamic>> watchAnswers(
    String pin, {
    String? questionId,
    Duration interval = const Duration(seconds: 2),
  }) async* {
    while (true) {
      try {
        yield await getAnswers(
          pin,
          questionId: questionId,
        );
      } catch (e) {
        debugPrint('Watch Answers Error: $e');
      }

      await Future.delayed(interval);
    }
  }
}
