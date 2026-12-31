import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repositories/utilisateurs_repository_impl.dart';
import '../blocs/utilisateurs_cubit.dart';

class UtilisateursPage extends StatelessWidget {
  const UtilisateursPage({super.key});

  Future<void> editer(BuildContext context, [Map<String, dynamic>? u]) async {
    final cubit = context.read<UtilisateursCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final eleves = cubit.state.where((e) => e['role'] == 'eleve').toList();
    var role = (u?['role'] ?? 'eleve') as String;
    var nom = (u?['nom'] ?? '') as String;
    var classe = (u?['classeId'] ?? '') as String;
    var matieres = List<String>.from(u?['matieres'] ?? []).join(', ');
    String? enfant = u?['enfantId'];
    if (!eleves.any((e) => e['_id'] == enfant)) enfant = null;
    var prenom = '', email = '', mdp = '';

    Widget champ(
      String label,
      String valeur,
      ValueChanged<String> change, {
      bool cache = false,
    }) => TextFormField(
      key: ValueKey(label),
      initialValue: valeur,
      obscureText: cache,
      decoration: InputDecoration(labelText: label),
      onChanged: (v) => change(v.trim()),
    );

    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, setState) => AlertDialog(
          title: Text(u == null ? 'Nouveau compte' : 'Modifier'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (u == null)
                  DropdownButtonFormField<String>(
                    initialValue: role,
                    items: [
                      for (final r in [
                        'eleve',
                        'professeur',
                        'parent',
                        'vie_scolaire',
                        'admin',
                      ])
                        DropdownMenuItem(value: r, child: Text(r)),
                    ],
                    onChanged: (v) => setState(() => role = v!),
                  ),
                champ('Nom', nom, (v) => nom = v),
                if (role == 'eleve') ...[
                  champ('Prénom (vide = inchangé)', prenom, (v) => prenom = v),
                  champ('Classe', classe, (v) => classe = v),
                ],
                if (role == 'professeur')
                  champ(
                    'Matières (séparées par ,)',
                    matieres,
                    (v) => matieres = v,
                  ),
                if (role == 'parent')
                  DropdownButtonFormField<String>(
                    initialValue: enfant,
                    decoration: const InputDecoration(labelText: 'Enfant'),
                    items: [
                      for (final e in eleves)
                        DropdownMenuItem(
                          value: e['_id'] as String,
                          child: Text('${e['nom']}'),
                        ),
                    ],
                    onChanged: (v) => enfant = v,
                  ),
                if (u == null) ...[
                  champ('Email', email, (v) => email = v),
                  champ(
                    'Mot de passe (6 min.)',
                    mdp,
                    (v) => mdp = v,
                    cache: true,
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c),
              child: const Text('Annuler'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Enregistrer'),
            ),
          ],
        ),
      ),
    );
    if (ok != true) return;
    if (nom.isEmpty ||
        (role == 'eleve' && classe.isEmpty) ||
        (role == 'eleve' && u == null && prenom.isEmpty) ||
        (role == 'parent' && enfant == null)) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Champs obligatoires manquants')),
      );
      return;
    }
    try {
      final uid =
          u?['_id'] as String? ?? await cubit.repo.creerCompte(email, mdp);
      await cubit.repo.enregistrer(
        uid,
        {
          'nom': nom,
          'role': role,
          if (role == 'eleve') 'classeId': classe,
          if (role == 'professeur')
            'matieres': matieres
                .split(',')
                .map((m) => m.trim())
                .where((m) => m.isNotEmpty)
                .toList(),
          if (role == 'parent') 'enfantId': enfant,
        },
        prenom: prenom,
        ancienEnfant: u?['enfantId'],
        nouveau: u == null,
      );
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  Future<void> supprimer(BuildContext context, Map<String, dynamic> u) async {
    final repo = context.read<UtilisateursCubit>().repo;
    final messenger = ScaffoldMessenger.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        content: Text('Supprimer ${u['nom']} ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await repo.supprimer(u);
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => UtilisateursCubit(UtilisateursRepositoryImpl()),
    child: BlocBuilder<UtilisateursCubit, List<Map<String, dynamic>>>(
      builder: (context, liste) => Scaffold(
        body: ListView(
          children: [
            for (final u in liste)
              Card(
                child: ListTile(
                  title: Text('${u['nom']}'),
                  subtitle: Text('${u['role']}'),
                  onTap: () => editer(context, u),
                  trailing: u['_id'] == FirebaseAuth.instance.currentUser?.uid
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.delete),
                          onPressed: () => supprimer(context, u),
                        ),
                ),
              ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          heroTag: null,
          onPressed: () => editer(context),
          child: const Icon(Icons.person_add),
        ),
      ),
    ),
  );
}
