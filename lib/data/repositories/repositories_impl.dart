import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/entities/eleve.dart';
import '../../domain/entities/note.dart';
import '../../domain/repositories/repositories.dart';
import '../models/eleve_model.dart';
import '../models/note_model.dart';

final _db = FirebaseFirestore.instance;
final _auth = FirebaseAuth.instance;

/// Traduit une erreur Firebase Auth en message clair, au lieu de tout
/// afficher comme « Email ou mot de passe incorrect ».
String _messageAuth(FirebaseAuthException e) {
  final detail = '${e.code} ${e.message ?? ''}'.toLowerCase();
  if (detail.contains('configuration-not-found') ||
      detail.contains('configuration_not_found') ||
      detail.contains('operation-not-allowed')) {
    return "La connexion par email n'est pas activée dans Firebase "
        '(Console Firebase > Authentication > Sign-in method > Email/Mot de passe).';
  }
  switch (e.code) {
    case 'network-request-failed':
      return 'Pas de connexion internet';
    case 'invalid-email':
      return 'Adresse email invalide';
    case 'user-disabled':
      return 'Ce compte est désactivé';
    case 'too-many-requests':
      return 'Trop de tentatives. Réessayez plus tard.';
    case 'user-not-found':
    case 'wrong-password':
    case 'invalid-credential':
    case 'invalid-login-credentials':
      return 'Email ou mot de passe incorrect';
    default:
      return 'Erreur de connexion (${e.code})';
  }
}

class AuthRepositoryImpl implements AuthRepository {
  Future<AppUser> _profil(String uid) async {
    final d = (await _db.doc('utilisateurs/$uid').get()).data();
    if (d == null) throw const Failure('Profil introuvable');
    return AppUser(uid, d['nom'] ?? '', d['role'] ?? '',
        List<String>.from(d['matieres'] ?? []), d['enfantId'], d['classeId']);
  }

  @override
  Future<AppUser> connecter(String email, String mdp, String role) async {
    final UserCredential c;
    try {
      c = await _auth.signInWithEmailAndPassword(email: email, password: mdp);
    } on FirebaseAuthException catch (e) {
      throw Failure(_messageAuth(e));
    }
    try {
      final user = await _profil(c.user!.uid);
      if (user.role != role) throw const Failure('Profil incorrect');
      return user;
    } catch (_) {
      await _auth.signOut();
      rethrow;
    }
  }

  @override
  Future<AppUser?> utilisateurActuel() async {
    final u = _auth.currentUser;
    return u == null ? null : _profil(u.uid);
  }

  @override
  Future<void> deconnecter() => _auth.signOut();

  @override
  Future<void> reinitialiserMotDePasse(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw Failure(_messageAuth(e));
    }
  }
}

class NotesRepositoryImpl implements NotesRepository {
  @override
  Stream<List<Note>> notes(AppUser u) {
    Query<Map<String, dynamic>> q = _db.collection('notes');
    if (u.role == 'eleve') q = q.where('eleveId', isEqualTo: u.uid);
    if (u.role == 'parent') q = q.where('eleveId', isEqualTo: u.enfantId);
    if (u.role == 'professeur') {
      // whereIn refuse une liste vide.
      if (u.matieres.isEmpty) return Stream.value(const []);
      q = q.where('matiereId', whereIn: u.matieres);
    }
    return q
        .snapshots()
        .map((s) => s.docs.map((d) => noteFromMap(d.id, d.data())).toList());
  }

  @override
  Future<List<Eleve>> eleves() async =>
      (await _db.collection('eleves').get())
          .docs
          .map((d) => eleveFromMap(d.id, d.data()))
          .toList();
  @override
  Future<void> ajouter(Note n) => _db.collection('notes').add(noteToMap(n));
}

class ListeRepositoryImpl implements ListeRepository {
  @override
  Stream<List<String>> textes(String collection) =>
      _db.collection(collection).snapshots().map((s) => s.docs
          .map((d) => '${d.data()['texte'] ?? d.data()['nom']}')
          .toList());

  @override
  Future<void> ajouter(String collection, String texte) =>
      _db.collection(collection).add({
        'texte': texte,
        'auteurId': _auth.currentUser!.uid,
        'date': FieldValue.serverTimestamp(),
      });
}
