import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/eleve.dart';

Eleve eleveFromMap(String uid, Map<String, dynamic> m) => Eleve(
      uid: uid,
      nom: m['nom'] ?? '',
      prenom: m['prenom'] ?? '',
      classeId: m['classeId'] ?? '',
      photoUrl: m['photoUrl'] ?? '',
      parentsIds: List<String>.from(m['parentsIds'] ?? []),
      dateInscription: (m['dateInscription'] as Timestamp?)?.toDate(),
      statut: StatutScolaire.values.asNameMap()[m['statut']] ??
          StatutScolaire.inscrit,
    );
