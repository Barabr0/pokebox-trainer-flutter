import 'package:flutter/material.dart';

import '../models/model.dart';
import '../routes/app_routing.dart';
import '../services/api_service.dart';
import '../services/collection_store.dart';
import '../widgets/common.dart';

/// CRUD 2 tabel: Pokebox (Tabel 2) dan Tim (Tabel 1)
class CollectionScreen extends StatefulWidget {
  const CollectionScreen({super.key});

  @override
  State<CollectionScreen> createState() => _CollectionScreenState();
}

class _CollectionScreenState extends State<CollectionScreen> {
  int? _filter; // null = semua tim

  Future<void> _delete(Future<void> Function() action) async {
    try {
      await action();
      await collection.load();
    } catch (e) {
      if (mounted) showMessage(context, '$e');
    }
  }

  Future<void> _teamForm([BattleTeam? team]) async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _TeamDialog(team: team),
    );
  }

  void _itemForm([MyPokemon? item]) {
    Navigator.pushNamed(context, AppRouting.itemForm,
        arguments: ItemFormArgs(item: item));
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          const TabBar(tabs: [Tab(text: 'Pokebox'), Tab(text: 'Tim')]),
          Expanded(
            child: ListenableBuilder(
              listenable: collection,
              builder: (context, _) {
                if (collection.loading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (collection.error != null) {
                  return ErrorRetry(collection.error!,
                      onRetry: collection.load);
                }
                return TabBarView(children: [_itemsTab(), _teamsTab()]);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _itemsTab() {
    final teams = collection.teams;
    final filter = teams.any((t) => t.id == _filter) ? _filter : null;
    final items = collection.items
        .where((m) => filter == null || m.battleTeamId == filter)
        .toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Row(
            children: [
              Expanded(
                child: DropdownButton<int>(
                  isExpanded: true,
                  // 0 berarti semua tim
                  value: filter ?? 0,
                  items: [
                    const DropdownMenuItem(value: 0, child: Text('Semua tim')),
                    for (final t in teams)
                      DropdownMenuItem(value: t.id, child: Text(t.name)),
                  ],
                  onChanged: (v) =>
                      setState(() => _filter = v == 0 ? null : v),
                ),
              ),
              const SizedBox(width: 12),
              FilledButton.icon(
                  onPressed: _itemForm,
                  icon: const Icon(Icons.add),
                  label: const Text('Item')),
            ],
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: collection.load,
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(12),
              itemCount: items.isEmpty ? 1 : items.length,
              itemBuilder: (context, i) {
                if (items.isEmpty) {
                  return const Padding(
                      padding: EdgeInsets.all(32),
                      child: Text('Belum ada Pokemon.',
                          textAlign: TextAlign.center));
                }
                final m = items[i];
                return Card(
                  child: ListTile(
                    leading: NetworkPicture(m.image, size: 56),
                    title: Text(m.title),
                    subtitle: Text([
                      '${formatNumber(m.nomorUrut)} ${titleCase(m.namaPokemon)}',
                      '${collection.teamName(m.battleTeamId)} - ${m.peranTim}',
                      if (m.notes != null) m.notes!,
                    ].join('\n')),
                    isThreeLine: true,
                    trailing: _menu(
                      onEdit: () => _itemForm(m),
                      onDelete: () async {
                        if (await confirm(context, 'Hapus ${m.title}?',
                            'Item akan dihapus dari Pokebox.')) {
                          await _delete(() => api.deleteItem(m.id));
                        }
                      },
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _teamsTab() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
                onPressed: _teamForm,
                icon: const Icon(Icons.add),
                label: const Text('Tambah tim')),
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: collection.load,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                for (final t in collection.teams) _teamTile(t),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _teamTile(BattleTeam team) {
    final members =
        collection.items.where((m) => m.battleTeamId == team.id).toList();
    final note = switch (team.name) {
      'Tim Utama' => 'Dipakai bertarung',
      'Tim Latihan' => 'Sedang dilatih',
      'Cadangan' => 'Disimpan',
      _ => 'Tim buatan sendiri',
    };

    return Card(
      key: ValueKey(team.id),
      child: ExpansionTile(
        leading: const Icon(Icons.groups),
        title: Text(team.name),
        subtitle: Text('$note - ${members.length} Pokemon'),
        children: [
          for (final m in members)
            ListTile(
              leading: NetworkPicture(m.image, size: 44),
              title: Text(m.title),
              subtitle: Text(m.peranTim),
              onTap: () => _itemForm(m),
            ),
          OverflowBar(
            alignment: MainAxisAlignment.end,
            children: [
              TextButton.icon(
                  onPressed: () => _teamForm(team),
                  icon: const Icon(Icons.edit),
                  label: const Text('Edit tim')),
              TextButton.icon(
                  onPressed: () async {
                    if (await confirm(context, 'Hapus ${team.name}?',
                        '${members.length} Pokemon di tim ini ikut terhapus.')) {
                      await _delete(() => api.deleteTeam(team.id));
                    }
                  },
                  icon: const Icon(Icons.delete),
                  label: const Text('Hapus tim')),
            ],
          ),
        ],
      ),
    );
  }

  Widget _menu(
      {required VoidCallback onEdit, required VoidCallback onDelete}) {
    return PopupMenuButton<String>(
      onSelected: (v) {
        if (v == 'edit') {
          onEdit();
        } else {
          onDelete();
        }
      },
      itemBuilder: (_) => const [
        PopupMenuItem(value: 'edit', child: Text('Edit')),
        PopupMenuItem(value: 'delete', child: Text('Hapus')),
      ],
    );
  }
}

class _TeamDialog extends StatefulWidget {
  final BattleTeam? team;
  const _TeamDialog({this.team});

  @override
  State<_TeamDialog> createState() => _TeamDialogState();
}

class _TeamDialogState extends State<_TeamDialog> {
  late final _name = TextEditingController(text: widget.team?.name ?? '');
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_name.text.trim().isEmpty) {
      setState(() => _error = 'Nama tim wajib diisi');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await api.saveTeam(_name.text.trim(), id: widget.team?.id);
    } catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = '$e';
        });
      }
      return;
    }
    if (!mounted) return;
    Navigator.pop(context);
    await collection.load();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.team == null ? 'Tambah tim' : 'Edit tim'),
      content: TextField(
        controller: _name,
        maxLength: 100,
        decoration:
            InputDecoration(labelText: 'Nama tim', errorText: _error),
      ),
      actions: [
        TextButton(
            onPressed: _busy ? null : () => Navigator.pop(context),
            child: const Text('Batal')),
        FilledButton(
            onPressed: _busy ? null : _save,
            child: Text(_busy ? 'Menyimpan...' : 'Simpan')),
      ],
    );
  }
}
