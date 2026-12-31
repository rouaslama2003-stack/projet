import 'package:flutter/material.dart';

import '../../domain/entities/app_user.dart';
import '../../domain/entities/module.dart';
import '../widgets/liste_page.dart';
import 'messagerie_page.dart';
import 'module_page.dart';

class PlusPage extends StatelessWidget {
  final AppUser user;
  const PlusPage(this.user, {super.key});

  @override
  Widget build(BuildContext context) {
    final role = user.role;
    final admin = role == 'admin';
    final prof = role == 'professeur';
    final vie = admin || role == 'vie_scolaire';
    final famille = role == 'eleve' || role == 'parent';

    Widget module(Module m, bool ecriture) =>
        ModulePage(m, user, ecriture: ecriture);

    final entrees = <(String, Widget)>[
      if (!prof) ('Messagerie', MessageriePage(user)),
      if (famille) ('Absences', module(Module.absences, false)),
      if (famille || prof) ('Annonces', ListePage('annonces', ecriture: prof)),
      if (prof) ('Devoirs', module(Module.devoirs, true)),
      if (prof) ('Emploi du temps', module(Module.seances, false)),
      ('Événements', module(Module.evenements, vie)),
      if (role != 'vie_scolaire')
        ('Compétences', module(Module.competences, admin || prof)),
      if (role != 'vie_scolaire')
        ('Cahier de textes', module(Module.cahier, admin || prof)),
      if (!prof) ('Sanctions', module(Module.sanctions, vie)),
      if (admin) ('Classes', module(Module.classes, true)),
      if (admin) ('Périodes', module(Module.periodes, true)),
    ];
    return ListView(
      children: [
        for (final e in entrees)
          ListTile(
            title: Text(e.$1),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => Scaffold(
                  appBar: AppBar(title: Text(e.$1)),
                  body: e.$2,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
