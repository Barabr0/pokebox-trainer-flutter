import 'package:flutter/material.dart';
import 'package:new_task/models/model.dart';
import 'package:new_task/services/api_service.dart';
import 'package:new_task/store/store.dart';
import 'package:new_task/widgets/widget.dart';
import 'member_form.dart';

void editMember(BuildContext context, MyPokemon m) {
  showMemberForm(context,
      nomorUrut: m.nomorUrut,
      name: m.namaPokemon,
      memberId: m.id,
      teamId: m.battleTeamId,
      peran: m.peranTim);
}

Future<void> deleteMember(BuildContext context, MyPokemon m) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (dialog) => AlertDialog(
      title: Text('Lepas ${title(m.namaPokemon)}?'),
      content: Text('Data di ${store.teamName(m.battleTeamId)} akan dihapus.'),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Batal')),
        FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('Hapus')),
      ],
    ),
  );
  if (ok != true) return;
  try {
    await api.deleteMyPokemon(m.id);
    await store.reloadBox();
  } catch (e) {
    if (context.mounted) showMessage(context, '$e');
  }
}
