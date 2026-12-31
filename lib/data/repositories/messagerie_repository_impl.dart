import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/app_user.dart';
import '../../domain/repositories/messagerie_repository.dart';

class MessagerieRepositoryImpl implements MessagerieRepository {
  final _db = FirebaseFirestore.instance;
  static const _personnel = ['professeur', 'vie_scolaire', 'admin'];

  @override
  Stream<List<Map<String, dynamic>>> messages(String uid) => _db
      .collection('messages')
      .where('participants', arrayContains: uid)
      .snapshots()
      .map((s) {
        final liste = s.docs.map((d) => d.data()).toList();
        liste.sort(
          (a, b) => ((b['date'] as Timestamp?) ?? Timestamp.now()).compareTo(
            (a['date'] as Timestamp?) ?? Timestamp.now(),
          ),
        );
        return liste;
      });

  @override
  Future<Map<String, String>> contacts(AppUser user) async {
    Query<Map<String, dynamic>> q = _db.collection('utilisateurs');
    if (!_personnel.contains(user.role)) {
      q = q.where('role', whereIn: _personnel);
    }
    return {
      for (final d in (await q.get()).docs)
        if (d.id != user.uid) d.id: '${d.data()['nom']} (${d.data()['role']})',
    };
  }

  @override
  Future<void> envoyer(
    AppUser de,
    String pourId,
    String pourNom,
    String texte,
  ) => _db.collection('messages').add({
    'participants': [de.uid, pourId],
    'de': de.uid,
    'deNom': de.nom,
    'pourNom': pourNom,
    'texte': texte,
    'date': FieldValue.serverTimestamp(),
  });
}
