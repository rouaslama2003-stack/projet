import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/repositories_impl.dart';
import '../blocs/communication/messages_cubit.dart';

class ListePage extends StatelessWidget {
  final String collection;
  final bool ecriture;
  const ListePage(this.collection, {super.key, this.ecriture = false});

  Future<void> ajouter(BuildContext context) async {
    final cubit = context.read<ListeCubit>();
    var texte = '';
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        content: TextField(autofocus: true, onChanged: (v) => texte = v),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Ajouter')),
        ],
      ),
    );
    if (ok == true && texte.trim().isNotEmpty) {
      await cubit.ajouter(texte.trim());
    }
  }

  @override
  Widget build(BuildContext context) => BlocProvider(
        // Sans cette clé, changer d'onglet garde la liste de l'onglet précédent.
        key: ValueKey(collection),
        create: (_) => ListeCubit(ListeRepositoryImpl(), collection),
        child: BlocBuilder<ListeCubit, List<String>>(
          builder: (context, items) => Scaffold(
            body: items.isEmpty
                ? const Center(child: Text('Rien à afficher pour le moment'))
                : ListView(children: [
                    for (final i in items) Card(child: ListTile(title: Text(i)))
                  ]),
            floatingActionButton: ecriture
                ? FloatingActionButton(
                    heroTag: null,
                    onPressed: () => ajouter(context),
                    child: const Icon(Icons.add))
                : null,
          ),
        ),
      );
}
