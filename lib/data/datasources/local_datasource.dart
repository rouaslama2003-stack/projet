// Données fictives en mémoire. Firestore prendra cette place.
class LocalDataSource {
  final notes = <Map<String, dynamic>>[
    {'eleve': 'Amine', 'matiere': 'Maths', 'type': 'Devoir', 'valeur': 14, 'coefficient': 2},
    {'eleve': 'Sarra', 'matiere': 'Physique', 'type': 'Devoir', 'valeur': 17, 'coefficient': 1},
  ];
  final seances = ['Lun 08:00 Maths, salle 12', 'Mar 10:00 Physique, labo 2'];
  final messages = ['Réunion parents vendredi'];
}
