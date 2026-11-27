import 'package:flutter/material.dart';
import 'package:new_task/models/model.dart';
import 'package:new_task/store/store.dart';
import 'package:new_task/widgets/widget.dart';
import 'member_actions.dart';

class TeamsScreen extends StatelessWidget {
  const TeamsScreen({super.key});

  // Keterangan sesuai nama tim dari tabel battle_teams
  (IconData, String) _style(String name) => switch (name) {
        'Tim Utama' => (Icons.sports_mma, 'Dipakai bertarung'),
        'Tim Latihan' => (Icons.fitness_center, 'Sedang dilatih'),
        'Cadangan' => (Icons.inventory_2, 'Disimpan'),
        _ => (Icons.groups, 'Tim lainnya'),
      };

  @override
  Widget build(BuildContext page) {
    return RefreshIndicator(
      onRefresh: store.loadAll,
      child: ListView(
        padding: const EdgeInsets.all(16),
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          if (store.teams.isEmpty)
            const Text('Belum ada tim. Jalankan BattleTeamSeeder.'),
          for (final team in store.teams) _teamCard(page, team),
        ],
      ),
    );
  }

  Widget _teamCard(BuildContext page, BattleTeam team) {
    final members =
        store.box.where((m) => m.battleTeamId == team.id).toList();
    final (icon, note) = _style(team.namaTim);

    return Card(
      key: ValueKey(team.id),
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        initiallyExpanded: true,
        leading: Icon(icon),
        title: Text(team.namaTim,
            style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('$note - ${members.length} Pokemon'),
        children: [
          if (members.isEmpty)
            const Padding(
                padding: EdgeInsets.all(16),
                child: Text('Belum ada anggota.')),
          for (final m in members)
            ListTile(
              leading: CircleAvatar(
                radius: 26,
                backgroundColor: colorFor(
                    store.pokemonByNumber(m.nomorUrut)?.tipe ?? const []),
                child: Sprite(
                    store.pokemonByNumber(m.nomorUrut)?.sprite ?? '',
                    size: 48),
              ),
              title: Text(title(m.namaPokemon)),
              subtitle: Text('${number(m.nomorUrut)} - ${m.peranTim}'),
              trailing: PopupMenuButton<String>(
                onSelected: (v) {
                  if (v == 'edit') {
                    editMember(page, m);
                  } else {
                    deleteMember(page, m);
                  }
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'edit', child: Text('Edit / pindah tim')),
                  PopupMenuItem(value: 'delete', child: Text('Hapus')),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
