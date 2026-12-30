import 'package:flutter/material.dart';
import '../logic/grade_calculator.dart';
import '../logic/grade_models.dart';
import 'add_grade_sheet.dart';
class SubjectDetailScreen extends StatelessWidget {
  final Subject subject;
  final ValueChanged<Subject> onUpdate;
  const SubjectDetailScreen({super.key, required this.subject, required this.onUpdate});
  String _msg(GradeSummary s) => switch (s.status) {
    SubjectStatus.approved => 'Aprobada / Meta cubierta (${s.accumulated.toStringAsFixed(2)})',
    SubjectStatus.impossible => 'Máximo posible: ${s.maxPossible.toStringAsFixed(2)}',
    SubjectStatus.atRisk => 'En riesgo: necesitas ${s.neededScore.toStringAsFixed(2)} en ${s.remainingWeight.toStringAsFixed(0)}%',
    SubjectStatus.inProgress => 'Te falta ${s.neededScore.toStringAsFixed(2)} en ${s.remainingWeight.toStringAsFixed(0)}%',
  };
  @override Widget build(BuildContext context) {
    final s = calculateSubject(subject);
    return Scaffold(
      appBar: AppBar(title: Text(subject.name)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final item = await showModalBottomSheet<GradeItem>(context: context, isScrollControlled: true, builder: (_) => AddGradeSheet(scaleMax: subject.scaleMax));
          if (item != null) onUpdate(subject.copyWith(grades: [...subject.grades, item]));
        },
        icon: const Icon(Icons.add), label: const Text('Nota'),
      ),
      body: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Card(child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Acumulado: ${s.accumulated.toStringAsFixed(2)}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6), Text(_msg(s)),
          if (s.evaluatedWeight > 100) ...[
            const SizedBox(height: 6),
            Text('Aviso: el peso suma ${s.evaluatedWeight.toStringAsFixed(0)}% (> 100%)', style: const TextStyle(color: Colors.amber)),
          ],
        ]))),
        const SizedBox(height: 12),
        Expanded(child: ListView.builder(itemCount: subject.grades.length, itemBuilder: (_, i) {
          final g = subject.grades[i];
          return ListTile(
            title: Text(g.title),
            subtitle: Text('Peso: ${g.weight.toStringAsFixed(0)}%'),
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
              Text(g.score.toStringAsFixed(2)),
              IconButton(
                icon: const Icon(Icons.delete_outline),
                onPressed: () {
                  final next = [...subject.grades]..removeAt(i);
                  onUpdate(subject.copyWith(grades: next));
                },
              ),
            ]),
          );
        })),
      ])),
    );
  }
}