import 'package:flutter/material.dart';
import '../data/storage_service.dart';
import '../logic/grade_calculator.dart';
import '../logic/grade_models.dart';
import 'subject_detail_screen.dart';
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override State<HomeScreen> createState() => _HomeScreenState();
}
class _HomeScreenState extends State<HomeScreen> {
  final _storage = StorageService();
  List<Subject> _subjects = [];
  @override void initState() { super.initState(); _load(); }
  Future<void> _load() async { final d = await _storage.loadSubjects(); if (mounted) setState(() => _subjects = d); }
  Future<void> _addSubject() async {
    final n = TextEditingController(), sc = TextEditingController(text: '20'), p = TextEditingController(text: '10');
    final created = await showDialog<Subject>(context: context, builder: (_) => AlertDialog(
      title: const Text('Nueva materia'),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: n, decoration: const InputDecoration(labelText: 'Nombre')),
        TextField(controller: sc, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Escala máx.')),
        TextField(controller: p, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Nota aprobar')),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
        FilledButton(onPressed: () {
          final name = n.text.trim();
          if (name.isEmpty) return;
          Navigator.pop(context, Subject(id: DateTime.now().microsecondsSinceEpoch.toString(), name: name, scaleMax: double.tryParse(sc.text) ?? 20, passingScore: double.tryParse(p.text) ?? 10));
        }, child: const Text('Crear')),
      ],
    ));
    if (created != null) { final next = [..._subjects, created]; setState(() => _subjects = next); await _storage.saveSubjects(next); }
  }
  double _semesterAverage() {
    if (_subjects.isEmpty) return 0;
    final total = _subjects.fold<double>(0, (acc, s) => acc + calculateSubject(s).accumulated);
    return total / _subjects.length;
  }
  @override Widget build(BuildContext context) {
    final avg = _semesterAverage();
    return Scaffold(
      appBar: AppBar(title: const Text('Kora')),
      floatingActionButton: FloatingActionButton(onPressed: _addSubject, child: const Icon(Icons.add)),
      body: _subjects.isEmpty
          ? const Center(child: Text('Agrega tu primera materia para calcular notas.'))
          : Column(children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: Card(child: ListTile(
                  title: const Text('Promedio acumulado del semestre'),
                  subtitle: Text('${_subjects.length} materias registradas'),
                  trailing: Text(avg.toStringAsFixed(2), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                )),
              ),
              Expanded(child: ListView.builder(itemCount: _subjects.length, itemBuilder: (_, i) {
                final s = _subjects[i];
                final sum = calculateSubject(s);
                return ListTile(
                  title: Text(s.name),
                  subtitle: Text('Evaluado: ${sum.evaluatedWeight.toStringAsFixed(0)}%'),
                  trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                    Text(sum.accumulated.toStringAsFixed(2)),
                    IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () async {
                        final next = [..._subjects]..removeAt(i);
                        setState(() => _subjects = next);
                        await _storage.saveSubjects(next);
                      },
                    ),
                  ]),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SubjectDetailScreen(subject: s, onUpdate: (u) async {
                    final next = [..._subjects]; next[i] = u; setState(() => _subjects = next); await _storage.saveSubjects(next);
                  }))),
                );
              })),
            ]),
    );
  }
}