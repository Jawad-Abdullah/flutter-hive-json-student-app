import 'package:hive/hive.dart';

part 'student.g.dart';

@HiveType(typeId: 0)
class Student extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String name;

  @HiveField(2)
  late int age;

  @HiveField(3)
  late String course;

  @HiveField(4)
  late double gpa;

  Student({
    required this.id,
    required this.name,
    required this.age,
    required this.course,
    required this.gpa,
  });

  // ─── JSON PARSING ───────────────────────────────────────────────────────────

  /// Create a Student from a JSON map (e.g. from an API or a local JSON string)
  factory Student.fromJson(Map<String, dynamic> json) {
    return Student(
      id: json['id'] as String,
      name: json['name'] as String,
      age: json['age'] as int,
      course: json['course'] as String,
      gpa: (json['gpa'] as num).toDouble(),
    );
  }

  /// Convert a Student back to a JSON map
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'age': age,
      'course': course,
      'gpa': gpa,
    };
  }

  @override
  String toString() =>
      'Student(id: $id, name: $name, age: $age, course: $course, gpa: $gpa)';
}
