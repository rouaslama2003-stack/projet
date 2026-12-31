import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/notes/notes_cubit.dart';

class ClassesPage extends StatelessWidget {
  const ClassesPage({super.key});

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: context.read<NotesCubit>().repo.eleves(),
    builder: (context, s) {
      if (s.hasError) return Center(child: Text('${s.error}'));
      if (!s.hasData) {
        return const Center(child: CircularProgressIndicator());
      }
      final eleves = s.data!;
      return ListView(
        children: [
          for (final c in eleves.map((e) => e.classeId).toSet())
            ExpansionTile(
              title: Text('Classe $c'),
              children: [
                for (final e in eleves.where((e) => e.classeId == c))
                  ListTile(title: Text('${e.prenom} ${e.nom}')),
              ],
            ),
        ],
      );
    },
  );
}
