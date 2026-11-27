import 'package:flutter/foundation.dart';
import 'package:new_task/models/model.dart';
import 'package:new_task/services/api_service.dart';

/// Data bersama supaya Pokedex, Pokebox, dan Tim selalu sinkron.
class AppStore extends ChangeNotifier {
  List<Pokemon> pokemons = [];
  List<BattleTeam> teams = [];
  List<MyPokemon> box = [];
  bool loading = false;
  String? error;

  // Berubah saat logout, agar respons lama tidak dipakai
  int _session = 0;

  Future<void> loadAll() async {
    final session = _session;
    loading = true;
    error = null;
    notifyListeners();
    try {
      // Berurutan: php artisan serve umumnya melayani satu request sekaligus
      final newPokemons = await api.getPokemons();
      final newTeams = await api.getTeams();
      final newBox = await api.getMyPokemons();
      if (session != _session) return;
      pokemons = newPokemons;
      teams = newTeams;
      box = newBox;
    } catch (e) {
      if (session != _session) return;
      error = '$e';
    }
    loading = false;
    notifyListeners();
  }

  Future<void> reloadBox() async {
    final session = _session;
    final newBox = await api.getMyPokemons();
    if (session != _session) return;
    box = newBox;
    notifyListeners();
  }

  Pokemon? pokemonByNumber(int number) {
    for (final p in pokemons) {
      if (p.nomorUrut == number) return p;
    }
    return null;
  }

  String teamName(int id) {
    for (final t in teams) {
      if (t.id == id) return t.namaTim;
    }
    return '-';
  }

  void clear() {
    _session++;
    pokemons = [];
    teams = [];
    box = [];
    loading = false;
    error = null;
    notifyListeners();
  }
}

final store = AppStore();
