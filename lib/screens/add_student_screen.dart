import 'package:flutter/material.dart';
import '../models/student.dart';
import '../services/student_service.dart';

class AddStudentScreen extends StatefulWidget {
  final StudentService service;
  final Student? existing; // non-null means edit mode

  const AddStudentScreen({super.key, required this.service, this.existing});

  @override
  State<AddStudentScreen> createState() => _AddStudentScreenState();
}

class _AddStudentScreenState extends State<AddStudentScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameCtrl;
  late final TextEditingController _ageCtrl;
  late final TextEditingController _courseCtrl;
  late final TextEditingController _gpaCtrl;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final s = widget.existing;
    _nameCtrl = TextEditingController(text: s?.name ?? '');
    _ageCtrl = TextEditingController(text: s != null ? '${s.age}' : '');
    _courseCtrl = TextEditingController(text: s?.course ?? '');
    _gpaCtrl =
        TextEditingController(text: s != null ? s.gpa.toString() : '');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _ageCtrl.dispose();
    _courseCtrl.dispose();
    _gpaCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final student = Student(
      id: widget.existing?.id ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      name: _nameCtrl.text.trim(),
      age: int.parse(_ageCtrl.text.trim()),
      course: _courseCtrl.text.trim(),
      gpa: double.parse(_gpaCtrl.text.trim()),
    );

    await widget.service.save(student);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(_isEdit ? 'Student updated!' : 'Student saved to Hive!'),
        backgroundColor: Colors.green,
      ));
      Navigator.pop(context);
    }
  }

  Widget _field({
    required String label,
    required TextEditingController ctrl,
    TextInputType keyboard = TextInputType.text,
    required String? Function(String?) validator,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextFormField(
        controller: ctrl,
        keyboardType: keyboard,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          filled: true,
          fillColor: Colors.indigo.shade50,
        ),
        validator: validator,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit Student' : 'Add Student'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const Icon(Icons.person_add, size: 60, color: Colors.indigo),
              const SizedBox(height: 16),
              _field(
                label: 'Full Name',
                ctrl: _nameCtrl,
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Name is required' : null,
              ),
              _field(
                label: 'Age',
                ctrl: _ageCtrl,
                keyboard: TextInputType.number,
                validator: (v) {
                  final n = int.tryParse(v ?? '');
                  if (n == null || n < 1) return 'Enter a valid age';
                  return null;
                },
              ),
              _field(
                label: 'Course',
                ctrl: _courseCtrl,
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Course is required' : null,
              ),
              _field(
                label: 'GPA (0.0 – 4.0)',
                ctrl: _gpaCtrl,
                keyboard:
                    const TextInputType.numberWithOptions(decimal: true),
                validator: (v) {
                  final d = double.tryParse(v ?? '');
                  if (d == null || d < 0 || d > 4.0) {
                    return 'Enter a GPA between 0.0 and 4.0';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo,
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.save),
                  label: Text(_isEdit ? 'Update' : 'Save to Hive'),
                  onPressed: _submit,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
