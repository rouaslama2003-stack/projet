import '../entities/app_user.dart';

abstract class ModuleRepository {
  Stream<List<Map<String, dynamic>>> lire(
    String collection,
    String filtre,
    AppUser user,
  );
  Future<Map<String, String>> eleves();
  Future<void> ajouter(String collection, Map<String, dynamic> donnees);
  Future<void> modifier(
    String collection,
    String id,
    Map<String, dynamic> donnees,
  );
  Future<void> supprimer(String collection, String id);
}
