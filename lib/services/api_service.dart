import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:new_task/config/config.dart';
import 'package:new_task/models/model.dart';
import 'package:shared_preferences/shared_preferences.dart';


class ApiException implements Exception {
  final String message;
  final int? status;
  ApiException(this.message, [this.status]);

  @override
  String toString() => message;
}

class ApiService {
  String? _token;

  /// Dipanggil saat token ditolak server (401)
  void Function()? onUnauthorized;

  bool get hasToken => _token != null;

  Future<void> loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('token');
  }

  Future<void> clearToken() async {
    _token = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
  }

  Future<dynamic> _send(String method, String url,
      [Map<String, dynamic>? body]) async {
    final request = http.Request(method, Uri.parse(url));
    request.headers['Accept'] = 'application/json';
    final sentToken = _token;
    if (sentToken != null) {
      request.headers['Authorization'] = 'Bearer $sentToken';
    }
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }

    late http.Response response;
    try {
      response = await request
          .send()
          .then(http.Response.fromStream)
          .timeout(const Duration(seconds: 20));
    } on TimeoutException {
      throw ApiException('Server terlalu lama merespons.');
    } catch (_) {
      throw ApiException('Tidak bisa terhubung ke ${ApiConstants.baseUrl}');
    }

    dynamic json;
    try {
      json = jsonDecode(response.body);
    } on FormatException {
      throw ApiException(
          'Respons server bukan JSON (${response.statusCode}).',
          response.statusCode);
    }

    if (response.statusCode >= 200 && response.statusCode < 300) return json;

    if (response.statusCode == 401 && sentToken != null) {
      await clearToken();
      onUnauthorized?.call();
      throw ApiException('Sesi berakhir, silakan login lagi.', 401);
    }
    throw ApiException(_errorMessage(json), response.statusCode);
  }

  // Menangani {errors:{..}}, {message:..}, dan {field:[..]} (register)
  String _errorMessage(dynamic json) {
    if (json is Map) {
      final errors = json['errors'] ?? (json['message'] == null ? json : null);
      if (errors is Map && errors.isNotEmpty) {
        final first = errors.values.first;
        return first is List ? '${first.first}' : '$first';
      }
      if (json['message'] == 'Unauthorized') return 'Email atau password salah.';
      if (json['message'] != null) return '${json['message']}';
    }
    return 'Terjadi kesalahan.';
  }

  // ---------- Auth ----------
  Future<void> login(String email, String password) async {
    final json = await _send(
        'POST', ApiConstants.login, {'email': email, 'password': password});
    _token = json['access_token'] as String;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', _token!);
  }

  Future<void> register(String name, String email, String password) async {
    await _send('POST', ApiConstants.register,
        {'name': name, 'email': email, 'password': password});
  }

  Future<void> logout() async {
    try {
      await _send('POST', ApiConstants.logout);
    } finally {
      await clearToken();
    }
  }

  // ---------- Pokemon (Laravel -> PokeAPI) ----------
  Future<List<Pokemon>> getPokemons() async {
    final json = await _send('GET', ApiConstants.pokemon);
    return (json['data'] as List).map((e) => Pokemon.fromJson(e)).toList();
  }

  Future<Pokemon> getPokemon(int nomorUrut) async {
    final json = await _send('GET', '${ApiConstants.pokemon}/$nomorUrut');
    return Pokemon.fromJson(json['data']);
  }

  // ---------- battle_teams ----------
  Future<List<BattleTeam>> getTeams() async {
    final json = await _send('GET', ApiConstants.battleTeams);
    return (json['data'] as List).map((e) => BattleTeam.fromJson(e)).toList();
  }

  // ---------- my_pokemons ----------
  Future<List<MyPokemon>> getMyPokemons() async {
    final json = await _send('GET', ApiConstants.myPokemons);
    return (json['data'] as List).map((e) => MyPokemon.fromJson(e)).toList();
  }

  Future<void> saveMyPokemon({
    int? id,
    required int teamId,
    required int nomorUrut,
    required String peran,
  }) async {
    await _send(
      id == null ? 'POST' : 'PUT',
      id == null
          ? ApiConstants.myPokemons
          : '${ApiConstants.myPokemons}/$id',
      {'battle_team_id': teamId, 'nomor_urut': nomorUrut, 'peran_tim': peran},
    );
  }

  Future<void> deleteMyPokemon(int id) async {
    await _send('DELETE', '${ApiConstants.myPokemons}/$id');
  }
}

final api = ApiService();
