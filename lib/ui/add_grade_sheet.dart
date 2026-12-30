import 'package:flutter/material.dart';
import '../logic/grade_models.dart';
class AddGradeSheet extends StatefulWidget {
  final double scaleMax;
  const AddGradeSheet({super.key, required this.scaleMax});
  @override State<AddGradeSheet> createState() => _AddGradeSheetState();
}
class _AddGradeSheetState extends State<AddGradeSheet> {
  final _t = TextEditingController(), _s = TextEditingController(), _w = TextEditingController();
  @override void dispose() { _t.dispose(); _s.dispose(); _w.dispose(); super.dispose(); }
  void _save() {
    final title = _t.text.trim();
    final score = double.tryParse(_s.text.replaceAll(',', '.'));
    final weight = double.tryParse(_w.text.replaceAll(',', '.'));
    if (title.isEmpty || score == null || weight == null || weight <= 0) return;
    Navigator.pop(context, GradeItem(id: DateTime.now().microsecondsSinceEpoch.toString(), title: title, score: score.clamp(0, widget.scaleMax), weight: weight.clamp(0, 100)));
  }
  @override Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(16, 16, 16, MediaQuery.of(context).viewInsets.bottom + 16),
    child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const Text('Agregar evaluación', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
      TextField(controller: _t, decoration: const InputDecoration(labelText: 'Ej. Parcial 1')),
      TextField(controller: _s, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: 'Nota (0 - ${widget.scaleMax.toStringAsFixed(0)})')),
      TextField(controller: _w, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Peso (%)')),
      const SizedBox(height: 12),
      FilledButton(onPressed: _save, child: const Text('Guardar nota')),
    ]),
  );
}