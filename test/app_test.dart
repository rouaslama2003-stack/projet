import 'package:edulycee/data/models/note_model.dart';
import 'package:edulycee/domain/entities/app_user.dart';
import 'package:edulycee/domain/entities/note.dart';
import 'package:edulycee/presentation/pages/profil_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('une note garde ses champs après conversion', () {
    final n = Note(
      eleveId: 'e',
      matiereId: 'math',
      professeurId: 'p',
      valeur: 14,
      coefficient: 2,
      date: DateTime(2026),
      typeEvaluation: TypeEvaluation.examen,
    );
    final copie = noteFromMap('id1', noteToMap(n));
    expect(copie.id, 'id1');
    expect(copie.valeur, 14);
    expect(copie.typeEvaluation, TypeEvaluation.examen);
  });

  testWidgets('le profil affiche le nom et la classe', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: ProfilPage(AppUser('u', 'meriem', 'eleve', [], null, '3BCC')),
        ),
      ),
    );
    expect(find.text('meriem'), findsOneWidget);
    expect(find.text('3BCC'), findsOneWidget);
  });
}
