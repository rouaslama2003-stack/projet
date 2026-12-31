import 'package:flutter/material.dart';

import '../../core/utils/moyenne.dart';
import '../../domain/entities/note.dart';

class StatistiquesPage extends StatelessWidget {
  final List<Note> notes;
  const StatistiquesPage(this.notes, {super.key});

  @override
  Widget build(BuildContext context) {
    final matieres = notes.map((n) => n.matiereId).toSet();
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        if (notes.isEmpty)
          const ListTile(title: Text('Aucune note pour le moment')),
        for (final m in matieres)
          Builder(
            builder: (_) {
              final liste = notes.where((n) => n.matiereId == m).toList();
              final valeurs = liste.map((n) => n.valeur).toList()..sort();
              final reussite =
                  valeurs.where((v) => v >= 10).length * 100 / valeurs.length;
              return Card(
                child: ListTile(
                  title: Text(m),
                  subtitle: Text(
                    'Nombre de notes : ${liste.length}\n'
                    'Moyenne : ${moyenne(liste).toStringAsFixed(2)}/20\n'
                    'Meilleure note : ${valeurs.last}\n'
                    'Note la plus basse : ${valeurs.first}\n'
                    'Notes ≥ 10 : ${reussite.toStringAsFixed(0)} %',
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}
