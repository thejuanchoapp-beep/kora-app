import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../logic/grade_models.dart';
class StorageService {
  static const _k = 'kora_subjects_v1';
  Future<List<Subject>> loadSubjects() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString(_k);
    if (raw == null || raw.isEmpty) return [];
    return (jsonDecode(raw) as List).map((e) => Subject.fromJson(Map<String, dynamic>.from(e))).toList();
  }
  Future<void> saveSubjects(List<Subject> list) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_k, jsonEncode(list.map((s) => s.toJson()).toList()));
  }
}