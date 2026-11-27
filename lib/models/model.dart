import '../constants/api_constant.dart';

/// Item dari daftar Public API
class Pokemon {
  final int number;
  final String name;
  final String url;

  Pokemon({required this.number, required this.name, required this.url});

  factory Pokemon.fromJson(Map<String, dynamic> j) {
    final url = j['url'] as String;
    final id = Uri.parse(url).pathSegments.lastWhere((s) => s.isNotEmpty);
    return Pokemon(number: int.parse(id), name: j['name'] as String, url: url);
  }

  String get sprite => ApiConstant.sprite(number);
}

/// Detail dari Public API
class PokemonDetail {
  final List<String> types;
  final List<String> abilities;
  final Map<String, int> stats;
  final double heightM;
  final double weightKg;

  PokemonDetail({
    required this.types,
    required this.abilities,
    required this.stats,
    required this.heightM,
    required this.weightKg,
  });

  factory PokemonDetail.fromJson(Map<String, dynamic> j) => PokemonDetail(
        types: [for (final t in j['types'] as List) t['type']['name'] as String],
        abilities: [
          for (final a in j['abilities'] as List) a['ability']['name'] as String
        ],
        stats: {
          for (final s in j['stats'] as List)
            s['stat']['name'] as String: s['base_stat'] as int
        },
        heightM: (j['height'] as num) / 10,
        weightKg: (j['weight'] as num) / 10,
      );
}

/// Tabel 1: battle_teams
class BattleTeam {
  final int id;
  final String name;

  BattleTeam({required this.id, required this.name});

  factory BattleTeam.fromJson(Map<String, dynamic> j) =>
      BattleTeam(id: j['id'] as int, name: j['name'] as String);
}

/// Tabel 2: my_pokemons
class MyPokemon {
  final int id;
  final int battleTeamId;
  final String title;
  final String? notes;
  final String? imageUrl;
  final String namaPokemon;
  final int nomorUrut;
  final String peranTim;

  MyPokemon({
    required this.id,
    required this.battleTeamId,
    required this.title,
    required this.notes,
    required this.imageUrl,
    required this.namaPokemon,
    required this.nomorUrut,
    required this.peranTim,
  });

  factory MyPokemon.fromJson(Map<String, dynamic> j) => MyPokemon(
        id: j['id'] as int,
        battleTeamId: j['battle_team_id'] as int,
        title: j['title'] as String,
        notes: j['notes'] as String?,
        imageUrl: j['image_url'] as String?,
        namaPokemon: j['nama_pokemon'] as String,
        nomorUrut: j['nomor_urut'] as int,
        peranTim: j['peran_tim'] as String,
      );

  String get image => imageUrl ?? ApiConstant.sprite(nomorUrut);
}

/// Argumen untuk form item
class ItemFormArgs {
  final MyPokemon? item; // terisi saat edit
  final Pokemon? pokemon; // terisi saat simpan dari detail
  const ItemFormArgs({this.item, this.pokemon});
}
