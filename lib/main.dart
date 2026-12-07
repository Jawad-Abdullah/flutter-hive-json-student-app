import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'services/student_service.dart';
import 'screens/student_list_screen.dart';

void main() async {
  // Required before any async work in main
  WidgetsFlutterBinding.ensureInitialized();

  // 1️⃣  Initialize Hive (sets up the storage path automatically)
  await Hive.initFlutter();

  // 2️⃣  Register the TypeAdapter and open the box
  await StudentService.init();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'JSON + Hive Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        useMaterial3: true,
      ),
      home: const StudentListScreen(),
    );
  }
}
