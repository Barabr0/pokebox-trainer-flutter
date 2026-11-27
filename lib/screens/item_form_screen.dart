import 'package:flutter/material.dart';

import '../models/model.dart';
import '../services/api_service.dart';
import '../services/collection_store.dart';
import '../services/public_api_service.dart';
import '../widgets/common.dart';

/// Form tambah dan edit item (Tabel 2)
class ItemFormScreen extends StatefulWidget {
  final ItemFormArgs args;
  const ItemFormScreen({super.key, required this.args});

  @override
  State<ItemFormScreen> createState() => _ItemFormScreenState();
}

class _ItemFormScreenState extends State<ItemFormScreen> {
  final _form = GlobalKey<FormState>();
  late final MyPokemon? _item = widget.args.item;
  late final _title = TextEditingController(
      text: _item?.title ??
          (widget.args.pokemon == null
              ? ''
              : titleCase(widget.args.pokemon!.name)));
  late final _role = TextEditingController(text: _item?.peranTim ?? '');
  late final _notes = TextEditingController(text: _item?.notes ?? '');
  late final _image = TextEditingController(text: _item?.imageUrl ?? '');

  late int? _number = _item?.nomorUrut ?? widget.args.pokemon?.number;
  late int? _teamId = _item?.battleTeamId;
  List<Pokemon> _pokemons = [];
  bool _loading = true;
  bool _busy = false;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    try {
      final pokemons = await publicApi.getList();
      await collection.load();
      if (!mounted) return;
      setState(() {
        _pokemons = pokemons;
        _loadError = collection.error;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadError = '$e';
        _loading = false;
      });
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _role.dispose();
    _notes.dispose();
    _image.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    if (_number == null || _teamId == null) {
      showMessage(context, 'Pilih Pokemon dan tim.');
      return;
    }
    setState(() => _busy = true);
    String? text(TextEditingController c) =>
        c.text.trim().isEmpty ? null : c.text.trim();
    try {
      await api.saveItem({
        'battle_team_id': _teamId,
        'nomor_urut': _number,
        'title': text(_title),
        'peran_tim': _role.text.trim(),
        'notes': text(_notes),
        'image_url': text(_image),
      }, id: _item?.id);
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      showMessage(context, '$e');
      return;
    }
    await collection.load();
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: Text(_item == null ? 'Tambah Pokemon' : 'Edit Pokemon')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _loadError != null
              ? ErrorRetry(_loadError!, onRetry: _load)
              : _buildForm(),
    );
  }

  Widget _buildForm() {
    final teams = collection.teams;
    return Form(
      key: _form,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Data DropdownButton diambil dari Tabel 1
            InputDecorator(
              decoration: const InputDecoration(labelText: 'Tim'),
              child: DropdownButton<int>(
                isExpanded: true,
                underline: const SizedBox(),
                hint: Text(teams.isEmpty ? 'Buat tim dulu' : 'Pilih tim'),
                value: teams.any((t) => t.id == _teamId) ? _teamId : null,
                items: [
                  for (final t in teams)
                    DropdownMenuItem(value: t.id, child: Text(t.name)),
                ],
                onChanged: (v) => setState(() => _teamId = v),
              ),
            ),
            const SizedBox(height: 12),
            InputDecorator(
              decoration: const InputDecoration(labelText: 'Pokemon'),
              child: DropdownButton<int>(
                isExpanded: true,
                underline: const SizedBox(),
                hint: const Text('Pilih Pokemon'),
                value: _pokemons.any((p) => p.number == _number)
                    ? _number
                    : null,
                items: [
                  for (final p in _pokemons)
                    DropdownMenuItem(
                        value: p.number,
                        child: Text(
                            '${formatNumber(p.number)} ${titleCase(p.name)}')),
                ],
                onChanged: (v) => setState(() {
                  _number = v;
                  _title.text = titleCase(
                      _pokemons.firstWhere((p) => p.number == v).name);
                }),
              ),
            ),
            TextFormField(
              controller: _title,
              maxLength: 100,
              decoration: const InputDecoration(labelText: 'Judul / julukan'),
              validator: (v) =>
                  v!.trim().isEmpty ? 'Judul wajib diisi' : null,
            ),
            TextFormField(
              controller: _role,
              maxLength: 50,
              decoration: const InputDecoration(
                  labelText: 'Peran tim', hintText: 'Attacker, Defender'),
              validator: (v) =>
                  v!.trim().isEmpty ? 'Peran wajib diisi' : null,
            ),
            TextFormField(
              controller: _notes,
              maxLength: 1000,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Catatan'),
            ),
            TextFormField(
              controller: _image,
              maxLength: 500,
              keyboardType: TextInputType.url,
              decoration: const InputDecoration(
                  labelText: 'URL gambar (opsional)',
                  helperText: 'Kosongkan untuk memakai sprite'),
              validator: (v) {
                final s = v!.trim();
                return s.isEmpty ||
                        s.startsWith('http://') ||
                        s.startsWith('https://')
                    ? null
                    : 'Harus diawali http:// atau https://';
              },
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _busy ? null : _save,
              child: _busy
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }
}
