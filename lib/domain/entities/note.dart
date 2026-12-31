enum TypeEvaluation {
  devoir('Devoir'),
  controle('Contrôle'),
  examen('Examen'),
  oral('Oral'),
  tp('TP');

  final String libelle;
  const TypeEvaluation(this.libelle);
}

class Note {
  final String id, eleveId, matiereId, professeurId, commentaire;
  final double valeur, coefficient;
  final TypeEvaluation typeEvaluation;
  final DateTime date;
  final String? competenceId;

  const Note({
    this.id = '',
    required this.eleveId,
    required this.matiereId,
    required this.professeurId,
    required this.valeur,
    required this.coefficient,
    required this.date,
    this.typeEvaluation = TypeEvaluation.devoir,
    this.commentaire = '',
    this.competenceId,
  });
}
