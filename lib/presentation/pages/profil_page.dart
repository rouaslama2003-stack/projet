import 'package:flutter/material.dart';

import '../../core/constants/accessibilite.dart';
import '../../domain/entities/app_user.dart';

class ProfilPage extends StatelessWidget {
  final AppUser user;
  const ProfilPage(this.user, {super.key});

  @override
  Widget build(BuildContext context) => ListView(
    children: [
      ListTile(title: const Text('Nom'), subtitle: Text(user.nom)),
      ListTile(title: const Text('Rôle'), subtitle: Text(user.role)),
      if (user.classeId != null)
        ListTile(title: const Text('Classe'), subtitle: Text(user.classeId!)),
      if (user.matieres.isNotEmpty)
        ListTile(
          title: const Text('Matières'),
          subtitle: Text(user.matieres.join(', ')),
        ),
      ValueListenableBuilder(
        valueListenable: modeDaltonien,
        builder: (_, actif, child) => SwitchListTile(
          title: const Text('Mode daltonien'),
          value: actif,
          onChanged: (v) => modeDaltonien.value = v,
        ),
      ),
    ],
  );
}
