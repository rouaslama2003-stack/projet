import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import '../../domain/repositories/utilisateurs_repository.dart';

class UtilisateursRepositoryImpl implements UtilisateursRepository {
  final _db = FirebaseFirestore.instance;

  @override
  Stream<List<Map<String, dynamic>>> liste() => _db
      .collection('utilisateurs')
      .snapshots()
      .map((s) => s.docs.map((d) => {...d.data(), '_id': d.id}).toList());

  // Une 2e instance Firebase : l'admin reste connecté.
  @override
  Future<String> creerCompte(String email, String motDePasse) async {
    final app = await Firebase.initializeApp(
      name: 'creation',
      options: Firebase.app().options,
    );
    try {
      final auth = FirebaseAuth.instanceFor(app: app);
      final compte = await auth.createUserWithEmailAndPassword(
        email: email,
        password: motDePasse,
      );
      await auth.signOut();
      return compte.user!.uid;
    } finally {
      await app.delete();
    }
  }

  @override
  Future<void> enregistrer(
    String uid,
    Map<String, dynamic> donnees, {
    String prenom = '',
    String? ancienEnfant,
    bool nouveau = false,
  }) async {
    await _db.doc('utilisateurs/$uid').set(donnees, SetOptions(merge: true));
    if (donnees['role'] == 'eleve') {
      await _db.doc('eleves/$uid').set({
        'nom': donnees['nom'],
        if (prenom.isNotEmpty) 'prenom': prenom,
        'classeId': donnees['classeId'],
        if (nouveau) 'parentsIds': <String>[],
      }, SetOptions(merge: true));
    }
    if (donnees['role'] == 'parent') {
      if (ancienEnfant != null && ancienEnfant != donnees['enfantId']) {
        await _lier(ancienEnfant, FieldValue.arrayRemove([uid]));
      }
      await _lier(donnees['enfantId'], FieldValue.arrayUnion([uid]));
    }
  }

  Future<void> _lier(String enfant, FieldValue valeur) => _db
      .doc('eleves/$enfant')
      .set({'parentsIds': valeur}, SetOptions(merge: true));

  @override
  Future<void> supprimer(Map<String, dynamic> u) async {
    final uid = u['_id'] as String;
    if (u['role'] == 'eleve') await _db.doc('eleves/$uid').delete();
    if (u['role'] == 'parent' && u['enfantId'] != null) {
      await _lier(u['enfantId'], FieldValue.arrayRemove([uid]));
    }
    await _db.doc('utilisateurs/$uid').delete();
  }
}
