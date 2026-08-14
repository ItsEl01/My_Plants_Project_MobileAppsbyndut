import 'package:flutter/material.dart';

import 'database/database_helper.dart';
import 'pages/login.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Membuka database sebelum aplikasi dijalankan.
  await DatabaseHelper.instance.database;

  runApp(const MyPlantsApp());
}

class MyPlantsApp extends StatelessWidget {
  const MyPlantsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'My Plants',

      theme: ThemeData(
        fontFamily: 'Arial',
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFE88AA5),
        ),
        scaffoldBackgroundColor: const Color(0xFFFFF9FB),
      ),

      home: const Login(),
    );
  }
}
