import 'package:flutter/material.dart';
import 'package:new_task/store/store.dart';
import 'package:new_task/widgets/widget.dart';
import 'member_actions.dart';

/// Semua Pokemon yang tersimpan. Ketuk kartu untuk edit atau hapus.
class PokeboxScreen extends StatelessWidget {
  const PokeboxScreen({super.key});

  @override
  Widget build(BuildContext page) {
    return RefreshIndicator(
      onRefresh: store.loadAll,
      child: store.box.isEmpty
          ? ListView(physics: const AlwaysScrollableScrollPhysics(), children: const [
              Padding(
                padding: EdgeInsets.all(48),
                child: Text(
                    'Pokebox masih kosong.\nPilih Pokemon di Pokedex lalu simpan.',
                    textAlign: TextAlign.center),
              ),
            ])
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              physics: const AlwaysScrollableScrollPhysics(),
              gridDelegate: pokemonGrid,
              itemCount: store.box.length,
              itemBuilder: (context, i) {
                final m = store.box[i];
                return PokemonCard(
                  nomorUrut: m.nomorUrut,
                  name: m.namaPokemon,
                  sprite: store.pokemonByNumber(m.nomorUrut)?.sprite ?? '',
                  tipe: store.pokemonByNumber(m.nomorUrut)?.tipe ?? const [],
                  subtitle:
                      '${store.teamName(m.battleTeamId)} - ${m.peranTim}',
                  onTap: () => showModalBottomSheet(
                    context: context,
                    builder: (sheet) => SafeArea(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ListTile(
                            leading: const Icon(Icons.edit),
                            title: const Text('Edit tim dan peran'),
                            onTap: () {
                              Navigator.pop(sheet);
                              editMember(page, m);
                            },
                          ),
                          ListTile(
                            leading: const Icon(Icons.delete),
                            title: const Text('Hapus dari Pokebox'),
                            onTap: () {
                              Navigator.pop(sheet);
                              deleteMember(page, m);
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
