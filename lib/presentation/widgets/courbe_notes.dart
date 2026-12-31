import 'package:flutter/material.dart';

import '../../domain/entities/note.dart';

class CourbeNotes extends StatelessWidget {
  final List<Note> notes;
  const CourbeNotes(this.notes, {super.key});

  @override
  Widget build(BuildContext context) {
    final tri = [...notes]..sort((a, b) => a.date.compareTo(b.date));
    return Column(
      children: [
        const Text('Progression (/20)'),
        SizedBox(
          height: 150,
          width: double.infinity,
          child: CustomPaint(painter: _Courbe([for (final n in tri) n.valeur])),
        ),
      ],
    );
  }
}

class _Courbe extends CustomPainter {
  final List<double> valeurs;
  _Courbe(this.valeurs);

  @override
  void paint(Canvas canvas, Size size) {
    final trait = Paint()
      ..color = Colors.orange
      ..strokeWidth = 3;
    Offset? avant;
    for (var i = 0; i < valeurs.length; i++) {
      final p = Offset(
        size.width * (i + 0.5) / valeurs.length,
        size.height * (1 - valeurs[i] / 20),
      );
      canvas.drawCircle(p, 5, trait);
      if (avant != null) canvas.drawLine(avant, p, trait);
      avant = p;
    }
  }

  @override
  bool shouldRepaint(_Courbe old) => true;
}
