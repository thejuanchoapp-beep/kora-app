class GradeItem {
  final String id, title;
  final double score, weight;
  const GradeItem({required this.id, required this.title, required this.score, required this.weight});
  Map<String, dynamic> toJson() => {'id': id, 'title': title, 'score': score, 'weight': weight};
  factory GradeItem.fromJson(Map<String, dynamic> j) => GradeItem(id: j['id'] as String, title: j['title'] as String, score: (j['score'] as num).toDouble(), weight: (j['weight'] as num).toDouble());
}
class Subject {
  final String id, name;
  final double scaleMax, passingScore;
  final List<GradeItem> grades;
  const Subject({required this.id, required this.name, required this.scaleMax, required this.passingScore, this.grades = const []});
  Subject copyWith({List<GradeItem>? grades}) => Subject(id: id, name: name, scaleMax: scaleMax, passingScore: passingScore, grades: grades ?? this.grades);
  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'scaleMax': scaleMax, 'passingScore': passingScore, 'grades': grades.map((g) => g.toJson()).toList()};
  factory Subject.fromJson(Map<String, dynamic> j) => Subject(id: j['id'] as String, name: j['name'] as String, scaleMax: (j['scaleMax'] as num).toDouble(), passingScore: (j['passingScore'] as num).toDouble(), grades: ((j['grades'] as List?) ?? []).map((e) => GradeItem.fromJson(Map<String, dynamic>.from(e))).toList());
}