import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../domain/entities/note.dart';
import 'moyenne.dart';

Future<void> exporterBulletin(String nom, List<Note> notes) async {
  final matieres = notes.map((n) => n.matiereId).toSet();
  final doc = pw.Document();
  doc.addPage(
    pw.MultiPage(
      build: (_) => [
        pw.Header(level: 0, text: 'EduLycée - Bulletin de notes'),
        pw.Text(nom),
        pw.SizedBox(height: 16),
        pw.TableHelper.fromTextArray(
          headers: ['Matière', 'Nombre de notes', 'Moyenne /20'],
          data: [
            for (final m in matieres)
              [
                m,
                '${notes.where((n) => n.matiereId == m).length}',
                moyenne(notes.where((n) => n.matiereId == m))
                    .toStringAsFixed(2),
              ],
          ],
        ),
        pw.SizedBox(height: 16),
        pw.Text('Moyenne générale : ${moyenne(notes).toStringAsFixed(2)}/20'),
      ],
    ),
  );
  await Printing.layoutPdf(onLayout: (_) => doc.save());
}
