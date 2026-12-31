class Module {
  final String collection;
  final Map<String, String> champs;
  final String filtre;
  const Module(this.collection, this.champs, this.filtre);

  static const evenements = Module('evenements', {
    'titre': 'Titre',
    'date': 'Date (jj/mm/aaaa)',
    'lieu': 'Lieu',
  }, '');

  static const cahier = Module('cahier_textes', {
    'classeId': 'Classe',
    'matiereId': 'Matière',
    'date': 'Date (jj/mm/aaaa)',
    'contenu': 'Contenu de la séance',
  }, 'classeId');

  static const sanctions = Module('sanctions', {
    'eleveId': 'Élève',
    'date': 'Date (jj/mm/aaaa)',
    'motif': 'Motif',
    'mesure': 'Mesure',
  }, 'eleveId');

  static const classes = Module('classes', {
    'nom': 'Nom de la classe',
    'niveau': 'Niveau',
  }, '');

  static const periodes = Module('periodes', {
    'nom': 'Période',
    'debut': 'Début (jj/mm/aaaa)',
    'fin': 'Fin (jj/mm/aaaa)',
  }, '');

  static const competences = Module('competences', {
    'eleveId': 'Élève',
    'competence': 'Compétence',
    'niveau': 'Niveau (acquis, en cours, non acquis)',
  }, 'eleveId');

  static const devoirs = Module('devoirs', {
    'titre': 'Titre',
    'description': 'Description',
    'classeId': 'Classe',
    'matiereId': 'Matière',
    'dateLimite': 'Date limite (jj/mm/aaaa)',
  }, 'classeId');

  static const seances = Module('seances', {
    'jour': 'Jour',
    'heure': 'Heure',
    'matiereId': 'Matière',
    'salle': 'Salle',
    'professeur': 'Professeur',
    'classeId': 'Classe',
  }, 'classeId');

  static const absences = Module('absences', {
    'eleveId': 'Élève',
    'date': 'Date (jj/mm/aaaa)',
    'type': 'Absence ou retard',
    'motif': 'Motif',
  }, 'eleveId');
}
