import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/student.dart';

/// Handles all Hive CRUD operations and JSON parsing for Students.
class StudentService {
  static const String _boxName = 'studentsBox';

  // ─── Box access ─────────────────────────────────────────────────────────────

  Box<Student> get _box => Hive.box<Student>(_boxName);

  /// Call this once during app startup (after Hive.initFlutter).
  static Future<void> init() async {
    Hive.registerAdapter(StudentAdapter());
    await Hive.openBox<Student>(_boxName);
  }

  // ─── CRUD ────────────────────────────────────────────────────────────────────

  /// Add or update a student (uses id as the Hive key).
  Future<void> save(Student student) async {
    await _box.put(student.id, student);
  }

  /// Load all students from Hive.
  List<Student> getAll() {
    return _box.values.toList();
  }

  /// Find a single student by id.
  Student? getById(String id) {
    return _box.get(id);
  }

  /// Delete a student by id.
  Future<void> delete(String id) async {
    await _box.delete(id);
  }

  /// Delete every record.
  Future<void> clearAll() async {
    await _box.clear();
  }

  // ─── JSON parsing helpers ────────────────────────────────────────────────────

  /// Parse a raw JSON string (single object) → Student, then persist it.
  Future<Student> importFromJson(String jsonString) async {
    final Map<String, dynamic> map = jsonDecode(jsonString);
    final student = Student.fromJson(map);
    await save(student);
    return student;
  }

  /// Parse a JSON array string → List<Student>, then persist all.
  Future<List<Student>> importFromJsonList(String jsonString) async {
    final List<dynamic> list = jsonDecode(jsonString);
    final students = list
        .map((e) => Student.fromJson(e as Map<String, dynamic>))
        .toList();
    for (final s in students) {
      await save(s);
    }
    return students;
  }

  /// Export all stored students as a pretty-printed JSON string.
  String exportAllToJson() {
    final list = getAll().map((s) => s.toJson()).toList();
    return const JsonEncoder.withIndent('  ').convert(list);
  }
}
