class Pokemon {
  final int nomorUrut;
  final String name;
  final String sprite;
  final List<String> tipe;

  Pokemon({
    required this.nomorUrut,
    required this.name,
    this.sprite = '',
    this.tipe = const [],
  });

  factory Pokemon.fromJson(Map<String, dynamic> j) => Pokemon(
        nomorUrut: j['nomor_urut'] as int,
        name: j['name'] as String,
        sprite: j['gambar_sprite'] as String? ?? '',
        tipe: List<String>.from(j['tipe'] as List? ?? const []),
      );
}

/// Baris tabel battle_teams
class BattleTeam {
  final int id;
  final String namaTim;

  BattleTeam({required this.id, required this.namaTim});

  factory BattleTeam.fromJson(Map<String, dynamic> j) =>
      BattleTeam(id: j['id'] as int, namaTim: j['nama_tim'] as String);
}

/// Baris tabel my_pokemons
class MyPokemon {
  final int id;
  final int battleTeamId;
  final String namaPokemon;
  final int nomorUrut;
  final String peranTim;

  MyPokemon({
    required this.id,
    required this.battleTeamId,
    required this.namaPokemon,
    required this.nomorUrut,
    required this.peranTim,
  });

  factory MyPokemon.fromJson(Map<String, dynamic> j) => MyPokemon(
        id: j['id'] as int,
        battleTeamId: j['battle_team_id'] as int,
        namaPokemon: j['nama_pokemon'] as String,
        nomorUrut: j['nomor_urut'] as int,
        peranTim: j['peran_tim'] as String,
      );
}
