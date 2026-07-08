import 'package:flutter/material.dart';
import 'ui/home_page.dart';
import 'ui/login_page.dart';

void main() {
  runApp(const AcademicPlannerApp());
}

class AcademicPlannerApp extends StatelessWidget {
  const AcademicPlannerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Academic Planner',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      darkTheme: ThemeData.dark(),
      themeMode: ThemeMode.light,
      home: const LoginPage(), // ← ubah di sini
      debugShowCheckedModeBanner: false,
    );
  }
}