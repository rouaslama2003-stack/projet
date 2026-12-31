import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/utils/moyenne.dart';
import '../../domain/entities/note.dart';
import '../blocs/notes/notes_cubit.dart';

class NotesPage extends StatelessWidget {
  const NotesPage({super.key});

  Future<void> saisir(BuildContext context) async {
    final cubit = context.read<NotesCubit>();
    final messenger = ScaffoldMessenger.of(context);
    try {
      final eleves = await cubit.repo.eleves();
      if (!context.mounted) return;
      String? eleve, matiere;
      var valeur = '', coef = '', commentaire = '';
      var type = TypeEvaluation.devoir;
      String? erreur;
      final note = await showDialog<Note>(
        context: context,
        builder: (c) => StatefulBuilder(
          builder: (c, setState) => AlertDialog(
            title: const Text('Saisir une note'),
            content: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                DropdownButtonFormField<String>(
                  decoration: const InputDecoration(labelText: 'Élève'),
                  items: [
                    for (final e in eleves)
                      DropdownMenuItem(
                          value: e.uid, child: Text('${e.prenom} ${e.nom}'))
                  ],
                  onChanged: (v) => eleve = v,
                ),
                DropdownButtonFormField<String>(
                  decoration: const InputDecoration(labelText: 'Matière'),
                  items: [
                    for (final m in cubit.user.matieres)
                      DropdownMenuItem(value: m, child: Text(m))
                  ],
                  onChanged: (v) => matiere = v,
                ),
                DropdownButtonFormField<TypeEvaluation>(
                  initialValue: type,
                  decoration: const InputDecoration(labelText: 'Type'),
                  items: [
                    for (final t in TypeEvaluation.values)
                      DropdownMenuItem(value: t, child: Text(t.libelle))
                  ],
                  onChanged: (v) => type = v ?? type,
                ),
                TextField(
                    decoration: const InputDecoration(labelText: 'Note /20'),
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    onChanged: (v) => valeur = v),
                TextField(
                    decoration:
                        const InputDecoration(labelText: 'Coefficient'),
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    onChanged: (v) => coef = v),
                TextField(
                    decoration:
                        const InputDecoration(labelText: 'Appréciation'),
                    onChanged: (v) => commentaire = v),
                if (erreur != null)
                  Text(erreur!, style: const TextStyle(color: Colors.red)),
              ]),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(c),
                child: const Text('Annuler'),
              ),
              TextButton(
                onPressed: () {
                  final n = double.tryParse(valeur.replaceAll(',', '.'));
                  final k = double.tryParse(coef.replaceAll(',', '.'));
                  if (eleve == null ||
                      matiere == null ||
                      n == null ||
                      n < 0 ||
                      n > 20 ||
                      k == null ||
                      k <= 0) {
                    setState(() => erreur =
                        'Vérifiez les champs : note entre 0 et 20, coefficient > 0');
                    return;
                  }
                  Navigator.pop(
                      c,
                      Note(
                        eleveId: eleve!,
                        matiereId: matiere!,
                        professeurId: cubit.user.uid,
                        valeur: n,
                        coefficient: k,
                        date: DateTime.now(),
                        typeEvaluation: type,
                        commentaire: commentaire.trim(),
                      ));
                },
                child: const Text('Enregistrer'),
              ),
            ],
          ),
        ),
      );
      if (note != null) await cubit.repo.ajouter(note);
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<NotesCubit>().state;
    final role = context.read<NotesCubit>().user.role;
    return Scaffold(
      body: ListView(children: [
        if (state.erreur != null) ListTile(title: Text(state.erreur!)),
        if (role == 'eleve' || role == 'parent')
          ListTile(
              title: const Text('Moyenne générale'),
              trailing: Text(moyenne(state.notes).toStringAsFixed(2))),
        for (final n in state.notes)
          Card(
            child: ListTile(
              title: Text(n.matiereId),
              subtitle: Text(
                  '${n.typeEvaluation.libelle}, coef ${n.coefficient}, le ${n.date.day}/${n.date.month}'
                  '${n.commentaire.isEmpty ? '' : '\n${n.commentaire}'}'),
              trailing: Text('${n.valeur}/20'),
            ),
          ),
      ]),
      floatingActionButton: role == 'professeur'
          ? FloatingActionButton(
              heroTag: null,
              onPressed: () => saisir(context),
              child: const Icon(Icons.add))
          : null,
    );
  }
}
