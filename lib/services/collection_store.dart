import 'package:flutter/foundation.dart';

import '../models/model.dart';
import 'api_service.dart';

/// Data koleksi milik user yang sedang login
class CollectionStore extends ChangeNotifier {
  List<BattleTeam> teams = [];
  List<MyPokemon> items = [];
  bool loading = false;
  String? error;
  int _request = 0; // respons lama diabaikan (termasuk setelah logout)

  Future<void> load() async {
    final request = ++_request;
    loading = true;
    error = null;
    notifyListeners();
    try {
      final newTeams = await api.getTeams();
      final newItems = await api.getItems();
      if (request != _request) return;
      teams = newTeams;
      items = newItems;
    } catch (e) {
      if (request != _request) return;
      error = '$e';
    }
    loading = false;
    notifyListeners();
  }

  String teamName(int id) {
    for (final t in teams) {
      if (t.id == id) return t.name;
    }
    return '-';
  }

  void clear() {
    _request++;
    teams = [];
    items = [];
    loading = false;
    error = null;
    notifyListeners();
  }
}

final collection = CollectionStore();
