import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:printing/printing.dart';

import '../../data/repositories/module_repository_impl.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/entities/module.dart';
import '../blocs/module_cubit.dart';

class EmploiPage extends StatelessWidget {
  final AppUser user;
  const EmploiPage(this.user, {super.key});
  static const jours = [
    'Lundi',
    'Mardi',
    'Mercredi',
    'Jeudi',
    'Vendredi',
    'Samedi',
  ];

  // Fichier .ics : séances d'une heure, répétées chaque semaine.
  Future<void> exporter(List<Map<String, dynamic>> seances) async {
    String format(DateTime d) =>
        '${d.toIso8601String().replaceAll(RegExp('[-:]'), '').substring(0, 13)}00';
    final maintenant = DateTime.now();
    final lignes = ['BEGIN:VCALENDAR', 'VERSION:2.0', 'PRODID:-//EduLycee//FR'];
    for (final s in seances) {
      final jour =
          jours.indexWhere(
            (j) => j.toLowerCase() == '${s['jour']}'.toLowerCase(),
          ) +
          1;
      final heure = '${s['heure']}'.split(':');
      final h = int.tryParse(heure.first);
      if (jour == 0 || h == null) continue;
      final debut = DateTime(
        maintenant.year,
        maintenant.month,
        maintenant.day + (jour - maintenant.weekday) % 7,
        h,
        int.tryParse(heure.last) ?? 0,
      );
      lignes.addAll([
        'BEGIN:VEVENT',
        'UID:${s['_id']}@edulycee',
        'DTSTAMP:${format(maintenant)}',
        'DTSTART:${format(debut)}',
        'DTEND:${format(debut.add(const Duration(hours: 1)))}',
        'RRULE:FREQ=WEEKLY',
        'SUMMARY:${s['matiereId']}',
        'LOCATION:Salle ${s['salle']}',
        'END:VEVENT',
      ]);
    }
    lignes.add('END:VCALENDAR');
    await Printing.sharePdf(
      bytes: utf8.encode(lignes.join('\r\n')),
      filename: 'emploi.ics',
    );
  }

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => ModuleCubit(ModuleRepositoryImpl(), Module.seances, user),
    child: BlocBuilder<ModuleCubit, ModuleState>(
      builder: (context, state) => DefaultTabController(
        length: jours.length,
        child: Column(
          children: [
            TabBar(
              isScrollable: true,
              tabs: [for (final j in jours) Tab(text: j)],
            ),
            if (state.items.isNotEmpty)
              TextButton.icon(
                icon: const Icon(Icons.event),
                label: const Text('Exporter vers mon calendrier'),
                onPressed: () => exporter(state.items),
              ),
            if (state.erreur != null) Text(state.erreur!),
            Expanded(
              child: TabBarView(
                children: [
                  for (final j in jours)
                    ListView(
                      children: [
                        for (final s
                            in state.items
                                .where(
                                  (s) =>
                                      '${s['jour']}'.toLowerCase() ==
                                      j.toLowerCase(),
                                )
                                .toList()
                              ..sort(
                                (a, b) =>
                                    '${a['heure']}'.compareTo('${b['heure']}'),
                              ))
                          Card(
                            child: ListTile(
                              leading: Text('${s['heure']}'),
                              title: Text('${s['matiereId']}'),
                              subtitle: Text(
                                'Salle ${s['salle']}, ${s['professeur']}',
                              ),
                            ),
                          ),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
