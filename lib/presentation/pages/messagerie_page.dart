import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repositories/messagerie_repository_impl.dart';
import '../../domain/entities/app_user.dart';
import '../blocs/communication/messagerie_cubit.dart';

class MessageriePage extends StatelessWidget {
  final AppUser user;
  const MessageriePage(this.user, {super.key});

  Future<void> ecrire(BuildContext context) async {
    final repo = context.read<MessagerieCubit>().repo;
    final messenger = ScaffoldMessenger.of(context);
    try {
      final contacts = await repo.contacts(user);
      if (!context.mounted) return;
      String? pour;
      var texte = '';
      final ok = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: const Text('Nouveau message'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'Destinataire'),
                items: [
                  for (final e in contacts.entries)
                    DropdownMenuItem(value: e.key, child: Text(e.value)),
                ],
                onChanged: (v) => pour = v,
              ),
              TextField(
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Message'),
                onChanged: (v) => texte = v,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Envoyer'),
            ),
          ],
        ),
      );
      if (ok == true && pour != null && texte.trim().isNotEmpty) {
        await repo.envoyer(user, pour!, contacts[pour]!, texte.trim());
      }
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => MessagerieCubit(MessagerieRepositoryImpl(), user),
    child: BlocBuilder<MessagerieCubit, MessagerieState>(
      builder: (context, state) => Scaffold(
        body: ListView(
          children: [
            if (state.erreur != null) ListTile(title: Text(state.erreur!)),
            for (final m in state.messages)
              Card(
                child: ListTile(
                  title: Text('${m['texte']}'),
                  subtitle: Text(
                    m['de'] == user.uid
                        ? 'À ${m['pourNom']}'
                        : 'De ${m['deNom']}',
                  ),
                ),
              ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          heroTag: null,
          onPressed: () => ecrire(context),
          child: const Icon(Icons.edit),
        ),
      ),
    ),
  );
}
