import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/utils/bulletin.dart';
import '../../core/utils/moyenne.dart';
import '../blocs/notes/notes_cubit.dart';
import '../widgets/courbe_notes.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<NotesCubit>().state;
    final matieres = state.notes.map((n) => n.matiereId).toSet();
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        if (state.erreur != null) Text(state.erreur!),
        Card(
          child: ListTile(
            title: const Text('Moyenne générale'),
            subtitle: Text('${state.notes.length} note(s)'),
            trailing: Text(moyenne(state.notes).toStringAsFixed(2)),
          ),
        ),
        if (state.notes.isNotEmpty)
          FilledButton.icon(
            icon: const Icon(Icons.picture_as_pdf),
            label: const Text('Bulletin PDF'),
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(context);
              final user = context.read<NotesCubit>().user;
              try {
                await exporterBulletin(
                  user.role == 'eleve' ? 'Élève : ${user.nom}' : '',
                  state.notes,
                );
              } catch (e) {
                messenger.showSnackBar(SnackBar(content: Text('$e')));
              }
            },
          ),
        if (state.notes.isNotEmpty) CourbeNotes(state.notes),
        for (final m in matieres)
          Builder(
            builder: (context) {
              final valeur = moyenne(
                state.notes.where((n) => n.matiereId == m),
              );
              return ListTile(
                title: Text('$m : ${valeur.toStringAsFixed(2)}/20'),
                subtitle: LinearProgressIndicator(
                  value: valeur / 20,
                  minHeight: 10,
                ),
              );
            },
          ),
      ],
    );
  }
}
