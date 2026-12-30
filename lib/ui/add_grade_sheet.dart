import 'package:flutter/material.dart';
import '../logic/grade_models.dart';

class AddGradeSheet extends StatefulWidget {
  final double scaleMax;
  const AddGradeSheet({super.key, required this.scaleMax});

  @override
  State<AddGradeSheet> createState() => _AddGradeSheetState();
}

class _AddGradeSheetState extends State<AddGradeSheet> {
  final _t = TextEditingController();
  final _s = TextEditingController();
  final _w = TextEditingController();
  final _presets = const [10.0, 15.0, 20.0, 30.0];

  @override
  void dispose() {
    _t.dispose();
    _s.dispose();
    _w.dispose();
    super.dispose();
  }

  void _save() {
    final title = _t.text.trim();
    final score = double.tryParse(_s.text.replaceAll(',', '.'));
    final weight = double.tryParse(_w.text.replaceAll(',', '.'));
    if (title.isEmpty || score == null || weight == null || weight <= 0) return;
    Navigator.pop(
      context,
      GradeItem(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        title: title,
        score: score.clamp(0, widget.scaleMax),
        weight: weight.clamp(0, 100),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 18, 16, MediaQuery.of(context).viewInsets.bottom + 18),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Nueva evaluación', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          TextField(
            controller: _t,
            decoration: const InputDecoration(labelText: 'Ej. Parcial 1 / Expo', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _s,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Nota (0-${widget.scaleMax.toStringAsFixed(0)})',
                    border: const OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _w,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Peso (%)', border: OutlineInputBorder()),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            children: _presets.map((p) {
              return ActionChip(
                label: Text('${p.toStringAsFixed(0)}%'),
                onPressed: () => _w.text = p.toStringAsFixed(0),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFA3E635),
              foregroundColor: const Color(0xFF0E1108),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            onPressed: _save,
            child: const Text('Guardar nota', style: TextStyle(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}