import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/app_user.dart';
import '../../domain/repositories/module_repository.dart';

class ModuleRepositoryImpl implements ModuleRepository {
  final _db = FirebaseFirestore.instance;

  @override
  Stream<List<Map<String, dynamic>>> lire(
    String collection,
    String filtre,
    AppUser user,
  ) async* {
    Query<Map<String, dynamic>> q = _db.collection(collection);
    if (filtre.isNotEmpty && (user.role == 'eleve' || user.role == 'parent')) {
      String? valeur = user.role == 'eleve' ? user.uid : user.enfantId;
      if (filtre == 'classeId') {
        if (user.role == 'eleve') {
          valeur = user.classeId;
        } else {
          final enfant = await _db.doc('eleves/${user.enfantId}').get();
          valeur = enfant.data()?['classeId'] as String?;
        }
      }
      q = q.where(filtre, isEqualTo: valeur ?? '');
    }
    yield* q.snapshots().map(
      (s) => s.docs.map((d) => {...d.data(), '_id': d.id}).toList(),
    );
  }

  @override
  Future<Map<String, String>> eleves() async => {
    for (final d in (await _db.collection('eleves').get()).docs)
      d.id: '${d.data()['prenom']} ${d.data()['nom']}',
  };

  @override
  Future<void> ajouter(String collection, Map<String, dynamic> donnees) =>
      _db.collection(collection).add(donnees);

  @override
  Future<void> modifier(
    String collection,
    String id,
    Map<String, dynamic> donnees,
  ) => _db.collection(collection).doc(id).update(donnees);

  @override
  Future<void> supprimer(String collection, String id) =>
      _db.collection(collection).doc(id).delete();
}
