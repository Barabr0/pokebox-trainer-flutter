import 'dart:convert';

import 'package:http/http.dart' as http;

import '../constants/api_constant.dart';
import '../models/model.dart';

/// Consume Public API langsung (tanpa token Laravel)
class PublicApiService {
  List<Pokemon>? _list;
  final Map<String, Future<PokemonDetail>> _details = {};

  Future<dynamic> _get(String url) async {
    try {
      final response =
          await http.get(Uri.parse(url)).timeout(const Duration(seconds: 20));
      if (response.statusCode == 200) return jsonDecode(response.body);
    } catch (_) {
      // ditangani di bawah
    }
    throw 'Gagal mengambil data dari Public API.';
  }

  Future<List<Pokemon>> getList({bool refresh = false}) async {
    if (!refresh && _list != null) return _list!;
    final json = await _get(ApiConstant.publicApiUrl);
    return _list = [
      for (final e in json['results'] as List) Pokemon.fromJson(e)
    ];
  }

  /// Disimpan di memori; yang gagal akan dicoba lagi
  Future<PokemonDetail> getDetail(Pokemon p) {
    return _details[p.url] ??= _fetchDetail(p.url);
  }

  Future<PokemonDetail> _fetchDetail(String url) async {
    try {
      return PokemonDetail.fromJson(await _get(url));
    } catch (_) {
      _details.remove(url);
      rethrow;
    }
  }
}

final publicApi = PublicApiService();
