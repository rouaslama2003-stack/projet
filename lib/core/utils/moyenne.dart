import '../../domain/entities/note.dart';

double moyenne(Iterable<Note> notes) {
  final coefs = notes.fold(0.0, (s, n) => s + n.coefficient);
  if (coefs == 0) return 0;
  return notes.fold(0.0, (s, n) => s + n.valeur * n.coefficient) / coefs;
}
