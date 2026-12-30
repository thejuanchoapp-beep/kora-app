import 'package:flutter/material.dart';
import '../data/storage_service.dart';
import '../logic/grade_calculator.dart';
import '../logic/grade_models.dart';
import 'subject_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _storage = StorageService();
  List<Subject> _subjects = [];
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final d = await _storage.loadSubjects();
    if (mounted) setState(() => _subjects = d);
  }

  Color _statusColor(SubjectStatus st) => switch (st) {
        SubjectStatus.approved => const Color(0xFFA3E635),
        SubjectStatus.atRisk => const Color(0xFFFBBF24),
        SubjectStatus.impossible => const Color(0xFFF87171),
        SubjectStatus.inProgress => const Color(0xFF8B5CF6),
      };

  Future<void> _addSubject() async {
    final n = TextEditingController();
    final sc = TextEditingController(text: '20');
    final p = TextEditingController(text: '10');
    final created = await showDialog<Subject>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Nueva materia'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: n, decoration: const InputDecoration(labelText: 'Nombre')),
            TextField(controller: sc, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Escala máx.')),
            TextField(controller: p, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Nota aprobar')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          FilledButton(
            onPressed: () {
              final name = n.text.trim();
              if (name.isEmpty) return;
              Navigator.pop(
                context,
                Subject(
                  id: DateTime.now().microsecondsSinceEpoch.toString(),
                  name: name,
                  scaleMax: double.tryParse(sc.text) ?? 20,
                  passingScore: double.tryParse(p.text) ?? 10,
                ),
              );
            },
            child: const Text('Crear'),
          ),
        ],
      ),
    );
    if (created != null) {
      final next = [..._subjects, created];
      setState(() => _subjects = next);
      await _storage.saveSubjects(next);
    }
  }

  @override
  Widget build(BuildContext context) {
    final summaries = _subjects.map(calculateSubject).toList();
    final avg = summaries.isEmpty
        ? 0.0
        : summaries.fold<double>(0, (a, b) => a + b.accumulated) / summaries.length;
    final approvedCount = summaries.where((s) => s.status == SubjectStatus.approved).length;
    final riskCount = summaries.where((s) => s.status == SubjectStatus.atRisk).length;

    return Scaffold(
      backgroundColor: const Color(0xFF0B0C10),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('Kora', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: -0.4)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Chip(
              label: Text('${_subjects.length} materias'),
              backgroundColor: const Color(0xFF171922),
              side: BorderSide.none,
            ),
          ),
        ],
      ),
      floatingActionButton: _tab == 0
          ? FloatingActionButton(
              backgroundColor: const Color(0xFFA3E635),
              foregroundColor: const Color(0xFF0B0C10),
              onPressed: _addSubject,
              child: const Icon(Icons.add),
            )
          : null,
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: NavigationBar(
            height: 64,
            backgroundColor: const Color(0xFF161822),
            indicatorColor: const Color(0xFF8B5CF6).withValues(alpha: 0.28),
            selectedIndex: _tab,
            onDestinationSelected: (i) => setState(() => _tab = i),
            destinations: const [
              NavigationDestination(icon: Icon(Icons.grid_view_rounded), label: 'Materias'),
              NavigationDestination(icon: Icon(Icons.insights_rounded), label: 'Radar'),
            ],
          ),
        ),
      ),
      body: _subjects.isEmpty
          ? const Center(child: Text('Toca + para crear tu primera materia.'))
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 96),
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    gradient: const LinearGradient(
                      colors: [Color(0xFF231D3A), Color(0xFF131620)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    border: Border.all(color: Colors.white12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('PROMEDIO DEL SEMESTRE', style: TextStyle(fontSize: 11, letterSpacing: 1.1, color: Colors.white60)),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(avg.toStringAsFixed(2), style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w800)),
                          Row(
                            children: [
                              _MiniStat(label: 'Aprobadas', value: '$approvedCount', color: const Color(0xFFA3E635)),
                              const SizedBox(width: 8),
                              _MiniStat(label: 'En riesgo', value: '$riskCount', color: const Color(0xFFFBBF24)),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                if (_tab == 0)
                  ...List.generate(_subjects.length, (i) {
                    final s = _subjects[i];
                    final sum = summaries[i];
                    final accent = _statusColor(sum.status);
                    final progress = (sum.evaluatedWeight / 100.0).clamp(0.0, 1.0);
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF14161F),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: accent.withValues(alpha: 0.35)),
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => SubjectDetailScreen(
                                subject: s,
                                onUpdate: (u) async {
                                  final next = [..._subjects];
                                  next[i] = u;
                                  if (mounted) setState(() => _subjects = next);
                                  await _storage.saveSubjects(next);
                                },
                              ),
                            ),
                          );
                          await _load();
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(s.name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(sum.accumulated.toStringAsFixed(2), style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: accent)),
                                      IconButton(
                                        icon: const Icon(Icons.delete_outline, size: 20),
                                        onPressed: () async {
                                          final next = [..._subjects]..removeAt(i);
                                          setState(() => _subjects = next);
                                          await _storage.saveSubjects(next);
                                        },
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(99),
                                child: LinearProgressIndicator(
                                  value: progress,
                                  minHeight: 7,
                                  color: accent,
                                  backgroundColor: Colors.white10,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Evaluado ${sum.evaluatedWeight.toStringAsFixed(0)}%  •  Resta ${sum.remainingWeight.toStringAsFixed(0)}%',
                                style: const TextStyle(fontSize: 12, color: Colors.white60),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  })
                else
                  ...List.generate(_subjects.length, (i) {
                    final s = _subjects[i];
                    final sum = summaries[i];
                    final accent = _statusColor(sum.status);
                    final hint = sum.status == SubjectStatus.approved
                        ? 'Meta cubierta'
                        : 'Necesitas ${sum.neededScore.isFinite ? sum.neededScore.toStringAsFixed(2) : '—'} en ${sum.remainingWeight.toStringAsFixed(0)}%';
                    return Card(
                      color: const Color(0xFF14161F),
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: CircleAvatar(backgroundColor: accent.withValues(alpha: 0.2), child: Text('${sum.evaluatedWeight.toInt()}%')),
                        title: Text(s.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text(hint),
                        trailing: Text(sum.accumulated.toStringAsFixed(2), style: TextStyle(color: accent, fontWeight: FontWeight.bold)),
                      ),
                    );
                  }),
              ],
            ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label, value;
  final Color color;
  const _MiniStat({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Column(
        children: [
          Text(value, style: TextStyle(fontWeight: FontWeight.w800, color: color)),
          Text(label, style: const TextStyle(fontSize: 10, color: Colors.white70)),
        ],
      ),
    );
  }
}