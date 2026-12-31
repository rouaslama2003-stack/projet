import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/app_user.dart';
import '../../domain/entities/module.dart';
import '../blocs/auth/auth_bloc.dart';
import '../blocs/notes/notes_cubit.dart';
import '../widgets/liste_page.dart';
import 'classes_page.dart';
import 'dashboard_page.dart';
import 'messagerie_page.dart';
import 'module_page.dart';
import 'notes_page.dart';
import 'plus_page.dart';
import 'profil_page.dart';
import 'statistiques_page.dart';
import 'utilisateurs_page.dart';
import 'emploi_page.dart';

class HomePage extends StatefulWidget {
  final AppUser user;
  const HomePage({super.key, required this.user});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int index = 0;

  List<(String, IconData, Widget)> get tabs {
    final u = widget.user;
    final role = u.role;
    final admin = role == 'admin';

    final (String, IconData, Widget) profil = (
      'Profil',
      Icons.person,
      Column(
        children: [
          SizedBox(height: 290, child: ProfilPage(u)),
          const Divider(),
          Expanded(child: PlusPage(u)),
        ],
      ),
    );
    final (String, IconData, Widget) absences = (
      'Absences',
      Icons.event_busy,
      ModulePage(Module.absences, u, ecriture: admin || role == 'vie_scolaire'),
    );
    final (String, IconData, Widget) annonces = (
      'Annonces',
      Icons.campaign,
      const ListePage('annonces', ecriture: true),
    );

    return switch (role) {
      'professeur' => [
        ('Classes', Icons.dashboard, const ClassesPage()),
        ('Saisie notes', Icons.grade, const NotesPage()),
        ('Messages', Icons.chat, MessageriePage(u)),
        (
          'Statistiques',
          Icons.analytics,
          Builder(
            builder: (c) => StatistiquesPage(c.watch<NotesCubit>().state.notes),
          ),
        ),
        profil,
      ],
      'vie_scolaire' => [absences, annonces, profil],
      'admin' => [
        ('Utilisateurs', Icons.people, const UtilisateursPage()),
        (
          'Emploi',
          Icons.schedule,
          ModulePage(Module.seances, u, ecriture: true),
        ),
        absences,
        annonces,
        profil,
      ],
      _ => [
        ('Accueil', Icons.dashboard, const DashboardPage()),
        ('Notes', Icons.grade, const NotesPage()),
        ('Emploi', Icons.schedule, EmploiPage(u)),
        ('Devoirs', Icons.assignment, ModulePage(Module.devoirs, u)),
        profil,
      ],
    };
  }

  @override
  Widget build(BuildContext context) {
    final t = tabs;
    return Scaffold(
      appBar: AppBar(
        title: Text(t[index].$1),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => context.read<AuthBloc>().add(LoggedOut()),
          ),
        ],
      ),
      body: t[index].$3,
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (i) => setState(() => index = i),
        destinations: [
          for (final x in t)
            NavigationDestination(icon: Icon(x.$2), label: x.$1),
        ],
      ),
    );
  }
}
