import 'package:flutter/material.dart';
import '../services/student_service.dart';

/// Demonstrates JSON parsing: paste a JSON array → parse → store in Hive.
class JsonImportScreen extends StatefulWidget {
  final StudentService service;
  const JsonImportScreen({super.key, required this.service});

  @override
  State<JsonImportScreen> createState() => _JsonImportScreenState();
}

class _JsonImportScreenState extends State<JsonImportScreen> {
  final _ctrl = TextEditingController();
  String _result = '';
  bool _isError = false;

  // Sample JSON pre-filled for demonstration
  static const String _sampleJson = '''[
  {
    "id": "1001",
    "name": "Alice Johnson",
    "age": 20,
    "course": "Computer Science",
    "gpa": 3.8
  },
  {
    "id": "1002",
    "name": "Bob Smith",
    "age": 22,
    "course": "Software Engineering",
    "gpa": 3.5
  },
  {
    "id": "1003",
    "name": "Clara Lee",
    "age": 21,
    "course": "Data Science",
    "gpa": 3.9
  }
]''';

  @override
  void initState() {
    super.initState();
    _ctrl.text = _sampleJson;
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _parseAndSave() async {
    try {
      final students = await widget.service.importFromJsonList(_ctrl.text);
      setState(() {
        _isError = false;
        _result =
            '✅ Parsed & saved ${students.length} student(s) to Hive!\n\n'
            '${students.map((s) => '• ${s.name} (${s.course})').join('\n')}';
      });
    } catch (e) {
      setState(() {
        _isError = true;
        _result = '❌ JSON Error: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Import JSON'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              'Paste a JSON array of students below, then tap Parse & Save.',
              style: TextStyle(fontSize: 13, color: Colors.black54),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: TextField(
                controller: _ctrl,
                maxLines: null,
                expands: true,
                style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                decoration: InputDecoration(
                  border: const OutlineInputBorder(),
                  filled: true,
                  fillColor: Colors.grey.shade100,
                  labelText: 'JSON Input',
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo,
                  foregroundColor: Colors.white,
                ),
                icon: const Icon(Icons.code),
                label: const Text('Parse & Save to Hive'),
                onPressed: _parseAndSave,
              ),
            ),
            if (_result.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _isError
                      ? Colors.red.shade50
                      : Colors.green.shade50,
                  border: Border.all(
                      color: _isError ? Colors.red : Colors.green),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _result,
                  style: TextStyle(
                    color: _isError
                        ? Colors.red.shade800
                        : Colors.green.shade800,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
