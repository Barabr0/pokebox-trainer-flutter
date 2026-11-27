import 'package:flutter/material.dart';
import 'package:new_task/store/store.dart';
import 'package:new_task/widgets/widget.dart';

import 'detail_screen.dart';

class PokedexScreen extends StatefulWidget {
  const PokedexScreen({super.key});

  @override
  State<PokedexScreen> createState() => _PokedexScreenState();
}

class _PokedexScreenState extends State<PokedexScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final items = store.pokemons
        .where((p) =>
            p.name.contains(_query) || '${p.nomorUrut}'.contains(_query))
        .toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: TextFormField(
            initialValue: _query,
            decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Cari nama atau nomor'),
            onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: store.loadAll,
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              physics: const AlwaysScrollableScrollPhysics(),
              gridDelegate: pokemonGrid,
              itemCount: items.length,
              itemBuilder: (context, i) {
                final p = items[i];
                return PokemonCard(
                  nomorUrut: p.nomorUrut,
                  name: p.name,
                  sprite: p.sprite,
                  tipe: p.tipe,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => DetailScreen(nomorUrut: p.nomorUrut)),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
