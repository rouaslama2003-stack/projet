abstract class UtilisateursRepository {
  Stream<List<Map<String, dynamic>>> liste();
  Future<String> creerCompte(String email, String motDePasse);
  Future<void> enregistrer(
    String uid,
    Map<String, dynamic> donnees, {
    String prenom,
    String? ancienEnfant,
    bool nouveau,
  });
  Future<void> supprimer(Map<String, dynamic> utilisateur);
}
