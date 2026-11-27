import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/api_constant.dart';
import '../models/model.dart';

class ApiException implements Exception {
  final String message;
  ApiException(this.message);

  @override
  String toString() => message;
}

/// REST API Laravel Sanctum
class ApiService {
  static const _tokenKey = 'token';
  String? _token;
  void Function()? onUnauthorized;

  Future<bool> hasToken() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString(_tokenKey);
    return _token != null;
  }

  Future<void> clearToken() async {
    _token = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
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
          .timeout(const Duration(seconds: 30));
    } on TimeoutException {
      throw ApiException('Server terlalu lama merespons.');
    } catch (_) {
      throw ApiException(
          'Tidak bisa terhubung ke ${ApiConstant.baseUrlLaravel}');
    }

    dynamic json;
    try {
      json = jsonDecode(response.body);
    } on FormatException {
      throw ApiException('Respons server bukan JSON (${response.statusCode}).');
    }

    if (response.statusCode >= 200 && response.statusCode < 300) return json;

    // Hanya jika token yang ditolak masih token yang aktif
    if (response.statusCode == 401 && sentToken != null) {
      if (sentToken == _token) {
        await clearToken();
        onUnauthorized?.call();
      }
      throw ApiException('Sesi berakhir, silakan login lagi.');
    }
    throw ApiException(_errorMessage(json));
  }

  String _errorMessage(dynamic json) {
    if (json is Map) {
      final errors = json['errors'];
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
    _token = null;
    final json = await _send(
        'POST', ApiConstant.login, {'email': email, 'password': password});
    _token = json['access_token'] as String;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, _token!);
  }

  Future<void> register(String name, String email, String password) async {
    _token = null;
    await _send('POST', ApiConstant.register,
        {'name': name, 'email': email, 'password': password});
  }

  Future<void> logout() async {
    try {
      await _send('POST', ApiConstant.logout);
    } finally {
      await clearToken();
    }
  }

  Future<Map<String, dynamic>> getUser() async {
    final json = await _send('GET', ApiConstant.user);
    return Map<String, dynamic>.from(json as Map);
  }

  // ---------- Tabel 1 ----------
  Future<List<BattleTeam>> getTeams() async {
    final json = await _send('GET', ApiConstant.battleTeams);
    return [for (final e in json['data'] as List) BattleTeam.fromJson(e)];
  }

  Future<void> saveTeam(String name, {int? id}) async {
    await _send(
      id == null ? 'POST' : 'PUT',
      id == null ? ApiConstant.battleTeams : '${ApiConstant.battleTeams}/$id',
      {'name': name},
    );
  }

  Future<void> deleteTeam(int id) async {
    await _send('DELETE', '${ApiConstant.battleTeams}/$id');
  }

  // ---------- Tabel 2 ----------
  Future<List<MyPokemon>> getItems() async {
    final json = await _send('GET', ApiConstant.myPokemons);
    return [for (final e in json['data'] as List) MyPokemon.fromJson(e)];
  }

  Future<void> saveItem(Map<String, dynamic> data, {int? id}) async {
    await _send(
      id == null ? 'POST' : 'PUT',
      id == null ? ApiConstant.myPokemons : '${ApiConstant.myPokemons}/$id',
      data,
    );
  }

  Future<void> deleteItem(int id) async {
    await _send('DELETE', '${ApiConstant.myPokemons}/$id');
  }
}

final api = ApiService();
