import 'package:flutter/material.dart';

import '../services/collection_store.dart';
import '../widgets/common.dart';
import 'collection_screen.dart';
import 'explore_screen.dart';
import 'profile_about_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => collection.load());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            const BoxLogo(),
            const SizedBox(width: 8),
            Text(const ['Pokedex', 'Koleksi', 'Profil'][_index]),
          ],
        ),
      ),
      body: SafeArea(
        child: switch (_index) {
          0 => const ExploreScreen(),
          1 => const CollectionScreen(),
          _ => const ProfileAboutScreen(),
        },
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.grid_view), label: 'Pokedex'),
          NavigationDestination(
              icon: Icon(Icons.inventory_2), label: 'Koleksi'),
          NavigationDestination(icon: Icon(Icons.person), label: 'Profil'),
        ],
      ),
    );
  }
}
