import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repositories/module_repository_impl.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/entities/module.dart';
import '../blocs/module_cubit.dart';

class ModulePage extends StatelessWidget {
  final Module module;
  final AppUser user;
  final bool ecriture;
  const ModulePage(this.module, this.user, {super.key, this.ecriture = false});

  Future<void> editer(
    BuildContext context, [
    Map<String, dynamic>? item,
  ]) async {
    final cubit = context.read<ModuleCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final valeurs = <String, String>{
      for (final k in module.champs.keys) k: '${item?[k] ?? ''}',
    };
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(item == null ? 'Ajouter' : 'Modifier'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final champ in module.champs.entries)
                if (champ.key == 'eleveId')
                  DropdownButtonFormField<String>(
                    initialValue:
                        cubit.state.eleves.containsKey(valeurs[champ.key])
                        ? valeurs[champ.key]
                        : null,
                    decoration: InputDecoration(labelText: champ.value),
                    items: [
                      for (final e in cubit.state.eleves.entries)
                        DropdownMenuItem(value: e.key, child: Text(e.value)),
                    ],
                    onChanged: (v) => valeurs[champ.key] = v ?? '',
                  )
                else
                  TextFormField(
                    initialValue: valeurs[champ.key],
                    decoration: InputDecoration(labelText: champ.value),
                    onChanged: (v) => valeurs[champ.key] = v.trim(),
                  ),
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
    );
    if (ok != true) return;
    if (valeurs.values.any((v) => v.isEmpty)) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Tous les champs sont obligatoires')),
      );
      return;
    }
    try {
      if (item == null) {
        await cubit.ajouter(valeurs);
      } else {
        await cubit.repo.modifier(
          module.collection,
          item['_id'] as String,
          valeurs,
        );
      }
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  Future<void> supprimer(BuildContext context, String id) async {
    final cubit = context.read<ModuleCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        content: const Text('Supprimer cet élément ?'),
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
      await cubit.supprimer(id);
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  @override
  Widget build(BuildContext context) => BlocProvider(
    key: ValueKey(module.collection),
    create: (_) => ModuleCubit(ModuleRepositoryImpl(), module, user),
    child: BlocBuilder<ModuleCubit, ModuleState>(
      builder: (context, state) => Scaffold(
        body: ListView(
          children: [
            if (state.erreur != null) ListTile(title: Text(state.erreur!)),
            if (state.erreur == null && state.items.isEmpty)
              const ListTile(title: Text('Rien à afficher pour le moment')),
            for (final item in state.items)
              Card(
                child: ListTile(
                  onTap: ecriture ? () => editer(context, item) : null,
                  title: Text(
                    [
                      for (final champ in module.champs.entries)
                        '${champ.value} : ${champ.key == 'eleveId' ? state.eleves[item[champ.key]] ?? (user.role == 'parent' ? 'Mon enfant' : user.nom) : item[champ.key] ?? '-'}',
                    ].join('\n'),
                  ),
                  trailing: ecriture
                      ? IconButton(
                          icon: const Icon(Icons.delete),
                          onPressed: () =>
                              supprimer(context, item['_id'] as String),
                        )
                      : null,
                ),
              ),
          ],
        ),
        floatingActionButton: ecriture
            ? FloatingActionButton(
                heroTag: null,
                onPressed: () => editer(context),
                child: const Icon(Icons.add),
              )
            : null,
      ),
    ),
  );
}
