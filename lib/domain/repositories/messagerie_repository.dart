import '../entities/app_user.dart';

abstract class MessagerieRepository {
  Stream<List<Map<String, dynamic>>> messages(String uid);
  Future<Map<String, String>> contacts(AppUser user);
  Future<void> envoyer(AppUser de, String pourId, String pourNom, String texte);
}
