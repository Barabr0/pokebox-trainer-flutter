import 'package:flutter/material.dart';
import 'package:new_task/services/api_service.dart';
import 'package:new_task/store/store.dart';
import 'package:new_task/widgets/widget.dart';


/// Form simpan (member == null) atau edit data my_pokemons
Future<void> showMemberForm(
  BuildContext context, {
  required int nomorUrut,
  required String name,
  int? memberId,
  int? teamId,
  String? peran,
}) async {
  if (store.teams.isEmpty) {
    showMessage(context, 'Belum ada tim. Jalankan BattleTeamSeeder.');
    return;
  }
  final saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _MemberForm(
        nomorUrut: nomorUrut,
        name: name,
        memberId: memberId,
        teamId: teamId ?? store.teams.first.id,
        peran: peran ?? ''),
  );
  if (saved == true && context.mounted) {
    showMessage(context, '${title(name)} berhasil disimpan');
  }
}

class _MemberForm extends StatefulWidget {
  final int nomorUrut;
  final String name;
  final int? memberId;
  final int teamId;
  final String peran;

  const _MemberForm({
    required this.nomorUrut,
    required this.name,
    required this.memberId,
    required this.teamId,
    required this.peran,
  });

  @override
  State<_MemberForm> createState() => _MemberFormState();
}

class _MemberFormState extends State<_MemberForm> {
  late int _teamId = widget.teamId;
  late final _peran = TextEditingController(text: widget.peran);
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _peran.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_peran.text.trim().isEmpty) {
      setState(() => _error = 'Peran tim wajib diisi');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await api.saveMyPokemon(
        id: widget.memberId,
        teamId: _teamId,
        nomorUrut: widget.nomorUrut,
        peran: _peran.text.trim(),
      );
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = '$e';
          _busy = false;
        });
      }
      return;
    }
    // Data sudah tersimpan; gagal memuat ulang tidak dianggap gagal simpan
    try {
      await store.reloadBox();
    } catch (_) {}
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
          20, 20, 20, 20 + MediaQuery.of(context).viewInsets.bottom),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('${widget.memberId == null ? 'Simpan' : 'Edit'} ${title(widget.name)}',
              style:
                  const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          const Text('Pilih tim'),
          Wrap(
            spacing: 8,
            children: [
              for (final t in store.teams)
                ChoiceChip(
                  label: Text(t.namaTim),
                  selected: _teamId == t.id,
                  onSelected: (_) => setState(() => _teamId = t.id),
                ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _peran,
            maxLength: 50,
            decoration: const InputDecoration(
                labelText: 'Peran tim', hintText: 'Attacker, Defender, ...'),
          ),
          if (_error != null)
            Text(_error!, style: const TextStyle(color: Colors.red)),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: _busy ? null : _save,
            child: Text(_busy ? 'Menyimpan...' : 'Simpan'),
          ),
        ],
      ),
    );
  }
}
