import 'package:flutter/material.dart';

import '../models/model.dart';
import '../routes/app_routing.dart';
import '../services/public_api_service.dart';
import '../widgets/common.dart';

/// Consume Public API (ApiConstant.publicApiUrl)
class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  late Future<List<Pokemon>> _future = publicApi.getList();
  String _query = '';

  void _reload() {
    setState(() {
      _future = publicApi.getList(refresh: true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Pokemon>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return ErrorRetry('${snapshot.error}', onRetry: _reload);
        }
        final items = snapshot.data!
            .where((p) =>
                p.name.contains(_query) || '${p.number}'.contains(_query))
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
                onChanged: (v) =>
                    setState(() => _query = v.trim().toLowerCase()),
              ),
            ),
            Expanded(
              child: items.isEmpty
                  ? const Center(child: Text('Tidak ditemukan.'))
                  : GridView.builder(
                      padding: const EdgeInsets.all(16),
                      gridDelegate:
                          const SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent: 220,
                        mainAxisExtent: 200,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                      ),
                      itemCount: items.length,
                      itemBuilder: (context, i) => _PokemonCard(items[i],
                          key: ValueKey(items[i].number)),
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _PokemonCard extends StatefulWidget {
  final Pokemon pokemon;
  const _PokemonCard(this.pokemon, {super.key});

  @override
  State<_PokemonCard> createState() => _PokemonCardState();
}

class _PokemonCardState extends State<_PokemonCard> {
  late final Future<PokemonDetail> _detail =
      publicApi.getDetail(widget.pokemon);

  @override
  Widget build(BuildContext context) {
    final p = widget.pokemon;
    return FutureBuilder<PokemonDetail>(
      future: _detail,
      builder: (context, snapshot) {
        final types = snapshot.data?.types ?? const <String>[];
        return Material(
          color: colorFor(types),
          borderRadius: BorderRadius.circular(20),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            // Mengirim data item ke halaman detail
            onTap: () => Navigator.pushNamed(
                context, AppRouting.exploreDetail,
                arguments: p),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(formatNumber(p.number),
                      style: const TextStyle(
                          color: Colors.white70, fontSize: 12)),
                  Text(titleCase(p.name),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  TypeChips(types),
                  Expanded(
                      child:
                          Center(child: NetworkPicture(p.sprite, size: 100))),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
