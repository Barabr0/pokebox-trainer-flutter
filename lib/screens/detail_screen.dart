import 'package:flutter/material.dart';
import 'package:new_task/models/model.dart';
import 'package:new_task/services/api_service.dart';
import 'package:new_task/store/store.dart';
import 'package:new_task/widgets/widget.dart';
import 'member_form.dart';

class DetailScreen extends StatefulWidget {
  final int nomorUrut;
  const DetailScreen({super.key, required this.nomorUrut});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  late Future<Pokemon> _future = api.getPokemon(widget.nomorUrut);

  @override
  Widget build(BuildContext context) {
    final color =
        colorFor(store.pokemonByNumber(widget.nomorUrut)?.tipe ?? const []);
    return Scaffold(
      backgroundColor: color,
      appBar: AppBar(
          backgroundColor: color, foregroundColor: Colors.white, elevation: 0),
      body: FutureBuilder<Pokemon>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(
                child: CircularProgressIndicator(color: Colors.white));
          }
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('${snapshot.error}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white)),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () => setState(() {
                      _future = api.getPokemon(widget.nomorUrut);
                    }),
                    child: const Text('Coba lagi'),
                  ),
                ],
              ),
            );
          }
          final p = snapshot.data!;
          return LayoutBuilder(
            builder: (context, box) => SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: box.maxHeight),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      children: [
                        Text(title(p.name),
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 32,
                                fontWeight: FontWeight.bold)),
                        Text(number(p.nomorUrut),
                            style: const TextStyle(color: Colors.white70)),
                        Sprite(p.sprite, size: 240),
                      ],
                    ),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius:
                            BorderRadius.vertical(top: Radius.circular(32)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _info('Nomor urut', '${p.nomorUrut}'),
                          _info('Nama', title(p.name)),
                          const Text('Tipe',
                              style: TextStyle(color: Colors.grey)),
                          const SizedBox(height: 6),
                          TypeChips(p.tipe, color: color),
                          const SizedBox(height: 12),
                          FilledButton.icon(
                            style: FilledButton.styleFrom(
                                backgroundColor: color,
                                padding: const EdgeInsets.all(16)),
                            onPressed: () => showMemberForm(context,
                                nomorUrut: p.nomorUrut, name: p.name),
                            icon: const Icon(Icons.add),
                            label: const Text('Simpan ke Pokebox'),
                          ),
                        ],
                      ),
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

  Widget _info(String label, String value) => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(color: Colors.grey)),
            SelectableText(value,
                style: const TextStyle(color: Colors.black87, fontSize: 16)),
          ],
        ),
      );
}
