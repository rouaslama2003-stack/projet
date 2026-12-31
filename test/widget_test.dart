import 'package:edulycee/core/utils/moyenne.dart';
import 'package:edulycee/domain/entities/note.dart';
import 'package:flutter_test/flutter_test.dart';

Note _note(double valeur, double coefficient) => Note(
      eleveId: 'eleve',
      matiereId: 'Maths',
      professeurId: 'prof',
      valeur: valeur,
      coefficient: coefficient,
      date: DateTime(2026),
    );

void main() {
  test('la moyenne tient compte des coefficients', () {
    // (14 x 2 + 17 x 1) / 3 = 15
    expect(moyenne([_note(14, 2), _note(17, 1)]), 15);
  });

  test('sans note, la moyenne vaut 0', () {
    expect(moyenne([]), 0);
  });
}
