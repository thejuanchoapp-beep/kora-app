import 'grade_models.dart';
enum SubjectStatus { approved, atRisk, impossible, inProgress }
class GradeSummary {
  final double accumulated, evaluatedWeight, remainingWeight, neededScore, maxPossible;
  final SubjectStatus status;
  const GradeSummary({required this.accumulated, required this.evaluatedWeight, required this.remainingWeight, required this.neededScore, required this.maxPossible, required this.status});
}
GradeSummary calculateSubject(Subject s) {
  double acc = 0, w = 0;
  for (final g in s.grades) { acc += g.score * (g.weight / 100.0); w += g.weight; }
  final rem = (100.0 - w).clamp(0.0, 100.0);
  final maxP = acc + (s.scaleMax * (rem / 100.0));
  final needed = acc >= s.passingScore ? 0.0 : (rem > 0 ? (s.passingScore - acc) / (rem / 100.0) : double.infinity);
  final st = acc >= s.passingScore ? SubjectStatus.approved : (maxP < s.passingScore ? SubjectStatus.impossible : ((needed > s.scaleMax * 0.75 || w >= 60) ? SubjectStatus.atRisk : SubjectStatus.inProgress));
  return GradeSummary(accumulated: acc, evaluatedWeight: w, remainingWeight: rem, neededScore: needed, maxPossible: maxP, status: st);
}