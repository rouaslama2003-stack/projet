enum StatutScolaire { inscrit, redoublant, transfere, sorti }

class Eleve {
  final String uid, nom, prenom, classeId, photoUrl;
  final List<String> parentsIds;
  final DateTime? dateInscription;
  final StatutScolaire statut;

  const Eleve({
    required this.uid,
    required this.nom,
    required this.prenom,
    required this.classeId,
    this.photoUrl = '',
    this.parentsIds = const [],
    this.dateInscription,
    this.statut = StatutScolaire.inscrit,
  });
}
