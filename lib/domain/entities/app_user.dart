class AppUser {
  final String uid, nom, role;
  final List<String> matieres; // professeur
  final String? enfantId; // parent
  final String? classeId; // élève
  const AppUser(this.uid, this.nom, this.role, this.matieres, this.enfantId,
      [this.classeId]);
}
