import 'package:flutter/material.dart';

import '../models/model.dart';
import '../routes/app_routing.dart';
import '../services/public_api_service.dart';
import '../widgets/common.dart';

class ExploreDetailScreen extends StatefulWidget {
  final Pokemon pokemon;
  const ExploreDetailScreen({super.key, required this.pokemon});

  @override
  State<ExploreDetailScreen> createState() => _ExploreDetailScreenState();
}

class _ExploreDetailScreenState extends State<ExploreDetailScreen> {
  late Future<PokemonDetail> _future = publicApi.getDetail(widget.pokemon);

  @override
  Widget build(BuildContext context) {
    final p = widget.pokemon;
    return FutureBuilder<PokemonDetail>(
      future: _future,
      builder: (context, snapshot) {
        final detail = snapshot.data;
        final color = colorFor(detail?.types ?? const []);
        return Scaffold(
          appBar: AppBar(
            backgroundColor: color,
            foregroundColor: Colors.white,
            title: Text('${titleCase(p.name)} ${formatNumber(p.number)}'),
          ),
          body: ListView(
            children: [
              Container(
                color: color,
                padding: const EdgeInsets.all(16),
                child: Center(child: NetworkPicture(p.sprite, size: 220)),
              ),
              if (snapshot.connectionState != ConnectionState.done)
                const Padding(
                  padding: EdgeInsets.all(48),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (snapshot.hasError)
                ErrorRetry('${snapshot.error}',
                    onRetry: () => setState(() {
                          _future = publicApi.getDetail(p);
                        }))
              else if (detail != null)
                _info(context, detail, color),
            ],
          ),
        );
      },
    );
  }

  Widget _info(BuildContext context, PokemonDetail d, Color color) {
    const bold = TextStyle(fontSize: 18, fontWeight: FontWeight.bold);
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Tipe', style: bold),
          const SizedBox(height: 8),
          TypeChips(d.types, color: color),
          const SizedBox(height: 16),
          Text('Tinggi: ${d.heightM} m'),
          Text('Berat: ${d.weightKg} kg'),
          Text('Kemampuan: ${d.abilities.map(titleCase).join(', ')}'),
          const SizedBox(height: 16),
          const Text('Statistik', style: bold),
          for (final s in d.stats.entries)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                children: [
                  SizedBox(width: 120, child: Text(titleCase(s.key))),
                  SizedBox(width: 36, child: Text('${s.value}')),
                  Expanded(
                    child: LinearProgressIndicator(
                        value: (s.value / 255).clamp(0.0, 1.0), color: color),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 24),
          FilledButton.icon(
            style: FilledButton.styleFrom(
                backgroundColor: color,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(16)),
            onPressed: () async {
              final saved = await Navigator.pushNamed(
                  context, AppRouting.itemForm,
                  arguments: ItemFormArgs(pokemon: widget.pokemon));
              if (saved == true && context.mounted) {
                showMessage(context, 'Tersimpan di Pokebox');
              }
            },
            icon: const Icon(Icons.add),
            label: const Text('Simpan ke Pokebox'),
          ),
        ],
      ),
    );
  }
}
