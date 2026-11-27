import 'package:flutter/material.dart';
import 'package:new_task/store/store.dart';
import 'pokebox_screen.dart';
import 'pokedex_screen.dart';
import 'teams_screen.dart';

class HomeScreen extends StatefulWidget {
  final Future<void> Function() onLogout;
  const HomeScreen({super.key, required this.onLogout});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => store.loadAll());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
            children: [
              const Icon(Icons.catching_pokemon, color: Colors.red, size: 28),
              const SizedBox(width: 8),
              Text(const ['Pokedex', 'Pokebox', 'Tim'][_index]),
            ],),
        actions: [
          IconButton(
              tooltip: 'Keluar',
              onPressed: widget.onLogout,
              icon: const Icon(Icons.logout)),
        ],
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: store,
          builder: (context, _) {
            if (store.loading && store.pokemons.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }
            if (store.error != null) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(store.error!, textAlign: TextAlign.center),
                      const SizedBox(height: 12),
                      FilledButton(
                          onPressed: store.loadAll,
                          child: const Text('Coba lagi')),
                    ],
                  ),
                ),
              );
            }
            // Tidak const, supaya ikut dibangun ulang saat store berubah
            return <Widget>[PokedexScreen(), PokeboxScreen(), TeamsScreen()][_index];
          },
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.grid_view), label: 'Pokedex'),
          NavigationDestination(icon: Icon(Icons.inventory_2), label: 'Pokebox'),
          NavigationDestination(icon: Icon(Icons.groups), label: 'Tim'),
        ],
      ),
    );
  }
}
