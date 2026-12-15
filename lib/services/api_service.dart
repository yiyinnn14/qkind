// lib/services/api_service.dart
//
// Satu-satunya tempat yang memanggil backend QKind.
// Layar (UI) cukup memanggil fungsi di sini, tidak perlu menulis HTTP sendiri.
//
// Butuh package: http  ->  flutter pub add http

import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

/// Error dari server atau jaringan. [message] aman ditampilkan ke pengguna.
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

  /// Ganti sesuai perangkat:
  ///  - Emulator Android : http://10.0.2.2:4000
  ///  - HP asli          : http://IP-LAPTOP-SELIN:4000  (satu WiFi)
  ///  - Web / Windows    : http://localhost:4000
  String baseUrl = 'http://172.20.10.3:4000';

  /// Token login (guru) atau token join (siswa). Diisi otomatis.
  String? _token;
  String? get sessionToken => _token;

  void restoreSession(String? token) {
    _token = token;
  }
  bool get isLoggedIn => _token != null;

  void logout() => _token = null;

  // ---------------------------------------------------------------------------
  // Helper internal
  // ---------------------------------------------------------------------------
  Future<dynamic> _send(
    String method,
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? query,
  }) async {
    final uri = Uri.parse('$baseUrl$path').replace(queryParameters: query);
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
      final data = res.body.isEmpty ? null : jsonDecode(res.body);

      if (res.statusCode >= 200 && res.statusCode < 300) return data;

      final msg = (data is Map && data['error'] != null)
          ? data['error'].toString()
          : 'Terjadi kesalahan (${res.statusCode})';
      throw ApiException(msg, res.statusCode);
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw ApiException('Server tidak merespons. Cek koneksi.');
    } catch (_) {
      throw ApiException(
          'Tidak bisa terhubung ke server. Pastikan server menyala dan alamat benar.');
    }
  }

  Future<Map<String, dynamic>> _map(Future<dynamic> f) async =>
      Map<String, dynamic>.from(await f as Map);

  Future<List<dynamic>> _list(Future<dynamic> f) async =>
      List<dynamic>.from(await f as List);

  // ---------------------------------------------------------------------------
  // AUTH (guru)
  // ---------------------------------------------------------------------------

  /// Daftar akun guru. Otomatis login (token tersimpan).
  Future<Map<String, dynamic>> registerTeacher({
    required String name,
    required String email,
    required String password,
  }) async {
    final r = await _map(_send('POST', '/auth/register',
        body: {'name': name, 'email': email, 'password': password}));
    _token = r['token'] as String;
    return r;
  }

  /// Login guru. Token tersimpan otomatis.
  Future<Map<String, dynamic>> loginTeacher({
    required String email,
    required String password,
  }) async {
    final r = await _map(_send('POST', '/auth/login',
        body: {'email': email, 'password': password}));
    _token = r['token'] as String;
    return r;
  }

  // ---------------------------------------------------------------------------
  // ROOM
  // ---------------------------------------------------------------------------

  /// GURU: buat room baru. Hasilnya berisi `pin`.
  Future<Map<String, dynamic>> createRoom() =>
      _map(_send('POST', '/rooms'));

  /// SISWA: join room dengan PIN + nama. Token siswa tersimpan otomatis.
  /// Hasil: {token, player: {id, name}, room: {...}}
  Future<Map<String, dynamic>> joinRoom({
    required String pin,
    required String name,
  }) async {
    final r = await _map(_send('POST', '/rooms/$pin/join', body: {'name': name}));
    _token = r['token'] as String;
    return r;
  }

  /// State room: {pin, status, round, players, activeQuestion}
  Future<Map<String, dynamic>> getRoom(String pin) =>
      _map(_send('GET', '/rooms/$pin'));

  /// GURU: tampilkan soal. Isi [questionId] (soal tertentu) atau [topic] (acak).
  /// Kalau dua-duanya kosong, soal acak dari semua topik.
  Future<Map<String, dynamic>> showQuestion(
    String pin, {
    String? questionId,
    String? topic,
  }) =>
      _map(_send('POST', '/rooms/$pin/question', body: {
        if (questionId != null) 'questionId': questionId,
        if (topic != null) 'topic': topic,
      }));

  /// Soal aktif: {round, question}. Siswa tidak menerima kunci jawaban.
  Future<Map<String, dynamic>> getActiveQuestion(String pin) =>
      _map(_send('GET', '/rooms/$pin/question'));

  /// GURU: akhiri game.
  Future<Map<String, dynamic>> endRoom(String pin) =>
      _map(_send('POST', '/rooms/$pin/end'));

  // ---------------------------------------------------------------------------
  // BANK SOAL
  // ---------------------------------------------------------------------------

  Future<List<dynamic>> getTopics() => _list(_send('GET', '/questions/topics'));

  Future<List<dynamic>> getQuestions({String? topic, String? type}) =>
      _list(_send('GET', '/questions', query: {
        if (topic != null) 'topic': topic,
        if (type != null) 'type': type,
      }));

  /// GURU: buat soal custom.
  /// type 'mcq'   -> wajib [options] (min 2) dan [correctIndex] (mulai dari 0)
  /// type 'essay' -> options dan correctIndex dikosongkan
  Future<Map<String, dynamic>> createQuestion({
    required String topic,
    required String type,
    required String text,
    List<String>? options,
    int? correctIndex,
    String? imageUrl,
  }) =>
      _map(_send('POST', '/questions', body: {
        'topic': topic,
        'type': type,
        'text': text,
        if (options != null) 'options': options,
        if (correctIndex != null) 'correctIndex': correctIndex,
        if (imageUrl != null) 'imageUrl': imageUrl,
      }));

  // ---------------------------------------------------------------------------
  // JAWABAN & SKOR
  // ---------------------------------------------------------------------------

  /// SISWA: kirim jawaban.
  /// MCQ  -> [answer] = nomor pilihan (0 = A, 1 = B, 2 = C, 3 = D), dinilai otomatis.
  /// Essay -> [answer] = teks jawaban, status 'pending' menunggu guru.
  Future<Map<String, dynamic>> submitAnswer({
    required String questionId,
    required Object answer,
  }) =>
      _map(_send('POST', '/answers',
          body: {'questionId': questionId, 'answer': answer}));

  /// GURU: daftar jawaban masuk (opsional per soal).
  Future<List<dynamic>> getAnswers(String pin, {String? questionId}) =>
      _list(_send('GET', '/answers/$pin',
          query: {if (questionId != null) 'questionId': questionId}));

  /// GURU: tombol B (benar) / S (salah).
  Future<Map<String, dynamic>> grade({
    required String answerId,
    required bool correct,
  }) =>
      _map(_send('POST', '/score',
          body: {'answerId': answerId, 'result': correct ? 'B' : 'S'}));

  /// Leaderboard: [{rank, playerId, name, points}]
  Future<List<dynamic>> getLeaderboard(String pin) =>
      _list(_send('GET', '/leaderboard/$pin'));

  // ---------------------------------------------------------------------------
  // POLLING (pengganti real-time)
  // ---------------------------------------------------------------------------

  /// Stream state room, diperbarui tiap [interval]. Berhenti otomatis saat
  /// di-cancel (misalnya StreamBuilder di-dispose).
  ///
  ///   StreamBuilder(stream: api.watchRoom(pin), builder: ...)
  Stream<Map<String, dynamic>> watchRoom(
    String pin, {
    Duration interval = const Duration(seconds: 2),
  }) async* {
    while (true) {
      try {
        yield await getRoom(pin);
      } catch (_) {
        // gagal sesaat: lewati, coba lagi pada putaran berikutnya
      }
      await Future.delayed(interval);
    }
  }

  /// Stream leaderboard, diperbarui tiap [interval].
  Stream<List<dynamic>> watchLeaderboard(
    String pin, {
    Duration interval = const Duration(seconds: 2),
  }) async* {
    while (true) {
      try {
        yield await getLeaderboard(pin);
      } catch (_) {}
      await Future.delayed(interval);
    }
  }

  /// Stream jawaban masuk untuk panel evaluasi guru.
  Stream<List<dynamic>> watchAnswers(
    String pin, {
    String? questionId,
    Duration interval = const Duration(seconds: 2),
  }) async* {
    while (true) {
      try {
        yield await getAnswers(pin, questionId: questionId);
      } catch (_) {}
      await Future.delayed(interval);
    }
  }
}
