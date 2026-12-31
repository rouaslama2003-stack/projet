import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/note.dart';

Note noteFromMap(String id, Map<String, dynamic> m) => Note(
      id: id,
      eleveId: m['eleveId'] ?? '',
      matiereId: m['matiereId'] ?? '',
      professeurId: m['professeurId'] ?? '',
      valeur: (m['valeur'] as num? ?? 0).toDouble(),
      coefficient: (m['coefficient'] as num? ?? 1).toDouble(),
      date: (m['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      // Les anciennes notes n'ont pas ces champs : valeurs par défaut.
      typeEvaluation: TypeEvaluation.values.asNameMap()[m['typeEvaluation']] ??
          TypeEvaluation.devoir,
      commentaire: m['commentaire'] ?? '',
      competenceId: m['competenceId'],
    );

Map<String, dynamic> noteToMap(Note n) => {
      'eleveId': n.eleveId,
      'matiereId': n.matiereId,
      'professeurId': n.professeurId,
      'valeur': n.valeur,
      'coefficient': n.coefficient,
      'date': Timestamp.fromDate(n.date),
      'typeEvaluation': n.typeEvaluation.name,
      'commentaire': n.commentaire,
      'competenceId': n.competenceId,
    };
