import '../entities/app_user.dart';
import '../entities/eleve.dart';
import '../entities/note.dart';

abstract class AuthRepository {
  Future<AppUser> connecter(String email, String motDePasse, String role);
  Future<AppUser?> utilisateurActuel();
  Future<void> deconnecter();
  Future<void> reinitialiserMotDePasse(String email);
}

abstract class NotesRepository {
  Stream<List<Note>> notes(AppUser user);
  Future<List<Eleve>> eleves();
  Future<void> ajouter(Note note);
}

abstract class ListeRepository {
  Stream<List<String>> textes(String collection);
  Future<void> ajouter(String collection, String texte);
}
